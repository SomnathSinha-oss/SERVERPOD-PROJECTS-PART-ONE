import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';

/// Full filterable spoofing alert log with severity pills and click-to-inspect
/// modal displaying Haversine vs. dead-reckoning kinematic breakdown.
class AlertsView extends StatefulWidget {
  const AlertsView({
    super.key,
    required this.controller,
    required this.searchQuery,
    required this.onExportReport,
  });

  final NavShieldController controller;
  final String searchQuery;
  final VoidCallback onExportReport;

  @override
  State<AlertsView> createState() => _AlertsViewState();
}

class _AlertsViewState extends State<AlertsView> {
  String _selectedSeverity = 'ALL';

  static const _severities = ['ALL', 'LOW', 'MEDIUM', 'CRITICAL'];

  List<SpoofingAlert> get _filteredAlerts {
    final query = widget.searchQuery.trim().toLowerCase();
    return widget.controller.activeAlerts.where((alert) {
      if (!widget.controller.matchesAlertFilter(alert)) {
        return false;
      }
      if (_selectedSeverity != 'ALL' &&
          alert.severity.toUpperCase() != _selectedSeverity) {
        return false;
      }
      if (query.isNotEmpty) {
        return alert.vesselId.toLowerCase().contains(query) ||
            alert.reason.toLowerCase().contains(query);
      }
      return true;
    }).toList();
  }

  void _openAlertModal(SpoofingAlert alert) {
    unawaited(showAlertInspectionDialog(context, alert));
  }

  @override
  Widget build(BuildContext context) {
    final allAlerts = widget.controller.activeAlerts;
    final filtered = _filteredAlerts;

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Spoofing Alert Log',
                    style: NavShieldTypography.display(
                      size: 20,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Click any incident row to inspect Haversine kinematics vs. dead-reckoning drift.',
                    style: NavShieldTypography.body(
                      size: 12,
                      color: NavShieldColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final sev in _severities)
                    _SeverityFilterPill(
                      label: sev,
                      count: sev == 'ALL'
                          ? allAlerts.length
                          : allAlerts
                                .where((a) => a.severity.toUpperCase() == sev)
                                .length,
                      isSelected: _selectedSeverity == sev,
                      onTap: () => setState(() => _selectedSeverity = sev),
                    ),
                  NavShieldPillButton(
                    label: 'Export Report',
                    icon: Icons.copy_all_rounded,
                    verticalPadding: 9,
                    onPressed: widget.onExportReport,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
              decoration: BoxDecoration(
                color: const Color(0x4D090E1A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: NavShieldColors.cardBorderSubtle),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 36,
                    color: NavShieldColors.electricLime,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    allAlerts.isEmpty
                        ? 'No spoofing alerts recorded yet'
                        : 'No alerts match the selected filter',
                    style: NavShieldTypography.display(
                      size: 16,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Switch to Simulator or click Simulate Spoof Attack on the Dashboard to generate live incidents.',
                    textAlign: TextAlign.center,
                    style: NavShieldTypography.body(
                      size: 12,
                      color: NavShieldColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final alert = filtered[index];
                return _AlertLogRow(
                  alert: alert,
                  onTap: () => _openAlertModal(alert),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Opens the modal dialog inspecting Haversine vs. dead-reckoning breakdown.
Future<void> showAlertInspectionDialog(
  BuildContext context,
  SpoofingAlert alert,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => _AlertInspectionDialog(alert: alert),
  );
}

class _SeverityFilterPill extends StatelessWidget {
  const _SeverityFilterPill({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = switch (label) {
      'CRITICAL' => NavShieldColors.neonCrimson,
      'MEDIUM' => NavShieldColors.amberWarning,
      'LOW' => NavShieldColors.cobaltAccent,
      _ => NavShieldColors.electricLime,
    };

    return Material(
      color: isSelected ? NavShieldColors.pureWhite : const Color(0x66090E1A),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected
                  ? NavShieldColors.pureWhite
                  : accent.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            '$label ($count)',
            style: NavShieldTypography.tabular(
              size: 11,
              weight: FontWeight.w700,
              color: isSelected ? NavShieldColors.darkInk : accent,
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertLogRow extends StatelessWidget {
  const _AlertLogRow({
    required this.alert,
    required this.onTap,
  });

  final SpoofingAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (color, bg) = switch (alert.severity.toUpperCase()) {
      'CRITICAL' => (
        NavShieldColors.neonCrimson,
        NavShieldColors.neonCrimsonBg,
      ),
      'MEDIUM' => (
        NavShieldColors.amberWarning,
        NavShieldColors.amberWarning.withValues(alpha: 0.16),
      ),
      _ => (NavShieldColors.cobaltAccent, NavShieldColors.cobaltPillBg),
    };

    final utc = alert.detectedAt.toUtc();
    final timeStr =
        '${utc.hour.toString().padLeft(2, '0')}:'
        '${utc.minute.toString().padLeft(2, '0')}:'
        '${utc.second.toString().padLeft(2, '0')} UTC';

    final driftStr = alert.driftMeters >= 1000
        ? '${(alert.driftMeters / 1000).toStringAsFixed(2)} km'
        : '${alert.driftMeters.toStringAsFixed(1)} m';

    return Material(
      color: const Color(0x4D090E1A),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 20, color: color),
              const SizedBox(width: 14),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.vesselId,
                      style: NavShieldTypography.tabular(
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      alert.reason,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NavShieldTypography.body(
                        size: 12,
                        color: NavShieldColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${alert.calculatedSpeedKnots.toStringAsFixed(1)} kt',
                      style: NavShieldTypography.tabular(
                        size: 13,
                        weight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    Text(
                      'Drift: $driftStr',
                      style: NavShieldTypography.tabular(
                        size: 11,
                        color: NavShieldColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                timeStr,
                style: NavShieldTypography.tabular(
                  size: 12,
                  color: NavShieldColors.textMuted,
                ),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: StatusPillBadge(
                  label: alert.severity.toUpperCase(),
                  backgroundColor: bg,
                  foregroundColor: color,
                  borderColor: color.withValues(alpha: 0.45),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: NavShieldColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertInspectionDialog extends StatelessWidget {
  const _AlertInspectionDialog({required this.alert});

  final SpoofingAlert alert;

  @override
  Widget build(BuildContext context) {
    final speedMps = alert.calculatedSpeedKnots * (1852.0 / 3600.0);
    final isAviation =
        alert.vesselId.toUpperCase().contains('AIR') ||
        alert.vesselId.toUpperCase().contains('FLT');
    final speedLimitKnots = isAviation ? 650.0 : 60.0;
    final driftExcessMeters = (alert.driftMeters - 500.0).clamp(
      0.0,
      double.infinity,
    );

    final sevColor = switch (alert.severity.toUpperCase()) {
      'CRITICAL' => NavShieldColors.neonCrimson,
      'MEDIUM' => NavShieldColors.amberWarning,
      _ => NavShieldColors.cobaltAccent,
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: GlassCard(
          borderRadius: 22,
          padding: const EdgeInsets.all(24),
          backgroundColor: NavShieldColors.cardSurfaceElevated,
          borderColor: sevColor.withValues(alpha: 0.45),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.radar_rounded, color: sevColor, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kinematic Spoof Breakdown • ${alert.vesselId}',
                      style: NavShieldTypography.display(
                        size: 18,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusPillBadge(
                    label: alert.severity.toUpperCase(),
                    backgroundColor: sevColor.withValues(alpha: 0.16),
                    foregroundColor: sevColor,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BreakdownMetricRow(
                label: 'Haversine Implied Speed',
                value:
                    '${alert.calculatedSpeedKnots.toStringAsFixed(1)} kt (${speedMps.toStringAsFixed(1)} m/s)',
                limit:
                    'Physical Limit: ${speedLimitKnots.toStringAsFixed(0)} kt / 500 m/s jump',
                breached:
                    alert.calculatedSpeedKnots > speedLimitKnots ||
                    speedMps > 500.0,
              ),
              const SizedBox(height: 10),
              _BreakdownMetricRow(
                label: 'Dead-Reckoning Drift',
                value: '${alert.driftMeters.toStringAsFixed(1)} m',
                limit:
                    'Threshold: 500.0 m (Excess: +${driftExcessMeters.toStringAsFixed(1)} m)',
                breached: alert.driftMeters > 500.0,
              ),
              const SizedBox(height: 10),
              _BreakdownMetricRow(
                label: 'Reported Fix Coordinates',
                value:
                    '${alert.latitude.toStringAsFixed(5)}°, ${alert.longitude.toStringAsFixed(5)}°',
                limit:
                    'Detected: ${alert.detectedAt.toUtc().toIso8601String()}',
                breached: false,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0x66090E1A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NavShieldColors.cardBorderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DETECTION REASON',
                      style: NavShieldTypography.body(
                        size: 10,
                        weight: FontWeight.w700,
                        color: NavShieldColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alert.reason,
                      style: NavShieldTypography.body(
                        size: 13,
                        color: NavShieldColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: NavShieldPillButton(
                  label: 'Close Inspector',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownMetricRow extends StatelessWidget {
  const _BreakdownMetricRow({
    required this.label,
    required this.value,
    required this.limit,
    required this.breached,
  });

  final String label;
  final String value;
  final String limit;
  final bool breached;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x52090E1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: breached
              ? NavShieldColors.neonCrimson.withValues(alpha: 0.45)
              : NavShieldColors.cardBorderSubtle,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: NavShieldTypography.body(
                    size: 11,
                    color: NavShieldColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  limit,
                  style: NavShieldTypography.tabular(
                    size: 11,
                    color: NavShieldColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: NavShieldTypography.tabular(
              size: 14,
              weight: FontWeight.w700,
              color: breached
                  ? NavShieldColors.neonCrimson
                  : NavShieldColors.electricLime,
            ),
          ),
        ],
      ),
    );
  }
}
