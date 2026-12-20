// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../controllers/nav_shield_controller.dart';
import '../models/dashboard_mock_data.dart';
import '../theme/nav_shield_theme.dart';

/// Center-bottom card displaying a clean borderless Telemetry & Alert Feed table
/// populated directly from Serverpod `activeAlerts` and `telemetryHistory`.
class TelemetryTableCard extends StatelessWidget {
  const TelemetryTableCard({
    super.key,
    required this.telemetryHistory,
    required this.activeAlerts,
    required this.searchQuery,
    required this.isLoading,
    this.selectedCorridor = CorridorPreset.all,
    this.statusFilter = TelemetryStatusFilter.all,
    this.minDriftMeters = 0.0,
    this.isLiveBalticMode = false,
  });

  final List<TelemetryPoint> telemetryHistory;
  final List<SpoofingAlert> activeAlerts;
  final String searchQuery;
  final bool isLoading;
  final CorridorPreset selectedCorridor;
  final TelemetryStatusFilter statusFilter;
  final double minDriftMeters;
  final bool isLiveBalticMode;

  List<_LiveFeedRowData> _buildRows() {
    final rows = <_LiveFeedRowData>[];

    for (final alert in activeAlerts) {
      rows.add(
        _LiveFeedRowData(
          vesselId: alert.vesselId,
          timestamp: alert.detectedAt,
          reportedSpeedKnots: null,
          calculatedSpeedKnots: alert.calculatedSpeedKnots,
          driftMeters: alert.driftMeters,
          severity: _parseSeverity(alert.severity),
          isSpoofed: true,
          subtitle: alert.reason,
        ),
      );
    }

    for (final point in telemetryHistory) {
      if (point.isSpoofed &&
          activeAlerts.any(
            (a) =>
                a.vesselId == point.vesselId &&
                (a.driftMeters - point.driftMeters).abs() < 0.1,
          )) {
        continue;
      }

      rows.add(
        _LiveFeedRowData(
          vesselId: point.vesselId,
          timestamp: point.timestamp,
          reportedSpeedKnots: point.reportedSpeedKnots,
          calculatedSpeedKnots: point.reportedSpeedKnots,
          driftMeters: point.driftMeters,
          severity: point.isSpoofed
              ? AlertSeverity.critical
              : AlertSeverity.nominal,
          isSpoofed: point.isSpoofed,
          subtitle: null,
        ),
      );
    }

    rows.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final query = searchQuery.trim().toLowerCase();
    return rows.where((r) {
      if (!isLiveBalticMode &&
          selectedCorridor != CorridorPreset.all &&
          r.vesselId != selectedCorridor.vesselId) {
        return false;
      }
      if (statusFilter == TelemetryStatusFilter.nominalOnly && r.isSpoofed) {
        return false;
      }
      if (statusFilter == TelemetryStatusFilter.spoofedOnly && !r.isSpoofed) {
        return false;
      }
      if (r.driftMeters < minDriftMeters) {
        return false;
      }
      if (query.isNotEmpty && !r.vesselId.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  AlertSeverity _parseSeverity(String raw) {
    return switch (raw.toUpperCase()) {
      'CRITICAL' => AlertSeverity.critical,
      'MEDIUM' => AlertSeverity.medium,
      'LOW' => AlertSeverity.low,
      _ => AlertSeverity.nominal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final rows = _buildRows();

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'Telemetry & Alert Feed',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NavShieldTypography.display(
                    size: 16,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              StatusPillBadge(
                label: '${rows.length} EVENTS',
                backgroundColor: NavShieldColors.cobaltPillBg,
                foregroundColor: NavShieldColors.cobaltAccent,
                borderColor: NavShieldColors.cobaltPillBorder,
              ),
              const SizedBox(width: 10),
              Text(
                'LIVE STREAM',
                style: NavShieldTypography.tabular(
                  size: 11,
                  weight: FontWeight.w700,
                  color: NavShieldColors.electricLime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _TableHeaderRow(),
          const SizedBox(height: 6),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: isLoading
                        ? const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: NavShieldColors.electricLime,
                          )
                        : Text(
                            'No telemetry or alert events yet. Click Simulate Spoof Attack to populate the live feed.',
                            textAlign: TextAlign.center,
                            style: NavShieldTypography.body(
                              size: 12,
                              color: NavShieldColors.textMuted,
                            ),
                          ),
                  )
                : ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) =>
                        _TelemetryRow(item: rows[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LiveFeedRowData {
  const _LiveFeedRowData({
    required this.vesselId,
    required this.timestamp,
    required this.reportedSpeedKnots,
    required this.calculatedSpeedKnots,
    required this.driftMeters,
    required this.severity,
    required this.isSpoofed,
    required this.subtitle,
  });

  final String vesselId;
  final DateTime timestamp;
  final double? reportedSpeedKnots;
  final double calculatedSpeedKnots;
  final double driftMeters;
  final AlertSeverity severity;
  final bool isSpoofed;
  final String? subtitle;
}

class _TableHeaderRow extends StatelessWidget {
  const _TableHeaderRow();

  @override
  Widget build(BuildContext context) {
    final headerStyle = NavShieldTypography.body(
      size: 11,
      weight: FontWeight.w600,
      color: NavShieldColors.textMuted,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 28),
          Expanded(flex: 3, child: Text('VESSEL ID', style: headerStyle)),
          Expanded(flex: 2, child: Text('UTC', style: headerStyle)),
          Expanded(flex: 3, child: Text('CALC SPEED', style: headerStyle)),
          Expanded(flex: 2, child: Text('DRIFT', style: headerStyle)),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('SEVERITY', style: headerStyle),
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryRow extends StatelessWidget {
  const _TelemetryRow({required this.item});

  final _LiveFeedRowData item;

  @override
  Widget build(BuildContext context) {
    final (badgeLabel, badgeColor, badgeBg) = switch (item.severity) {
      AlertSeverity.nominal => (
        'NOMINAL',
        NavShieldColors.electricLime,
        NavShieldColors.electricLime.withValues(alpha: 0.14),
      ),
      AlertSeverity.low => (
        'LOW',
        NavShieldColors.cobaltAccent,
        NavShieldColors.cobaltPillBg,
      ),
      AlertSeverity.medium => (
        'MEDIUM',
        NavShieldColors.amberWarning,
        NavShieldColors.amberWarning.withValues(alpha: 0.16),
      ),
      AlertSeverity.critical => (
        'CRITICAL',
        NavShieldColors.neonCrimson,
        NavShieldColors.neonCrimsonBg,
      ),
    };

    final driftLabel = item.driftMeters >= 1000
        ? '${(item.driftMeters / 1000).toStringAsFixed(2)} km'
        : '${item.driftMeters.toStringAsFixed(1)} m';

    final speedLabel = item.reportedSpeedKnots != null
        ? '${item.reportedSpeedKnots!.toStringAsFixed(1)} kt'
        : '${item.calculatedSpeedKnots.toStringAsFixed(1)} kt';

    final utc = item.timestamp.toUtc();
    final timeLabel =
        '${utc.hour.toString().padLeft(2, '0')}:'
        '${utc.minute.toString().padLeft(2, '0')}:'
        '${utc.second.toString().padLeft(2, '0')}';

    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: item.severity == AlertSeverity.critical
            ? NavShieldColors.neonCrimson.withValues(alpha: 0.08)
            : const Color(0x33090E1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            item.isSpoofed
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline_rounded,
            size: 16,
            color: item.isSpoofed
                ? (item.severity == AlertSeverity.critical
                      ? NavShieldColors.neonCrimson
                      : NavShieldColors.amberWarning)
                : NavShieldColors.electricLime,
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              item.vesselId,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 12,
                weight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              timeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 12,
                color: NavShieldColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              speedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 12,
                color: item.severity == AlertSeverity.critical
                    ? NavShieldColors.neonCrimson
                    : NavShieldColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              driftLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 12,
                color: item.isSpoofed
                    ? NavShieldColors.neonCrimson
                    : NavShieldColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: StatusPillBadge(
                  label: badgeLabel,
                  backgroundColor: badgeBg,
                  foregroundColor: badgeColor,
                  borderColor: badgeColor.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (item.subtitle == null) return row;
    return Tooltip(message: item.subtitle!, child: row);
  }
}
