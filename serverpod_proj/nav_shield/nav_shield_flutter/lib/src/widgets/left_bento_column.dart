// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../theme/nav_shield_theme.dart';

/// Left column (~25%) of the NavShield 3-column bento layout wired to live
/// Serverpod telemetry state.
class LeftBentoColumn extends StatelessWidget {
  const LeftBentoColumn({
    super.key,
    required this.vesselId,
    required this.latestPoint,
    required this.isSpoofedActive,
    required this.currentDriftMeters,
    required this.shieldIntegrityPercent,
    required this.isSimulating,
    required this.onSimulateSpoofAttack,
    required this.onResetNominalTrack,
    required this.onViewDiagnostics,
    this.originCode = 'KOL',
    this.destinationCode = 'SIN',
    this.corridorSubtitle = 'Bay of Bengal -> Malacca Strait',
    this.isLiveBalticMode = false,
    this.balticFleet = const [],
    this.onSelectVessel,
  });

  final String vesselId;
  final TelemetryPoint? latestPoint;
  final bool isSpoofedActive;
  final double currentDriftMeters;
  final int shieldIntegrityPercent;
  final bool isSimulating;
  final VoidCallback onSimulateSpoofAttack;
  final VoidCallback onResetNominalTrack;
  final VoidCallback onViewDiagnostics;
  final String originCode;
  final String destinationCode;
  final String corridorSubtitle;
  final bool isLiveBalticMode;
  final List<TelemetryPoint> balticFleet;
  final ValueChanged<String>? onSelectVessel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ActiveVesselCard(
          vesselId: vesselId,
          latestPoint: latestPoint,
          isSpoofedActive: isSpoofedActive,
          isSimulating: isSimulating,
          originCode: originCode,
          destinationCode: destinationCode,
          isLiveBalticMode: isLiveBalticMode,
          balticFleet: balticFleet,
          onSelectVessel: onSelectVessel,
          onSimulateSpoofAttack: onSimulateSpoofAttack,
          onResetNominalTrack: onResetNominalTrack,
        ),
        const SizedBox(height: 16),
        _ActiveCorridorCard(
          latestPoint: latestPoint,
          isSpoofedActive: isSpoofedActive,
          currentDriftMeters: currentDriftMeters,
          corridorSubtitle: corridorSubtitle,
          isLiveBalticMode: isLiveBalticMode,
        ),
        const SizedBox(height: 16),
        _ShieldIntegrityCard(
          latestPoint: latestPoint,
          isSpoofedActive: isSpoofedActive,
          shieldIntegrityPercent: shieldIntegrityPercent,
          onViewDiagnostics: onViewDiagnostics,
        ),
      ],
    );
  }
}

class _ActiveVesselCard extends StatelessWidget {
  const _ActiveVesselCard({
    required this.vesselId,
    required this.latestPoint,
    required this.isSpoofedActive,
    required this.isSimulating,
    required this.originCode,
    required this.destinationCode,
    required this.isLiveBalticMode,
    required this.balticFleet,
    required this.onSelectVessel,
    required this.onSimulateSpoofAttack,
    required this.onResetNominalTrack,
  });

  final String vesselId;
  final TelemetryPoint? latestPoint;
  final bool isSpoofedActive;
  final bool isSimulating;
  final String originCode;
  final String destinationCode;
  final bool isLiveBalticMode;
  final List<TelemetryPoint> balticFleet;
  final ValueChanged<String>? onSelectVessel;
  final VoidCallback onSimulateSpoofAttack;
  final VoidCallback onResetNominalTrack;

  @override
  Widget build(BuildContext context) {
    final point = latestPoint;
    final accent = isSpoofedActive
        ? NavShieldColors.neonCrimson
        : (point != null
              ? NavShieldColors.electricLime
              : NavShieldColors.cobaltAccent);

    final timestampText = point != null
        ? _formatUtcTime(point.timestamp)
        : 'STANDBY';
    final latText = point != null
        ? '${point.latitude.toStringAsFixed(4)}°'
        : '--.----°';
    final lonText = point != null
        ? '${point.longitude.toStringAsFixed(4)}°'
        : '--.----°';

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: StatusPillBadge(
                  label: vesselId,
                  backgroundColor: NavShieldColors.cobaltPillBg,
                  foregroundColor: NavShieldColors.cobaltAccent,
                  borderColor: NavShieldColors.cobaltPillBorder,
                  dotColor: accent,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timestampText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NavShieldTypography.tabular(
                  size: 11,
                  color: NavShieldColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                originCode,
                style: NavShieldTypography.display(
                  size: 26,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1.5,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accent,
                              NavShieldColors.cobaltAccent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: accent,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                destinationCode,
                style: NavShieldTypography.display(
                  size: 26,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0x66090E1A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: NavShieldColors.cardBorderSubtle),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CoordReadout(
                    label: 'LATITUDE',
                    value: latText,
                  ),
                ),
                Container(
                  width: 1,
                  height: 26,
                  color: NavShieldColors.cardBorder,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CoordReadout(
                    label: 'LONGITUDE',
                    value: lonText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (isLiveBalticMode && balticFleet.length > 1) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final ship in balticFleet) ...[
                    Material(
                      color: ship.vesselId == vesselId
                          ? NavShieldColors.electricLime.withValues(alpha: 0.16)
                          : const Color(0x66090E1A),
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: () => onSelectVessel?.call(ship.vesselId),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: ship.vesselId == vesselId
                                  ? NavShieldColors.electricLime
                                  : NavShieldColors.cardBorderSubtle,
                            ),
                          ),
                          child: Text(
                            ship.vesselId.replaceFirst('MMSI-', ''),
                            style: NavShieldTypography.tabular(
                              size: 10,
                              weight: FontWeight.w700,
                              color: ship.vesselId == vesselId
                                  ? NavShieldColors.electricLime
                                  : NavShieldColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          NavShieldPillButton(
            label: isSimulating
                ? 'Simulating Attack...'
                : (isSpoofedActive
                      ? 'Reset Nominal Track'
                      : 'Simulate Spoof Attack'),
            icon: isSpoofedActive
                ? Icons.restart_alt_rounded
                : Icons.bolt_rounded,
            expanded: true,
            backgroundColor: NavShieldColors.pureWhite,
            foregroundColor: NavShieldColors.darkInk,
            onPressed: isSimulating
                ? null
                : (isSpoofedActive
                      ? onResetNominalTrack
                      : onSimulateSpoofAttack),
          ),
        ],
      ),
    );
  }

  String _formatUtcTime(DateTime dt) {
    final utc = dt.toUtc();
    final hh = utc.hour.toString().padLeft(2, '0');
    final mm = utc.minute.toString().padLeft(2, '0');
    final ss = utc.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss UTC';
  }
}

class _CoordReadout extends StatelessWidget {
  const _CoordReadout({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: NavShieldTypography.body(
            size: 10,
            weight: FontWeight.w600,
            color: NavShieldColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NavShieldTypography.tabular(
            size: 14,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ActiveCorridorCard extends StatelessWidget {
  const _ActiveCorridorCard({
    required this.latestPoint,
    required this.isSpoofedActive,
    required this.currentDriftMeters,
    required this.corridorSubtitle,
    required this.isLiveBalticMode,
  });

  final TelemetryPoint? latestPoint;
  final bool isSpoofedActive;
  final double currentDriftMeters;
  final String corridorSubtitle;
  final bool isLiveBalticMode;

  @override
  Widget build(BuildContext context) {
    final point = latestPoint;
    final statusLabel = isSpoofedActive
        ? 'SPOOF ANOMALY'
        : (isLiveBalticMode
              ? 'BALTIC SEA • LIVE AIS'
              : (point != null ? 'DUAL-BAND LOCK' : 'STANDBY'));

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xE6162E66),
          Color(0xCC0F1B3A),
        ],
      ),
      borderColor: const Color(0x3360A5FA),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Active Corridor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NavShieldTypography.display(
                    size: 16,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: StatusPillBadge(
                  label: statusLabel,
                  backgroundColor: isSpoofedActive
                      ? NavShieldColors.neonCrimsonBg
                      : NavShieldColors.cobaltPillBg,
                  foregroundColor: isSpoofedActive
                      ? NavShieldColors.neonCrimson
                      : (point != null
                            ? NavShieldColors.electricLime
                            : NavShieldColors.cobaltAccent),
                  borderColor: isSpoofedActive
                      ? NavShieldColors.neonCrimson.withValues(alpha: 0.5)
                      : NavShieldColors.electricLime.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            corridorSubtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NavShieldTypography.body(
              size: 12,
              color: NavShieldColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CorridorMetricTile(
                  label: 'HEADING',
                  value: point != null
                      ? '${point.headingDegrees.toStringAsFixed(1)}°'
                      : '--.-°',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CorridorMetricTile(
                  label: 'SPEED',
                  value: point != null
                      ? '${point.reportedSpeedKnots.toStringAsFixed(1)} kt'
                      : '--.- kt',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CorridorMetricTile(
                  label: 'DRIFT',
                  value: point == null
                      ? '0 m'
                      : (currentDriftMeters >= 1000
                            ? '${(currentDriftMeters / 1000).toStringAsFixed(1)} km'
                            : '${currentDriftMeters.toStringAsFixed(0)} m'),
                  highlightColor: isSpoofedActive
                      ? NavShieldColors.neonCrimson
                      : (point != null
                            ? NavShieldColors.electricLime
                            : NavShieldColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CorridorMetricTile extends StatelessWidget {
  const _CorridorMetricTile({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x4D090E1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NavShieldColors.cardBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: NavShieldTypography.body(
              size: 10,
              weight: FontWeight.w600,
              color: NavShieldColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NavShieldTypography.tabular(
              size: 15,
              weight: FontWeight.w700,
              color: highlightColor ?? NavShieldColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldIntegrityCard extends StatelessWidget {
  const _ShieldIntegrityCard({
    required this.latestPoint,
    required this.isSpoofedActive,
    required this.shieldIntegrityPercent,
    required this.onViewDiagnostics,
  });

  final TelemetryPoint? latestPoint;
  final bool isSpoofedActive;
  final int shieldIntegrityPercent;
  final VoidCallback onViewDiagnostics;

  @override
  Widget build(BuildContext context) {
    final accent = isSpoofedActive
        ? NavShieldColors.neonCrimson
        : NavShieldColors.electricLime;

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isSpoofedActive
                      ? Icons.gpp_bad_outlined
                      : Icons.verified_user_outlined,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shield Integrity',
                      style: NavShieldTypography.display(
                        size: 15,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      isSpoofedActive
                          ? 'Kinematic mismatch detected'
                          : (latestPoint != null
                                ? 'Dead-reckoning lock verified'
                                : 'Engine ready for telemetry'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NavShieldTypography.body(
                        size: 11,
                        color: NavShieldColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$shieldIntegrityPercent%',
                style: NavShieldTypography.tabular(
                  size: 20,
                  weight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          NavShieldPillButton(
            label: 'View Diagnostics',
            expanded: true,
            verticalPadding: 10,
            onPressed: onViewDiagnostics,
          ),
        ],
      ),
    );
  }
}
