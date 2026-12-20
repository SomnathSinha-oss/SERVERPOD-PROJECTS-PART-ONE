import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';
import 'tactical_map_card.dart';

/// Full-width expanded Live Radar tab featuring the interactive dotted-matrix
/// map, clickable waypoint inspector, and a compact side telemetry strip.
class LiveRadarView extends StatefulWidget {
  const LiveRadarView({
    super.key,
    required this.controller,
    required this.onSimulateSpoofAttack,
    required this.onResetNominalTrack,
  });

  final NavShieldController controller;
  final VoidCallback onSimulateSpoofAttack;
  final VoidCallback onResetNominalTrack;

  @override
  State<LiveRadarView> createState() => _LiveRadarViewState();
}

class _LiveRadarViewState extends State<LiveRadarView> {
  TelemetryPoint? _inspectedWaypoint;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final inspected = _inspectedWaypoint ?? controller.latestPoint;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final mapWidget = SizedBox(
          height: wide ? 600 : 420,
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
            onSimulateSpoofAttack: widget.onSimulateSpoofAttack,
            onWaypointSelected: (pt) => setState(() => _inspectedWaypoint = pt),
          ),
        );

        final sideStrip = _RadarTelemetryStrip(
          controller: controller,
          inspectedPoint: inspected,
          onSimulateSpoofAttack: widget.onSimulateSpoofAttack,
          onResetNominalTrack: widget.onResetNominalTrack,
        );

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 72, child: mapWidget),
              const SizedBox(width: 16),
              Expanded(flex: 28, child: sideStrip),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            mapWidget,
            const SizedBox(height: 16),
            sideStrip,
          ],
        );
      },
    );
  }
}

class _RadarTelemetryStrip extends StatelessWidget {
  const _RadarTelemetryStrip({
    required this.controller,
    required this.inspectedPoint,
    required this.onSimulateSpoofAttack,
    required this.onResetNominalTrack,
  });

  final NavShieldController controller;
  final TelemetryPoint? inspectedPoint;
  final VoidCallback onSimulateSpoofAttack;
  final VoidCallback onResetNominalTrack;

  @override
  Widget build(BuildContext context) {
    final pt = inspectedPoint;
    final isSpoofed = pt?.isSpoofed ?? controller.isSpoofedActive;
    final activeDrift = pt != null && inspectedPoint != controller.latestPoint
        ? pt.driftMeters
        : controller.currentDriftMeters;

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Radar Vector Strip',
                  style: NavShieldTypography.display(
                    size: 17,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPillBadge(
                label: controller.isLiveMonitoring ? 'STREAM ON' : 'PAUSED',
                backgroundColor: controller.isLiveMonitoring
                    ? NavShieldColors.electricLime.withValues(alpha: 0.14)
                    : NavShieldColors.slateChannel.withValues(alpha: 0.35),
                foregroundColor: controller.isLiveMonitoring
                    ? NavShieldColors.electricLime
                    : NavShieldColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _StripRow(label: 'TARGET', value: controller.selectedVesselId),
          _StripRow(
            label: 'ROUTE PROGRESS',
            value: '${(controller.routeProgress * 100).round()}%',
          ),
          _StripRow(
            label: 'LATITUDE',
            value: pt != null ? '${pt.latitude.toStringAsFixed(5)}°' : '--',
          ),
          _StripRow(
            label: 'LONGITUDE',
            value: pt != null ? '${pt.longitude.toStringAsFixed(5)}°' : '--',
          ),
          _StripRow(
            label: 'REPORTED SPEED',
            value: pt != null
                ? '${pt.reportedSpeedKnots.toStringAsFixed(1)} kt'
                : '--',
          ),
          _StripRow(
            label: 'DR DRIFT DELTA',
            value: pt != null ? _formatDriftMeters(activeDrift) : '0.0 m',
            highlightColor: isSpoofed
                ? NavShieldColors.neonCrimson
                : NavShieldColors.electricLime,
          ),
          const SizedBox(height: 14),
          Text(
            'VECTOR OVERLAY LEGEND',
            style: NavShieldTypography.body(
              size: 10,
              weight: FontWeight.w700,
              color: NavShieldColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          const _VectorLegendItem(
            color: NavShieldColors.electricLime,
            label: 'Verified Dead-Reckoning Trajectory',
          ),
          const SizedBox(height: 6),
          _VectorLegendItem(
            color: NavShieldColors.cobaltAccent,
            label: 'Planned ${controller.activeCorridorRoute} Corridor Arc',
          ),
          const SizedBox(height: 6),
          const _VectorLegendItem(
            color: NavShieldColors.neonCrimson,
            label: 'Spoofed GPS Divergence Vector',
          ),
          const SizedBox(height: 16),
          NavShieldPillButton(
            label: controller.isLiveMonitoring
                ? 'Pause Live Stream'
                : 'Resume Live Stream',
            backgroundColor: NavShieldColors.cobaltPillBg,
            foregroundColor: NavShieldColors.pureWhite,
            expanded: true,
            onPressed: controller.toggleLiveMonitoring,
          ),
          const SizedBox(height: 10),
          NavShieldPillButton(
            label: isSpoofed ? 'Reset Nominal Track' : 'Simulate Spoof Attack',
            icon: isSpoofed ? Icons.restart_alt_rounded : Icons.bolt_rounded,
            expanded: true,
            onPressed: controller.isSimulating
                ? null
                : (isSpoofed ? onResetNominalTrack : onSimulateSpoofAttack),
          ),
          const SizedBox(height: 8),
          if (!isSpoofed)
            TextButton(
              onPressed: controller.isSimulating
                  ? null
                  : () => unawaited(controller.performLiveTick()),
              child: Text(
                'Step Next Tick Now',
                style: NavShieldTypography.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: NavShieldColors.cobaltAccent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _formatDriftMeters(double meters) {
    final fixed = meters.toStringAsFixed(1);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final revIdx = intPart.length - i;
      if (i > 0 && revIdx % 3 == 0 && intPart[i - 1] != '-') {
        buf.write(',');
      }
      buf.write(intPart[i]);
    }
    return '$buf.${parts[1]} m';
  }
}

class _StripRow extends StatelessWidget {
  const _StripRow({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: NavShieldTypography.body(
              size: 11,
              color: NavShieldColors.textMuted,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: NavShieldTypography.tabular(
              size: 12,
              weight: FontWeight.w700,
              color: highlightColor ?? NavShieldColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorLegendItem extends StatelessWidget {
  const _VectorLegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: NavShieldTypography.body(
              size: 11,
              color: NavShieldColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
