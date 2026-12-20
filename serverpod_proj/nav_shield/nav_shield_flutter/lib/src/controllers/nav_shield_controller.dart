import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../../client.dart';
import '../models/dashboard_mock_data.dart';

/// Data source mode for the NavShield dashboard.
enum DataSourceMode {
  simulatorKolSin,
  liveBalticAis,
}

/// Attack modes supported by the live telemetry stream & simulator deck.
enum AttackMode {
  nominal,
  teleportJump,
  gradualDrift,
  speedAnomaly,
}

/// Status filter applied to Telemetry & Alert Feed and Alerts tab.
enum TelemetryStatusFilter {
  all,
  nominalOnly,
  spoofedOnly,
}

/// Supported operational corridors for filtering & live trajectory simulation.
enum CorridorPreset {
  all(
    label: 'All Corridors',
    originCode: 'KOL',
    destinationCode: 'SIN',
    subtitle: 'Bay of Bengal -> Malacca Strait',
    vesselId: 'MV-HORIZON-01',
    startLat: 11.4000,
    startLon: 92.7000,
    headingDegrees: 135.0,
    nominalSpeedKnots: 18.6,
  ),
  kolSin(
    label: 'KOL → SIN (Bay of Bengal)',
    originCode: 'KOL',
    destinationCode: 'SIN',
    subtitle: 'Bay of Bengal -> Malacca Strait',
    vesselId: 'MV-HORIZON-01',
    startLat: 11.4000,
    startLon: 92.7000,
    headingDegrees: 135.0,
    nominalSpeedKnots: 18.6,
  ),
  bomDxb(
    label: 'BOM → DXB (Arabian Sea)',
    originCode: 'BOM',
    destinationCode: 'DXB',
    subtitle: 'Mumbai -> Dubai (Arabian Sea)',
    vesselId: 'MV-ARABIAN-04',
    startLat: 21.8500,
    startLon: 64.2000,
    headingDegrees: 305.0,
    nominalSpeedKnots: 20.4,
  ),
  delSin(
    label: 'DEL → SIN (Aviation)',
    originCode: 'DEL',
    destinationCode: 'SIN',
    subtitle: 'New Delhi -> Singapore (Airway)',
    vesselId: 'AIR-402',
    startLat: 14.2000,
    startLon: 91.5000,
    headingDegrees: 142.0,
    nominalSpeedKnots: 420.0,
  );

  const CorridorPreset({
    required this.label,
    required this.originCode,
    required this.destinationCode,
    required this.subtitle,
    required this.vesselId,
    required this.startLat,
    required this.startLon,
    required this.headingDegrees,
    required this.nominalSpeedKnots,
  });

  final String label;
  final String originCode;
  final String destinationCode;
  final String subtitle;
  final String vesselId;
  final double startLat;
  final double startLon;
  final double headingDegrees;
  final double nominalSpeedKnots;
}

/// Live state controller connecting the NavShield UI to `client.telemetry`,
/// streaming real telemetry ticks to PostgreSQL and polling alerts.
class NavShieldController extends ChangeNotifier {
  NavShieldController({
    this.telemetryEndpoint,
    String initialVesselId = 'MV-HORIZON-01',
    Duration pollInterval = const Duration(seconds: 2),
    this.balticPollInterval = const Duration(seconds: 5),
  }) : _selectedVesselId = initialVesselId,
       _simPollInterval = pollInterval,
       _tickInterval = pollInterval;

  /// Optional endpoint override (primarily for testing).
  final EndpointTelemetry? telemetryEndpoint;

  /// Polling interval used when `DataSourceMode.liveBalticAis` is active.
  final Duration balticPollInterval;

  final Duration _simPollInterval;

  EndpointTelemetry get _endpoint => telemetryEndpoint ?? client.telemetry;

  static const double _earthRadiusMeters = 6371000.0;
  static const double _knotsToMps = 1852.0 / 3600.0;
  static const double _mpsToKnots = 3600.0 / 1852.0;

  Timer? _pollTimer;
  bool _disposed = false;
  bool _isFetching = false;
  bool _isTicking = false;

  String _selectedVesselId;
  Duration _tickInterval;
  List<TelemetryPoint> _telemetryHistory = const [];
  List<SpoofingAlert> _activeAlerts = const [];
  bool _isLoading = false;
  bool _isSimulating = false;
  bool _isLiveMonitoring = true;
  String? _errorMessage;

  AttackMode _attackMode = AttackMode.nominal;
  DataSourceMode _dataSourceMode = DataSourceMode.simulatorKolSin;
  List<TelemetryPoint> _balticFleet = const [];
  double _routeProgress = 0.0;
  int _tickCounter = 0;
  int _gradualDriftStep = 0;
  TelemetryPoint? _gradualDriftAnchor;

  // Configurable Settings thresholds (mirrored in UI diagnostics & alerts).
  double _driftThresholdMeters = 500.0;
  double _maxMaritimeSpeedKnots = 60.0;
  double _maxAviationSpeedKnots = 650.0;

  // Active filter controls (Filter Corridors sheet).
  CorridorPreset _selectedCorridor = CorridorPreset.all;
  TelemetryStatusFilter _statusFilter = TelemetryStatusFilter.all;
  double _minDriftMetersFilter = 0.0;

  /// Currently monitored vessel or aircraft ID.
  String get selectedVesselId => _selectedVesselId;

  /// Current tick/poll interval.
  Duration get pollInterval => _tickInterval;

  /// Recent telemetry points for [selectedVesselId], newest first.
  List<TelemetryPoint> get telemetryHistory => _telemetryHistory;

  /// Active spoofing alerts across tracked craft, newest first.
  List<SpoofingAlert> get activeAlerts => _activeAlerts;

  /// Whether an initial or manual fetch is currently in flight.
  bool get isLoading => _isLoading;

  /// Whether an explicit attack simulation/reset is in flight.
  bool get isSimulating => _isSimulating;

  /// Whether automatic live ticking & polling is active.
  bool get isLiveMonitoring => _isLiveMonitoring;

  /// Current armed attack mode for live telemetry ticks.
  AttackMode get attackMode => _attackMode;

  /// Alias for [attackMode] used by simulation controls.
  AttackMode get activeAttackMode => _attackMode;

  /// Active data source (`simulatorKolSin` or `liveBalticAis`).
  DataSourceMode get dataSourceMode => _dataSourceMode;

  /// Whether live Fintraffic Digitraffic Baltic AIS telemetry is active.
  bool get isLiveBalticMode => _dataSourceMode == DataSourceMode.liveBalticAis;

  /// Latest synced moving Baltic Sea ships (`MMSI-...`).
  List<TelemetryPoint> get balticFleet => _balticFleet;

  /// Progress along the active `KOL -> SIN` corridor (`0.0` to `1.0`).
  double get routeProgress => _routeProgress;

  /// Non-fatal connection/API error message from the last poll, if any.
  String? get errorMessage => _errorMessage;

  /// Configured dead-reckoning drift threshold in meters.
  double get driftThresholdMeters => _driftThresholdMeters;

  /// Configured maximum physical maritime speed in knots.
  double get maxMaritimeSpeedKnots => _maxMaritimeSpeedKnots;

  /// Configured maximum physical aviation speed in knots.
  double get maxAviationSpeedKnots => _maxAviationSpeedKnots;

  /// Monotonically increasing live tick count.
  int get tickCounter => _tickCounter;

  /// Active corridor preset selected in Filter Corridors.
  CorridorPreset get selectedCorridor => _selectedCorridor;

  /// Active status filter (`all`, `nominalOnly`, `spoofedOnly`).
  TelemetryStatusFilter get statusFilter => _statusFilter;

  /// Minimum drift filter threshold in meters (`0` to `15000`).
  double get minDriftMetersFilter => _minDriftMetersFilter;

  /// Whether any corridor, status, or minimum-drift filter is active.
  bool get hasActiveFilters =>
      _selectedCorridor != CorridorPreset.all ||
      _statusFilter != TelemetryStatusFilter.all ||
      _minDriftMetersFilter > 0.0;

  /// Active corridor origin code (`KOL`, `BOM`, `DEL`, or `BAL`).
  String get activeOriginCode =>
      isLiveBalticMode ? 'BAL' : _selectedCorridor.originCode;

  /// Active corridor destination code (`SIN`, `DXB`, or `AIS`).
  String get activeDestinationCode =>
      isLiveBalticMode ? 'AIS' : _selectedCorridor.destinationCode;

  /// Active corridor display route (`KOL → SIN` or `BALTIC SEA • LIVE AIS`).
  String get activeCorridorRoute => isLiveBalticMode
      ? 'BALTIC SEA • LIVE AIS'
      : '${_selectedCorridor.originCode} → ${_selectedCorridor.destinationCode}';

  /// Active corridor subtitle.
  String get activeCorridorSubtitle => isLiveBalticMode
      ? 'Fintraffic Digitraffic Marine AIS'
      : _selectedCorridor.subtitle;

  /// Switches between the synthetic `KOL -> SIN` simulator and live
  /// Fintraffic Digitraffic Baltic Sea AIS telemetry.
  Future<void> setDataSourceMode(DataSourceMode mode) async {
    if (_dataSourceMode == mode) return;
    _dataSourceMode = mode;
    _attackMode = AttackMode.nominal;
    _gradualDriftStep = 0;
    _gradualDriftAnchor = null;

    if (mode == DataSourceMode.liveBalticAis) {
      _tickInterval = balticPollInterval;
      _telemetryHistory = const [];
      if (_isLiveMonitoring) {
        _restartTimer();
      }
      _safeNotify();
      await syncLiveBalticShips(showLoading: true);
    } else {
      _tickInterval = _simPollInterval;
      _selectedVesselId = _selectedCorridor.vesselId;
      _telemetryHistory = const [];
      if (_isLiveMonitoring) {
        _restartTimer();
      }
      _safeNotify();
      await refresh(showLoading: true);
    }
  }

  /// Syncs top 5 moving Baltic Sea vessels from Digitraffic AIS via Serverpod.
  Future<List<TelemetryPoint>> syncLiveBalticShips({
    bool showLoading = false,
  }) async {
    if (_disposed) return const [];
    if (showLoading) {
      _isLoading = true;
      _safeNotify();
    }

    try {
      final synced = await _endpoint.syncLiveBalticShips(limit: 5);
      if (_disposed) return synced;

      _balticFleet = synced;
      if (synced.isNotEmpty && !_selectedVesselId.startsWith('MMSI-')) {
        _selectedVesselId = synced.first.vesselId;
      }
      _errorMessage = null;
      _advanceRouteProgress();
      _isFetching = false;
      await refresh(showLoading: false);
      return synced;
    } catch (error) {
      if (_disposed) return const [];
      _errorMessage = error.toString();
      return const [];
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  /// Applies corridor, status, and minimum-drift filters and switches the
  /// active vessel track when a specific corridor is selected.
  Future<void> applyFilters({
    required CorridorPreset corridor,
    required TelemetryStatusFilter status,
    required double minDriftMeters,
  }) async {
    _selectedCorridor = corridor;
    _statusFilter = status;
    _minDriftMetersFilter = minDriftMeters;

    if (corridor != CorridorPreset.all &&
        corridor.vesselId != _selectedVesselId) {
      await selectVessel(corridor.vesselId);
      return;
    }
    _safeNotify();
  }

  /// Resets all corridor, status, and minimum-drift filters.
  Future<void> resetFilters() async {
    _selectedCorridor = CorridorPreset.all;
    _statusFilter = TelemetryStatusFilter.all;
    _minDriftMetersFilter = 0.0;
    if (_selectedVesselId != CorridorPreset.all.vesselId) {
      await selectVessel(CorridorPreset.all.vesselId);
      return;
    }
    _safeNotify();
  }

  /// Returns `true` if [point] matches active corridor/status/drift filters.
  bool matchesTelemetryFilter(TelemetryPoint point) {
    if (!isLiveBalticMode &&
        _selectedCorridor != CorridorPreset.all &&
        point.vesselId != _selectedCorridor.vesselId) {
      return false;
    }
    if (_statusFilter == TelemetryStatusFilter.nominalOnly && point.isSpoofed) {
      return false;
    }
    if (_statusFilter == TelemetryStatusFilter.spoofedOnly &&
        !point.isSpoofed) {
      return false;
    }
    if (point.driftMeters < _minDriftMetersFilter) {
      return false;
    }
    return true;
  }

  /// Returns `true` if [alert] matches active corridor/status/drift filters.
  bool matchesAlertFilter(SpoofingAlert alert) {
    if (!isLiveBalticMode &&
        _selectedCorridor != CorridorPreset.all &&
        alert.vesselId != _selectedCorridor.vesselId) {
      return false;
    }
    if (_statusFilter == TelemetryStatusFilter.nominalOnly) {
      return false;
    }
    if (alert.driftMeters < _minDriftMetersFilter) {
      return false;
    }
    return true;
  }

  /// Latest telemetry point for [selectedVesselId], or `null` when empty.
  TelemetryPoint? get latestPoint =>
      _telemetryHistory.isNotEmpty ? _telemetryHistory.first : null;

  /// Latest non-spoofed telemetry point for [selectedVesselId], if any.
  TelemetryPoint? get latestTrustedPoint {
    for (final point in _telemetryHistory) {
      if (!point.isSpoofed) return point;
    }
    return null;
  }

  /// Whether spoofing is currently active for [selectedVesselId].
  bool get isSpoofedActive {
    final latest = latestPoint;
    if (latest != null && latest.isSpoofed) {
      return true;
    }
    return currentDriftMeters > _driftThresholdMeters;
  }

  /// Current dead-reckoning drift in meters bound directly to the latest
  /// [TelemetryPoint.driftMeters] (with fallback to active [SpoofingAlert]).
  double get currentDriftMeters {
    final latest = latestPoint;
    if (latest != null && (latest.driftMeters > 0 || !latest.isSpoofed)) {
      return latest.driftMeters;
    }
    for (final alert in _activeAlerts) {
      if (alert.vesselId == _selectedVesselId && alert.driftMeters > 0) {
        return alert.driftMeters;
      }
    }
    return latest?.driftMeters ?? 0.0;
  }

  /// Live integrity percentage (`0..100`) derived from spoof state & drift.
  int get shieldIntegrityPercent {
    final latest = latestPoint;
    if (latest == null) return 100;
    if (isSpoofedActive) {
      final penalty = (currentDriftMeters / 250.0).clamp(25.0, 72.0).round();
      return (100 - penalty).clamp(18, 65);
    }
    final driftRatio = (currentDriftMeters / _driftThresholdMeters).clamp(
      0.0,
      1.0,
    );
    return (100 - (driftRatio * 18).round()).clamp(80, 100);
  }

  /// Live GNSS & IMU matrix channels dynamically updated on every tick.
  List<GnssSensorChannel> get liveChannels {
    final spoofed = isSpoofedActive;
    final base = spoofed
        ? DashboardMockData.spoofedSnapshot.channels
        : DashboardMockData.nominalSnapshot.channels;

    // Subtle deterministic SNR modulation per tick for live telemetry feel.
    return [
      for (var i = 0; i < base.length; i++)
        GnssSensorChannel(
          id: base[i].id,
          constellation: base[i].constellation,
          snrDb: _modulatedSnr(base[i].snrDb, i, spoofed),
          status: _channelStatusForTick(base[i], spoofed),
        ),
    ];
  }

  double _modulatedSnr(double baseSnr, int index, bool spoofed) {
    final wave = math.sin((_tickCounter * 0.7) + (index * 0.9)) * 0.8;
    final driftJitter = spoofed ? math.cos(_tickCounter + index) * 1.4 : 0.0;
    return (baseSnr + wave + driftJitter).clamp(12.0, 62.0);
  }

  GnssChannelStatus _channelStatusForTick(
    GnssSensorChannel channel,
    bool spoofed,
  ) {
    if (spoofed) return channel.status;
    if (currentDriftMeters > (_driftThresholdMeters * 0.5) &&
        channel.constellation == 'GLO') {
      return GnssChannelStatus.nominal;
    }
    return channel.status;
  }

  /// Starts initial DB fetch and automatic periodic telemetry ticks.
  void startMonitoring() {
    _isLiveMonitoring = true;
    _restartTimer();
    unawaited(refresh(showLoading: _telemetryHistory.isEmpty));
    _safeNotify();
  }

  /// Pauses automatic live telemetry ticks.
  void stopMonitoring() {
    _isLiveMonitoring = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    _safeNotify();
  }

  /// Toggles automatic live telemetry ticking on or off.
  void toggleLiveMonitoring() {
    if (_isLiveMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }

  /// Updates the live tick speed (`1s` / `2s` / `5s`) and restarts the timer.
  void setTickInterval(Duration interval) {
    if (interval == _tickInterval) return;
    _tickInterval = interval;
    if (_isLiveMonitoring) {
      _restartTimer();
    }
    _safeNotify();
  }

  /// Updates Settings detection thresholds and notifies listeners.
  void updateThresholds({
    double? driftMeters,
    double? maritimeKnots,
    double? aviationKnots,
  }) {
    if (driftMeters != null) _driftThresholdMeters = driftMeters;
    if (maritimeKnots != null) _maxMaritimeSpeedKnots = maritimeKnots;
    if (aviationKnots != null) _maxAviationSpeedKnots = aviationKnots;
    _safeNotify();
  }

  void _restartTimer() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_tickInterval, (_) {
      if (_isLiveMonitoring && !_disposed) {
        unawaited(performLiveTick());
      }
    });
  }

  /// Changes the monitored vessel ID and immediately fetches its history.
  Future<void> selectVessel(String vesselId) async {
    final trimmed = vesselId.trim();
    if (trimmed.isEmpty || trimmed == _selectedVesselId) return;
    _selectedVesselId = trimmed;
    _telemetryHistory = const [];
    _gradualDriftStep = 0;
    _gradualDriftAnchor = null;
    _routeProgress = 0.0;
    _safeNotify();
    await refresh(showLoading: true);
  }

  /// Fetches recent telemetry for [selectedVesselId] and active alerts.
  Future<void> refresh({bool showLoading = true}) async {
    if (_disposed || _isFetching) return;
    _isFetching = true;
    if (showLoading) {
      _isLoading = true;
      _safeNotify();
    }

    try {
      final results = await Future.wait([
        _endpoint.getRecentTelemetry(_selectedVesselId, limit: 50),
        _endpoint.getActiveAlerts(limit: 25),
      ]);
      if (_disposed) return;

      _telemetryHistory = results[0] as List<TelemetryPoint>;
      _activeAlerts = results[1] as List<SpoofingAlert>;
      _errorMessage = null;
      _syncRouteProgressFromHistory();
    } catch (error) {
      if (_disposed) return;
      _errorMessage = error.toString();
    } finally {
      _isFetching = false;
      _isLoading = false;
      _safeNotify();
    }
  }

  void _syncRouteProgressFromHistory() {
    if (_telemetryHistory.isEmpty) {
      _routeProgress = 0.0;
      return;
    }
    final count = _telemetryHistory.length;
    if (_routeProgress == 0.0) {
      _routeProgress = ((count % 40) / 40.0).clamp(0.05, 0.98);
    }
  }

  /// Arms [mode] for subsequent ticks and optionally executes one immediately.
  Future<void> armAttackMode(
    AttackMode mode, {
    bool executeImmediately = true,
  }) async {
    _attackMode = mode;
    _gradualDriftStep = 0;
    _gradualDriftAnchor = latestTrustedPoint;
    _safeNotify();

    if (executeImmediately) {
      await performLiveTick();
    }
  }

  /// Computes the next corridor step (or syncs real Digitraffic AIS ships when
  /// [isLiveBalticMode] is active), uploads to PostgreSQL, and refreshes.
  Future<TelemetryPoint?> performLiveTick() async {
    if (_disposed || _isTicking || _isSimulating) return null;
    _isTicking = true;
    _tickCounter++;

    try {
      if (isLiveBalticMode && _attackMode == AttackMode.nominal) {
        final synced = await syncLiveBalticShips(showLoading: false);
        return synced.isNotEmpty ? synced.first : latestPoint;
      }

      final nextPoint = _buildNextCorridorPoint();
      final inserted = await _endpoint.ingestTelemetry(nextPoint);
      if (_disposed) return inserted;

      _advanceRouteProgress();
      _isFetching = false;
      await refresh(showLoading: false);
      return inserted;
    } catch (error) {
      if (_disposed) return null;
      _errorMessage = error.toString();
      _safeNotify();
      return null;
    } finally {
      _isTicking = false;
    }
  }

  void _advanceRouteProgress() {
    _routeProgress += 0.025;
    if (_routeProgress > 1.0) {
      _routeProgress = 0.04;
    }
  }

  TelemetryPoint _buildNextCorridorPoint() {
    final isAviation = _isAviationId(_selectedVesselId);
    final nominalSpeed = isAviation
        ? 420.0
        : _selectedCorridor.nominalSpeedKnots;
    final defaultHeading = _selectedCorridor.headingDegrees;
    final trusted = latestTrustedPoint;

    final baseLat = trusted?.latitude ?? _selectedCorridor.startLat;
    final baseLon = trusted?.longitude ?? _selectedCorridor.startLon;
    final speed = (trusted != null && trusted.reportedSpeedKnots > 0)
        ? trusted.reportedSpeedKnots
        : nominalSpeed;
    final heading = trusted?.headingDegrees ?? defaultHeading;
    final latestTime = (latestPoint?.timestamp ?? DateTime.now().toUtc())
        .toUtc();

    switch (_attackMode) {
      case AttackMode.nominal:
        final nextTime = trusted == null
            ? DateTime.now().toUtc()
            : latestTime.add(const Duration(seconds: 10));
        final nextPos = trusted == null
            ? (latitude: baseLat, longitude: baseLon)
            : _predictDeadReckoning(baseLat, baseLon, speed, heading, 10.0);
        return TelemetryPoint(
          vesselId: _selectedVesselId,
          timestamp: nextTime,
          latitude: nextPos.latitude,
          longitude: nextPos.longitude,
          reportedSpeedKnots: speed,
          headingDegrees: heading,
          isSpoofed: false,
          driftMeters: 0.0,
        );

      case AttackMode.teleportJump:
        final nextTime = latestTime.add(const Duration(seconds: 2));
        final jumpSpeedKnots = (15000.0 / 2.0) * _mpsToKnots;
        final jumpPos = _predictDeadReckoning(
          baseLat,
          baseLon,
          jumpSpeedKnots,
          (heading + 60.0) % 360.0,
          2.0,
        );
        return TelemetryPoint(
          vesselId: _selectedVesselId,
          timestamp: nextTime,
          latitude: jumpPos.latitude,
          longitude: jumpPos.longitude,
          reportedSpeedKnots: speed,
          headingDegrees: heading,
          isSpoofed: false,
          driftMeters: 0.0,
        );

      case AttackMode.gradualDrift:
        _gradualDriftAnchor ??= trusted;
        _gradualDriftStep++;
        final anchor = _gradualDriftAnchor;
        final nextTime = latestTime.add(const Duration(seconds: 10));
        final anchorLat = anchor?.latitude ?? baseLat;
        final anchorLon = anchor?.longitude ?? baseLon;
        final expected = _predictDeadReckoning(
          anchorLat,
          anchorLon,
          speed,
          heading,
          10.0 * _gradualDriftStep,
        );
        final cumulativeDrift = 120.0 * _gradualDriftStep;
        final drifted = _predictDeadReckoning(
          expected.latitude,
          expected.longitude,
          cumulativeDrift * _mpsToKnots,
          (heading + 90.0) % 360.0,
          1.0,
        );
        return TelemetryPoint(
          vesselId: _selectedVesselId,
          timestamp: nextTime,
          latitude: drifted.latitude,
          longitude: drifted.longitude,
          reportedSpeedKnots: speed,
          headingDegrees: heading,
          isSpoofed: false,
          driftMeters: 0.0,
        );

      case AttackMode.speedAnomaly:
        final nextTime = latestTime.add(const Duration(seconds: 10));
        final anomalyKnots = isAviation ? 820.0 : 140.0;
        final spikedPos = _predictDeadReckoning(
          baseLat,
          baseLon,
          anomalyKnots,
          heading,
          10.0,
        );
        return TelemetryPoint(
          vesselId: _selectedVesselId,
          timestamp: nextTime,
          latitude: spikedPos.latitude,
          longitude: spikedPos.longitude,
          reportedSpeedKnots: speed,
          headingDegrees: heading,
          isSpoofed: false,
          driftMeters: 0.0,
        );
    }
  }

  /// Restores `NOMINAL` mode, clears old spoofed track data for
  /// [selectedVesselId] in PostgreSQL, resets drift/progress, and immediately
  /// ingests a fresh nominal baseline point.
  Future<void> resetNominalTrack() async {
    if (_disposed || _isSimulating) return;
    _isSimulating = true;
    _attackMode = AttackMode.nominal;
    _gradualDriftStep = 0;
    _gradualDriftAnchor = null;
    _routeProgress = 0.05;
    _errorMessage = null;
    _safeNotify();

    try {
      await _endpoint.clearTrack(_selectedVesselId);
      if (isLiveBalticMode) {
        await syncLiveBalticShips(showLoading: false);
      } else {
        final isAviation = _isAviationId(_selectedVesselId);
        await _endpoint.ingestTelemetry(
          TelemetryPoint(
            vesselId: _selectedVesselId,
            timestamp: DateTime.now().toUtc(),
            latitude: _selectedCorridor.startLat,
            longitude: _selectedCorridor.startLon,
            reportedSpeedKnots: isAviation
                ? 420.0
                : _selectedCorridor.nominalSpeedKnots,
            headingDegrees: _selectedCorridor.headingDegrees,
            isSpoofed: false,
            driftMeters: 0.0,
          ),
        );
        if (_disposed) return;
        _isFetching = false;
        await refresh(showLoading: false);
      }
    } catch (error) {
      if (_disposed) return;
      _errorMessage = error.toString();
    } finally {
      _isSimulating = false;
      _safeNotify();
    }
  }

  /// Deletes all persisted telemetry & alerts for [selectedVesselId] without
  /// re-seeding a point (used by Settings "Reset Database Telemetry").
  Future<int> resetDatabaseTelemetry() async {
    if (_disposed || _isSimulating) return 0;
    _isSimulating = true;
    _attackMode = AttackMode.nominal;
    _gradualDriftStep = 0;
    _gradualDriftAnchor = null;
    _routeProgress = 0.0;
    _errorMessage = null;
    _safeNotify();

    try {
      final deleted = await _endpoint.clearTrack(_selectedVesselId);
      if (_disposed) return deleted;
      _telemetryHistory = const [];
      _isFetching = false;
      await refresh(showLoading: false);
      return deleted;
    } catch (error) {
      if (_disposed) return 0;
      _errorMessage = error.toString();
      return 0;
    } finally {
      _isSimulating = false;
      _safeNotify();
    }
  }

  /// Triggers `client.telemetry.simulateSpoofAttack` for [selectedVesselId],
  /// arms [AttackMode.teleportJump] so subsequent live ticks remain spoofed
  /// until reset, and immediately refreshes the telemetry and alert feeds.
  Future<void> triggerSpoofSimulation() async {
    _attackMode = AttackMode.teleportJump;
    _safeNotify();
    await _runSimulation(
      () => _endpoint.simulateSpoofAttack(_selectedVesselId),
    );
  }

  /// Triggers `client.telemetry.simulateScenario` for [selectedVesselId]
  /// (`TELEPORT_JUMP`, `GRADUAL_DRIFT`, or `SPEED_ANOMALY`) and refreshes.
  Future<List<TelemetryPoint>> triggerScenario(String scenarioType) async {
    switch (scenarioType.trim().toUpperCase()) {
      case 'TELEPORT_JUMP':
        _attackMode = AttackMode.teleportJump;
      case 'GRADUAL_DRIFT':
        _attackMode = AttackMode.gradualDrift;
      case 'SPEED_ANOMALY':
        _attackMode = AttackMode.speedAnomaly;
      default:
        _attackMode = AttackMode.nominal;
    }
    _safeNotify();
    return _runSimulation(
      () => _endpoint.simulateScenario(_selectedVesselId, scenarioType),
    );
  }

  /// Manually injects a custom [TelemetryPoint] for [selectedVesselId]
  /// through `client.telemetry.ingestTelemetry` and refreshes the feed.
  Future<TelemetryPoint?> injectCustomTelemetry({
    required double latitude,
    required double longitude,
    required double reportedSpeedKnots,
    double headingDegrees = 135.0,
    String? vesselIdOverride,
  }) async {
    if (_disposed || _isSimulating) return null;
    _isSimulating = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final targetVessel = (vesselIdOverride?.trim().isNotEmpty ?? false)
          ? vesselIdOverride!.trim()
          : _selectedVesselId;
      if (targetVessel != _selectedVesselId) {
        _selectedVesselId = targetVessel;
      }

      final latest = latestPoint;
      final timestamp = latest != null
          ? latest.timestamp.toUtc().add(const Duration(seconds: 10))
          : DateTime.now().toUtc();

      final inserted = await _endpoint.ingestTelemetry(
        TelemetryPoint(
          vesselId: targetVessel,
          timestamp: timestamp,
          latitude: latitude,
          longitude: longitude,
          reportedSpeedKnots: reportedSpeedKnots,
          headingDegrees: headingDegrees,
          isSpoofed: false,
          driftMeters: 0.0,
        ),
      );
      if (_disposed) return inserted;
      _isFetching = false;
      await refresh(showLoading: false);
      return inserted;
    } catch (error) {
      if (_disposed) return null;
      _errorMessage = error.toString();
      return null;
    } finally {
      _isSimulating = false;
      _safeNotify();
    }
  }

  Future<List<TelemetryPoint>> _runSimulation(
    Future<List<TelemetryPoint>> Function() action,
  ) async {
    if (_disposed || _isSimulating) return const [];
    _isSimulating = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final injected = await action();
      if (_disposed) return injected;
      _advanceRouteProgress();
      _isFetching = false;
      await refresh(showLoading: false);
      return injected;
    } catch (error) {
      if (_disposed) return const [];
      _errorMessage = error.toString();
      return const [];
    } finally {
      _isSimulating = false;
      _safeNotify();
    }
  }

  /// Formats active spoofing alerts as a structured JSON incident report.
  String buildIncidentReportJson() {
    final payload = {
      'reportGeneratedAtUtc': DateTime.now().toUtc().toIso8601String(),
      'selectedVesselId': _selectedVesselId,
      'spoofingActive': isSpoofedActive,
      'currentDriftMeters': currentDriftMeters,
      'shieldIntegrityPercent': shieldIntegrityPercent,
      'alertCount': _activeAlerts.length,
      'alerts': [
        for (final alert in _activeAlerts)
          {
            'id': alert.id,
            'vesselId': alert.vesselId,
            'detectedAtUtc': alert.detectedAt.toUtc().toIso8601String(),
            'severity': alert.severity,
            'calculatedSpeedKnots': alert.calculatedSpeedKnots,
            'driftMeters': alert.driftMeters,
            'latitude': alert.latitude,
            'longitude': alert.longitude,
            'reason': alert.reason,
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static bool _isAviationId(String vesselId) {
    final up = vesselId.toUpperCase();
    return up.contains('AIR') || up.contains('FLT') || up.contains('UAV');
  }

  static ({double latitude, double longitude}) _predictDeadReckoning(
    double prevLat,
    double prevLon,
    double speedKnots,
    double headingDegrees,
    double deltaSeconds,
  ) {
    if (deltaSeconds <= 0.0 || speedKnots == 0.0) {
      return (latitude: prevLat, longitude: prevLon);
    }
    final dist = speedKnots * _knotsToMps * deltaSeconds;
    final angDist = dist / _earthRadiusMeters;
    final lat1 = prevLat * math.pi / 180.0;
    final lon1 = prevLon * math.pi / 180.0;
    final bearing = headingDegrees * math.pi / 180.0;

    final lat2 = math.asin(
      (math.sin(lat1) * math.cos(angDist) +
              math.cos(lat1) * math.sin(angDist) * math.cos(bearing))
          .clamp(-1.0, 1.0),
    );
    final lon2 =
        lon1 +
        math.atan2(
          math.sin(bearing) * math.sin(angDist) * math.cos(lat1),
          math.cos(angDist) - math.sin(lat1) * math.sin(lat2),
        );
    final lonDeg = lon2 * 180.0 / math.pi;
    final normLon = ((lonDeg + 180.0) % 360.0 + 360.0) % 360.0 - 180.0;
    return (latitude: lat2 * 180.0 / math.pi, longitude: normLon);
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    _pollTimer = null;
    super.dispose();
  }
}
