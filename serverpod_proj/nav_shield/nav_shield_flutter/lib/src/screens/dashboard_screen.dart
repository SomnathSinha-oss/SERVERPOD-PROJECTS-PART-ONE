import 'dart:async';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../controllers/nav_shield_controller.dart';
import '../models/dashboard_mock_data.dart';
import '../theme/nav_shield_theme.dart';
import '../widgets/alerts_view.dart';
import '../widgets/data_source_toggle_pill.dart';
import '../widgets/filter_corridors_sheet.dart';
import '../widgets/gnss_integrity_panel.dart';
import '../widgets/left_bento_column.dart';
import '../widgets/live_radar_view.dart';
import '../widgets/settings_view.dart';
import '../widgets/signal_analytics_dialog.dart';
import '../widgets/simulator_view.dart';
import '../widgets/sub_header_row.dart';
import '../widgets/tactical_map_card.dart';
import '../widgets/telemetry_table_card.dart';
import '../widgets/top_nav_bar.dart';

/// Main responsive desktop/web bento dashboard shell wired to live
/// Serverpod telemetry and PostgreSQL persistence via [NavShieldController].
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.controller,
  });

  final NavShieldController? controller;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late final NavShieldController _controller;
  late final bool _ownsController;

  int _activeTabIndex = 0;
  String _searchQuery = '';

  String get _activeTabTitle => DashboardMockData.navTabs[_activeTabIndex];

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? NavShieldController();
    _controller.startMonitoring();

    _searchController.addListener(() {
      if (_searchQuery != _searchController.text) {
        setState(() => _searchQuery = _searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleSimulateSpoofAttack() async {
    await _controller.triggerSpoofSimulation();
    if (!mounted) return;

    if (_controller.errorMessage != null) {
      _showStatusSnackBar(
        'Failed to contact Serverpod backend: ${_controller.errorMessage}',
        isAlert: true,
      );
    } else {
      _showStatusSnackBar(
        'Spoof attack simulated for ${_controller.selectedVesselId}: 5 nominal + 2 spoofed points persisted.',
        isAlert: _controller.isSpoofedActive,
      );
    }
  }

  Future<void> _handleResetNominalTrack() async {
    await _controller.resetNominalTrack();
    if (!mounted) return;

    if (_controller.errorMessage != null) {
      _showStatusSnackBar(
        'Reset failed: ${_controller.errorMessage}',
        isAlert: true,
      );
    } else {
      _showStatusSnackBar(
        'Nominal track restored for ${_controller.selectedVesselId}; fresh baseline persisted to PostgreSQL.',
      );
    }
  }

  Future<void> _handleVerifyLock() async {
    await _controller.refresh(showLoading: false);
    if (!mounted) return;
    _showStatusSnackBar(
      _controller.isSpoofedActive
          ? 'Verification failed: active GPS spoofing anomaly (${_controller.currentDriftMeters.toStringAsFixed(1)} m drift).'
          : 'GNSS lock verified against Serverpod dead-reckoning telemetry.',
      isAlert: _controller.isSpoofedActive,
    );
  }

  Future<void> _handleExportReport() async {
    final report = _controller.buildIncidentReportJson();
    await Clipboard.setData(ClipboardData(text: report));
    if (!mounted) return;
    _showStatusSnackBar(
      'Copied JSON incident report (${_controller.activeAlerts.length} active alerts) to clipboard.',
    );
  }

  void _inspectAlertFromBell(SpoofingAlert alert) {
    unawaited(showAlertInspectionDialog(context, alert));
  }

  void _showStatusSnackBar(String message, {bool isAlert = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: NavShieldColors.cardSurfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isAlert
                  ? NavShieldColors.neonCrimson.withValues(alpha: 0.6)
                  : NavShieldColors.electricLime.withValues(alpha: 0.45),
            ),
          ),
          content: Text(
            message,
            style: NavShieldTypography.body(
              size: 13,
              color: NavShieldColors.textPrimary,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () {
          _searchFocusNode.requestFocus();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: NavShieldColors.backgroundTop,
          body: Stack(
            children: [
              const _AmbientBackground(),
              SafeArea(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    return LayoutBuilder(
                      builder: (context, viewport) {
                        final isDesktopBento = viewport.maxWidth >= 1120;
                        final isCompactNav = viewport.maxWidth < 980;
                        final horizontalPad = viewport.maxWidth >= 1280
                            ? 28.0
                            : 18.0;

                        final bentoHeight = math.max(
                          700.0,
                          viewport.maxHeight - (isCompactNav ? 200.0 : 158.0),
                        );

                        return SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPad,
                            vertical: 18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TopNavBar(
                                activeTabIndex: _activeTabIndex,
                                activeAlerts: _controller.activeAlerts,
                                isLiveMonitoring: _controller.isLiveMonitoring,
                                onTabSelected: (index) =>
                                    setState(() => _activeTabIndex = index),
                                onSearchPressed: () =>
                                    _searchFocusNode.requestFocus(),
                                onInspectAlert: _inspectAlertFromBell,
                                onViewAllAlerts: () =>
                                    setState(() => _activeTabIndex = 2),
                              ),
                              if (isCompactNav) ...[
                                const SizedBox(height: 12),
                                CompactTabRow(
                                  activeTabIndex: _activeTabIndex,
                                  onTabSelected: (index) =>
                                      setState(() => _activeTabIndex = index),
                                ),
                              ],
                              const SizedBox(height: 20),
                              SubHeaderRow(
                                title: _activeTabTitle,
                                searchController: _searchController,
                                searchFocusNode: _searchFocusNode,
                                dataSourceMode: _controller.dataSourceMode,
                                onDataSourceChanged: (mode) =>
                                    switchDataSourceMode(_controller, mode),
                                hasActiveFilter: _controller.hasActiveFilters,
                                onFilterPressed: () => unawaited(
                                  showFilterCorridorsSheet(
                                    context,
                                    _controller,
                                  ),
                                ),
                                onAnalyticsPressed: () => unawaited(
                                  showSignalAnalyticsDialog(
                                    context,
                                    _controller,
                                  ),
                                ),
                              ),
                              if (_controller.errorMessage != null) ...[
                                const SizedBox(height: 12),
                                _BackendStatusBanner(
                                  message: _controller.errorMessage!,
                                  onRetry: () => unawaited(
                                    _controller.refresh(showLoading: true),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  final slide = Tween<Offset>(
                                    begin: const Offset(0, 0.02),
                                    end: Offset.zero,
                                  ).animate(animation);
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: slide,
                                      child: child,
                                    ),
                                  );
                                },
                                child: KeyedSubtree(
                                  key: ValueKey(_activeTabIndex),
                                  child: _buildActiveTabBody(
                                    isDesktopBento: isDesktopBento,
                                    bentoHeight: bentoHeight,
                                  ),
                                ),
                              ),
                              if (_controller.isLiveBalticMode) ...[
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'AIS Data: Fintraffic / digitraffic.fi (CC 4.0 BY)',
                                    style: NavShieldTypography.body(
                                      size: 11,
                                      color: NavShieldColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabBody({
    required bool isDesktopBento,
    required double bentoHeight,
  }) {
    switch (_activeTabIndex) {
      case 1:
        return LiveRadarView(
          controller: _controller,
          onSimulateSpoofAttack: () => unawaited(_handleSimulateSpoofAttack()),
          onResetNominalTrack: () => unawaited(_handleResetNominalTrack()),
        );
      case 2:
        return AlertsView(
          controller: _controller,
          searchQuery: _searchQuery,
          onExportReport: () => unawaited(_handleExportReport()),
        );
      case 3:
        return SimulatorView(
          controller: _controller,
          onFeedback: _showStatusSnackBar,
        );
      case 4:
        return SettingsView(
          controller: _controller,
          onFeedback: _showStatusSnackBar,
        );
      case 0:
      default:
        if (isDesktopBento) {
          return SizedBox(
            height: bentoHeight,
            child: _DesktopBentoGrid(
              controller: _controller,
              searchQuery: _searchQuery,
              onSimulateSpoofAttack: () =>
                  unawaited(_handleSimulateSpoofAttack()),
              onResetNominalTrack: () => unawaited(_handleResetNominalTrack()),
              onViewDiagnostics: () => _showStatusSnackBar(
                'Stream: ${_controller.isLiveMonitoring ? 'LIVE (${_controller.pollInterval.inSeconds}s)' : 'PAUSED'} • '
                'Integrity: ${_controller.shieldIntegrityPercent}% • Alerts: ${_controller.activeAlerts.length}',
              ),
              onExportReport: () => unawaited(_handleExportReport()),
              onVerifyLock: () => unawaited(_handleVerifyLock()),
            ),
          );
        }
        return _StackedResponsiveBento(
          controller: _controller,
          searchQuery: _searchQuery,
          onSimulateSpoofAttack: () => unawaited(_handleSimulateSpoofAttack()),
          onResetNominalTrack: () => unawaited(_handleResetNominalTrack()),
          onViewDiagnostics: () => _showStatusSnackBar(
            'Stream: ${_controller.isLiveMonitoring ? 'LIVE (${_controller.pollInterval.inSeconds}s)' : 'PAUSED'} • '
            'Integrity: ${_controller.shieldIntegrityPercent}% • Alerts: ${_controller.activeAlerts.length}',
          ),
          onExportReport: () => unawaited(_handleExportReport()),
          onVerifyLock: () => unawaited(_handleVerifyLock()),
        );
    }
  }
}

class _BackendStatusBanner extends StatelessWidget {
  const _BackendStatusBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: NavShieldColors.neonCrimsonBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: NavShieldColors.neonCrimson.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: NavShieldColors.neonCrimson,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Serverpod telemetry unreachable ($message)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.body(
                size: 12,
                color: NavShieldColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          NavShieldPillButton(
            label: 'Retry',
            verticalPadding: 6,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NavShieldColors.backgroundTop,
            NavShieldColors.backgroundBottom,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -140,
            left: 120,
            child: _RadialGlowOrb(
              diameter: 560,
              color: NavShieldColors.ambientCobalt.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: -180,
            right: -80,
            child: _RadialGlowOrb(
              diameter: 640,
              color: NavShieldColors.ambientDeepBlue.withValues(alpha: 0.28),
            ),
          ),
          Positioned(
            top: 220,
            right: 320,
            child: _RadialGlowOrb(
              diameter: 420,
              color: NavShieldColors.ambientCobalt.withValues(alpha: 0.10),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadialGlowOrb extends StatelessWidget {
  const _RadialGlowOrb({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _DesktopBentoGrid extends StatelessWidget {
  const _DesktopBentoGrid({
    required this.controller,
    required this.searchQuery,
    required this.onSimulateSpoofAttack,
    required this.onResetNominalTrack,
    required this.onViewDiagnostics,
    required this.onExportReport,
    required this.onVerifyLock,
  });

  final NavShieldController controller;
  final String searchQuery;
  final VoidCallback onSimulateSpoofAttack;
  final VoidCallback onResetNominalTrack;
  final VoidCallback onViewDiagnostics;
  final VoidCallback onExportReport;
  final VoidCallback onVerifyLock;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left Column (~25%)
        Expanded(
          flex: 25,
          child: SingleChildScrollView(
            child: LeftBentoColumn(
              vesselId: controller.selectedVesselId,
              latestPoint: controller.latestPoint,
              isSpoofedActive: controller.isSpoofedActive,
              currentDriftMeters: controller.currentDriftMeters,
              shieldIntegrityPercent: controller.shieldIntegrityPercent,
              isSimulating: controller.isSimulating,
              originCode: controller.activeOriginCode,
              destinationCode: controller.activeDestinationCode,
              corridorSubtitle: controller.activeCorridorSubtitle,
              isLiveBalticMode: controller.isLiveBalticMode,
              balticFleet: controller.balticFleet,
              onSelectVessel: (id) => unawaited(controller.selectVessel(id)),
              onSimulateSpoofAttack: onSimulateSpoofAttack,
              onResetNominalTrack: onResetNominalTrack,
              onViewDiagnostics: onViewDiagnostics,
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Center Column (~45%)
        Expanded(
          flex: 45,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 56,
                child: TacticalMapCard(
                  vesselId: controller.selectedVesselId,
                  telemetryHistory: controller.telemetryHistory,
                  isSpoofedActive: controller.isSpoofedActive,
                  currentDriftMeters: controller.currentDriftMeters,
                  routeProgress: controller.routeProgress,
                  driftThresholdMeters: controller.driftThresholdMeters,
                  isLoading: controller.isLoading,
                  isSimulating: controller.isSimulating,
                  originCode: controller.activeOriginCode,
                  destinationCode: controller.activeDestinationCode,
                  corridorBadgeLabel: controller.isLiveBalticMode
                      ? 'BALTIC SEA • LIVE AIS'
                      : null,
                  onSimulateSpoofAttack: onSimulateSpoofAttack,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                flex: 44,
                child: TelemetryTableCard(
                  telemetryHistory: controller.telemetryHistory,
                  activeAlerts: controller.activeAlerts,
                  searchQuery: searchQuery,
                  isLoading: controller.isLoading,
                  selectedCorridor: controller.selectedCorridor,
                  statusFilter: controller.statusFilter,
                  minDriftMeters: controller.minDriftMetersFilter,
                  isLiveBalticMode: controller.isLiveBalticMode,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Right Column (~30%)
        Expanded(
          flex: 30,
          child: GnssIntegrityPanel(
            isSpoofedActive: controller.isSpoofedActive,
            currentDriftMeters: controller.currentDriftMeters,
            activeAlertCount: controller.activeAlerts.length,
            channels: controller.liveChannels,
            onExportReport: onExportReport,
            onVerifyLock: onVerifyLock,
          ),
        ),
      ],
    );
  }
}

class _StackedResponsiveBento extends StatelessWidget {
  const _StackedResponsiveBento({
    required this.controller,
    required this.searchQuery,
    required this.onSimulateSpoofAttack,
    required this.onResetNominalTrack,
    required this.onViewDiagnostics,
    required this.onExportReport,
    required this.onVerifyLock,
  });

  final NavShieldController controller;
  final String searchQuery;
  final VoidCallback onSimulateSpoofAttack;
  final VoidCallback onResetNominalTrack;
  final VoidCallback onViewDiagnostics;
  final VoidCallback onExportReport;
  final VoidCallback onVerifyLock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LeftBentoColumn(
          vesselId: controller.selectedVesselId,
          latestPoint: controller.latestPoint,
          isSpoofedActive: controller.isSpoofedActive,
          currentDriftMeters: controller.currentDriftMeters,
          shieldIntegrityPercent: controller.shieldIntegrityPercent,
          isSimulating: controller.isSimulating,
          originCode: controller.activeOriginCode,
          destinationCode: controller.activeDestinationCode,
          corridorSubtitle: controller.activeCorridorSubtitle,
          isLiveBalticMode: controller.isLiveBalticMode,
          balticFleet: controller.balticFleet,
          onSelectVessel: (id) => unawaited(controller.selectVessel(id)),
          onSimulateSpoofAttack: onSimulateSpoofAttack,
          onResetNominalTrack: onResetNominalTrack,
          onViewDiagnostics: onViewDiagnostics,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 360,
          child: TacticalMapCard(
            vesselId: controller.selectedVesselId,
            telemetryHistory: controller.telemetryHistory,
            isSpoofedActive: controller.isSpoofedActive,
            currentDriftMeters: controller.currentDriftMeters,
            routeProgress: controller.routeProgress,
            driftThresholdMeters: controller.driftThresholdMeters,
            isLoading: controller.isLoading,
            isSimulating: controller.isSimulating,
            originCode: controller.activeOriginCode,
            destinationCode: controller.activeDestinationCode,
            corridorBadgeLabel: controller.isLiveBalticMode
                ? 'BALTIC SEA • LIVE AIS'
                : null,
            onSimulateSpoofAttack: onSimulateSpoofAttack,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: TelemetryTableCard(
            telemetryHistory: controller.telemetryHistory,
            activeAlerts: controller.activeAlerts,
            searchQuery: searchQuery,
            isLoading: controller.isLoading,
            selectedCorridor: controller.selectedCorridor,
            statusFilter: controller.statusFilter,
            minDriftMeters: controller.minDriftMetersFilter,
            isLiveBalticMode: controller.isLiveBalticMode,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 640,
          child: GnssIntegrityPanel(
            isSpoofedActive: controller.isSpoofedActive,
            currentDriftMeters: controller.currentDriftMeters,
            activeAlertCount: controller.activeAlerts.length,
            channels: controller.liveChannels,
            onExportReport: onExportReport,
            onVerifyLock: onVerifyLock,
          ),
        ),
      ],
    );
  }
}
