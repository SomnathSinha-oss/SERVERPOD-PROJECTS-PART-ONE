import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';

/// Interactive threshold & live polling configuration panel with PostgreSQL
/// track reset capability.
class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.controller,
    required this.onFeedback,
  });

  final NavShieldController controller;
  final void Function(String message, {bool isAlert}) onFeedback;

  Future<void> _handleResetDb() async {
    final deleted = await controller.resetDatabaseTelemetry();
    onFeedback(
      controller.errorMessage != null
          ? 'Database reset failed: ${controller.errorMessage}'
          : 'Cleared $deleted PostgreSQL records for ${controller.selectedVesselId}.',
      isAlert: controller.errorMessage != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NavShield Detection & Telemetry Settings',
                      style: NavShieldTypography.display(
                        size: 20,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Configure kinematic thresholds, live PostgreSQL ingestion polling, and database cleanup.',
                      style: NavShieldTypography.body(
                        size: 12,
                        color: NavShieldColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              StatusPillBadge(
                label: controller.isLiveMonitoring
                    ? 'AUTO-POLL ACTIVE'
                    : 'PAUSED',
                backgroundColor: controller.isLiveMonitoring
                    ? NavShieldColors.electricLime.withValues(alpha: 0.14)
                    : NavShieldColors.slateChannel.withValues(alpha: 0.35),
                foregroundColor: controller.isLiveMonitoring
                    ? NavShieldColors.electricLime
                    : NavShieldColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 22),
          _ThresholdSliderTile(
            title: 'Dead-Reckoning Drift Breach Threshold',
            valueLabel:
                '${controller.driftThresholdMeters.toStringAsFixed(0)} m',
            value: controller.driftThresholdMeters,
            min: 100.0,
            max: 2000.0,
            divisions: 19,
            onChanged: (v) => controller.updateThresholds(driftMeters: v),
          ),
          const SizedBox(height: 14),
          _ThresholdSliderTile(
            title: 'Max Maritime Physical Speed Limit',
            valueLabel:
                '${controller.maxMaritimeSpeedKnots.toStringAsFixed(0)} kt',
            value: controller.maxMaritimeSpeedKnots,
            min: 20.0,
            max: 120.0,
            divisions: 20,
            onChanged: (v) => controller.updateThresholds(maritimeKnots: v),
          ),
          const SizedBox(height: 14),
          _ThresholdSliderTile(
            title: 'Max Aviation Physical Speed Limit',
            valueLabel:
                '${controller.maxAviationSpeedKnots.toStringAsFixed(0)} kt',
            value: controller.maxAviationSpeedKnots,
            min: 350.0,
            max: 950.0,
            divisions: 24,
            onChanged: (v) => controller.updateThresholds(aviationKnots: v),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0x52090E1A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: NavShieldColors.cardBorderSubtle),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Database Auto-Poll (${controller.pollInterval.inSeconds}s)',
                        style: NavShieldTypography.display(
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Automatically uploads corridor ticks and refreshes PostgreSQL alerts.',
                        style: NavShieldTypography.body(
                          size: 12,
                          color: NavShieldColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: controller.isLiveMonitoring,
                  activeThumbColor: NavShieldColors.electricLime,
                  onChanged: (_) => controller.toggleLiveMonitoring(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              NavShieldPillButton(
                label: 'Reset Database Telemetry',
                icon: Icons.delete_sweep_outlined,
                backgroundColor: NavShieldColors.neonCrimson,
                foregroundColor: NavShieldColors.pureWhite,
                onPressed: controller.isSimulating
                    ? null
                    : () => unawaited(_handleResetDb()),
              ),
              NavShieldPillButton(
                label: 'Restore Default Limits',
                backgroundColor: NavShieldColors.pureWhite,
                foregroundColor: NavShieldColors.darkInk,
                onPressed: () {
                  controller.updateThresholds(
                    driftMeters: 500.0,
                    maritimeKnots: 60.0,
                    aviationKnots: 650.0,
                  );
                  onFeedback('Restored canonical NavShield detection limits.');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThresholdSliderTile extends StatelessWidget {
  const _ThresholdSliderTile({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: const Color(0x52090E1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NavShieldColors.cardBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: NavShieldTypography.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: NavShieldColors.textPrimary,
                  ),
                ),
              ),
              Text(
                valueLabel,
                style: NavShieldTypography.tabular(
                  size: 14,
                  weight: FontWeight.w700,
                  color: NavShieldColors.electricLime,
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            activeColor: NavShieldColors.electricLime,
            inactiveColor: NavShieldColors.slateChannel,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
