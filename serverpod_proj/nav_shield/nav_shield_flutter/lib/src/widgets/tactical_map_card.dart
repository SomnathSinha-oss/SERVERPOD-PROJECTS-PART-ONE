import 'dart:math' as math;
import 'dart:ui' show PathMetric;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../theme/nav_shield_theme.dart';

/// Custom-painted dotted-matrix tactical map showing live `KOL -> SIN` corridor
/// progress, clickable waypoints, hover coordinate inspector, continuous
/// pulsing position halo, and animated crimson divergence vector when spoofed.
class TacticalMapCard extends StatefulWidget {
  const TacticalMapCard({
    super.key,
    required this.vesselId,
    required this.telemetryHistory,
    required this.isSpoofedActive,
    required this.currentDriftMeters,
    required this.routeProgress,
    required this.driftThresholdMeters,
    required this.isLoading,
    required this.isSimulating,
    required this.onSimulateSpoofAttack,
    this.originCode = 'KOL',
    this.destinationCode = 'SIN',
    this.corridorBadgeLabel,
    this.enableInteractiveInspector = true,
    this.onWaypointSelected,
  });

  final String vesselId;
  final List<TelemetryPoint> telemetryHistory;
  final bool isSpoofedActive;
  final double currentDriftMeters;
  final double routeProgress;
  final double driftThresholdMeters;
  final bool isLoading;
  final bool isSimulating;
  final VoidCallback onSimulateSpoofAttack;
  final String originCode;
  final String destinationCode;
  final String? corridorBadgeLabel;
  final bool enableInteractiveInspector;
  final ValueChanged<TelemetryPoint>? onWaypointSelected;

  @override
  State<TacticalMapCard> createState() => _TacticalMapCardState();
}

class _TacticalMapCardState extends State<TacticalMapCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Offset? _hoverOffset;
  TelemetryPoint? _selectedWaypoint;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap(TapDownDetails details, Size mapSize) {
    if (!widget.enableInteractiveInspector || widget.telemetryHistory.isEmpty) {
      return;
    }
    final chronological = widget.telemetryHistory.reversed.toList();
    final projected = _MapProjection.projectPoints(
      chronological,
      mapSize,
      widget.routeProgress,
    );

    TelemetryPoint? nearest;
    var bestDistance = 24.0;
    for (var i = 0; i < projected.length; i++) {
      final dist = (projected[i] - details.localPosition).distance;
      if (dist < bestDistance) {
        bestDistance = dist;
        nearest = chronological[i];
      }
    }

    if (nearest != null) {
      setState(() => _selectedWaypoint = nearest);
      widget.onWaypointSelected?.call(nearest);
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.telemetryHistory;
    final latest = points.isNotEmpty ? points.first : null;
    final inspected = _selectedWaypoint ?? latest;
    final isSpoofed = widget.isSpoofedActive;

    final statusLabel = isSpoofed
        ? 'SPOOF DETECTED'
        : (latest != null ? 'GPS LOCKED' : 'AWAITING TELEMETRY');

    final posValue = inspected != null
        ? '${inspected.latitude.toStringAsFixed(4)}°, ${inspected.longitude.toStringAsFixed(4)}°'
        : '--.----°, --.----°';

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: StatusPillBadge(
                  label: statusLabel,
                  backgroundColor: isSpoofed
                      ? NavShieldColors.neonCrimsonBg
                      : NavShieldColors.cobaltPillBg,
                  foregroundColor: isSpoofed
                      ? NavShieldColors.neonCrimson
                      : (latest != null
                            ? NavShieldColors.electricLime
                            : NavShieldColors.textPrimary),
                  borderColor: isSpoofed
                      ? NavShieldColors.neonCrimson
                      : NavShieldColors.cobaltPillBorder,
                  dotColor: isSpoofed
                      ? NavShieldColors.neonCrimson
                      : (latest != null
                            ? NavShieldColors.electricLime
                            : NavShieldColors.cobaltAccent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${widget.vesselId} • ${points.length} PTS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NavShieldTypography.tabular(
                    size: 12,
                    color: NavShieldColors.textSecondary,
                  ),
                ),
              ),
              Text(
                widget.corridorBadgeLabel ??
                    '${widget.originCode} → ${widget.destinationCode}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NavShieldTypography.tabular(
                  size: 11,
                  weight: FontWeight.w700,
                  color: NavShieldColors.cobaltAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1122),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: NavShieldColors.cardBorderSubtle),
                ),
                child: LayoutBuilder(
                  builder: (context, mapConstraints) {
                    final mapSize = Size(
                      mapConstraints.maxWidth,
                      mapConstraints.maxHeight,
                    );

                    return MouseRegion(
                      onHover: widget.enableInteractiveInspector
                          ? (event) => setState(
                              () => _hoverOffset = event.localPosition,
                            )
                          : null,
                      onExit: widget.enableInteractiveInspector
                          ? (_) => setState(() => _hoverOffset = null)
                          : null,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _handleTap(d, mapSize),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: _DottedMatrixMapPainter(
                                    chronologicalPoints: points.reversed
                                        .toList(),
                                    pulseValue: _pulseController.value,
                                    isSpoofed:
                                        isSpoofed ||
                                        widget.currentDriftMeters >
                                            widget.driftThresholdMeters,
                                    currentDriftMeters:
                                        widget.currentDriftMeters,
                                    routeProgress: widget.routeProgress,
                                    originCode: widget.originCode,
                                    destinationCode: widget.destinationCode,
                                    selectedWaypoint: _selectedWaypoint,
                                  ),
                                );
                              },
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: _FloatingTooltipChip(
                                label: _selectedWaypoint != null
                                    ? 'WAYPOINT'
                                    : 'POS',
                                value: posValue,
                                accentColor: isSpoofed
                                    ? NavShieldColors.neonCrimson
                                    : NavShieldColors.electricLime,
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: _FloatingTooltipChip(
                                label: 'DRIFT',
                                value: _formatDrift(widget.currentDriftMeters),
                                accentColor: isSpoofed
                                    ? NavShieldColors.neonCrimson
                                    : NavShieldColors.cobaltAccent,
                              ),
                            ),
                            if (_hoverOffset != null && points.isNotEmpty)
                              Positioned(
                                bottom: 12,
                                left: 12,
                                child: _HoverInspectorChip(
                                  hoverOffset: _hoverOffset!,
                                  mapSize: mapSize,
                                  chronologicalPoints: points.reversed.toList(),
                                  routeProgress: widget.routeProgress,
                                ),
                              ),
                            if (points.isEmpty)
                              Center(
                                child: _EmptyMapOverlay(
                                  vesselId: widget.vesselId,
                                  isLoading: widget.isLoading,
                                  isSimulating: widget.isSimulating,
                                  onSimulateSpoofAttack:
                                      widget.onSimulateSpoofAttack,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _LiveProgressAndDriftBar(
            routeProgress: widget.routeProgress,
            driftMeters: widget.currentDriftMeters,
            driftThresholdMeters: widget.driftThresholdMeters,
            isSpoofed: isSpoofed,
            hasData: latest != null,
          ),
        ],
      ),
    );
  }

  String _formatDrift(double meters) {
    if (meters >= 1000.0) {
      return '${(meters / 1000.0).toStringAsFixed(2)} km';
    }
    return '${meters.toStringAsFixed(1)} m';
  }
}

class _HoverInspectorChip extends StatelessWidget {
  const _HoverInspectorChip({
    required this.hoverOffset,
    required this.mapSize,
    required this.chronologicalPoints,
    required this.routeProgress,
  });

  final Offset hoverOffset;
  final Size mapSize;
  final List<TelemetryPoint> chronologicalPoints;
  final double routeProgress;

  @override
  Widget build(BuildContext context) {
    final coords = _MapProjection.unproject(
      hoverOffset,
      mapSize,
      chronologicalPoints,
      routeProgress,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xD90E162B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: NavShieldColors.cardBorder),
      ),
      child: Text(
        'CURSOR ${coords.latitude.toStringAsFixed(4)}°, ${coords.longitude.toStringAsFixed(4)}°',
        style: NavShieldTypography.tabular(
          size: 10,
          color: NavShieldColors.textSecondary,
        ),
      ),
    );
  }
}

class _EmptyMapOverlay extends StatelessWidget {
  const _EmptyMapOverlay({
    required this.vesselId,
    required this.isLoading,
    required this.isSimulating,
    required this.onSimulateSpoofAttack,
  });

  final String vesselId;
  final bool isLoading;
  final bool isSimulating;
  final VoidCallback onSimulateSpoofAttack;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xE60E162B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NavShieldColors.cardBorder),
      ),
      child: isLoading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: NavShieldColors.electricLime,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Loading live telemetry for $vesselId...',
                    style: NavShieldTypography.body(
                      size: 13,
                      color: NavShieldColors.textPrimary,
                    ),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'No telemetry points for $vesselId yet',
                    textAlign: TextAlign.center,
                    style: NavShieldTypography.display(
                      size: 14,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Live stream auto-ticks every 2s or click Simulate Spoof Attack to inject a 7-point GPS attack.',
                    textAlign: TextAlign.center,
                    style: NavShieldTypography.body(
                      size: 11,
                      color: NavShieldColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  NavShieldPillButton(
                    label: isSimulating
                        ? 'Simulating Attack...'
                        : 'Simulate Spoof Attack',
                    icon: Icons.bolt_rounded,
                    verticalPadding: 8,
                    onPressed: isSimulating ? null : onSimulateSpoofAttack,
                  ),
                ],
              ),
            ),
    );
  }
}

class _FloatingTooltipChip extends StatelessWidget {
  const _FloatingTooltipChip({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xD90E162B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$label ',
            style: NavShieldTypography.tabular(
              size: 10,
              weight: FontWeight.w700,
              color: NavShieldColors.textMuted,
            ),
          ),
          Text(
            value,
            style: NavShieldTypography.tabular(
              size: 11,
              weight: FontWeight.w700,
              color: NavShieldColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveProgressAndDriftBar extends StatelessWidget {
  const _LiveProgressAndDriftBar({
    required this.routeProgress,
    required this.driftMeters,
    required this.driftThresholdMeters,
    required this.isSpoofed,
    required this.hasData,
  });

  final double routeProgress;
  final double driftMeters;
  final double driftThresholdMeters;
  final bool isSpoofed;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final barColor = isSpoofed
        ? NavShieldColors.neonCrimson
        : NavShieldColors.electricLime;
    final pct = (routeProgress * 100).round().clamp(0, 100);
    final fillRatio = !hasData ? 0.04 : routeProgress.clamp(0.06, 1.0);

    final driftLabel = !hasData
        ? 'DRIFT: 0.0 m / ${driftThresholdMeters.toStringAsFixed(0)} m MAX'
        : isSpoofed
        ? 'DRIFT BREACH: ${driftMeters >= 1000 ? '${(driftMeters / 1000).toStringAsFixed(2)} km' : '${driftMeters.toStringAsFixed(1)} m'}'
        : 'DRIFT: ${driftMeters.toStringAsFixed(1)} m / ${driftThresholdMeters.toStringAsFixed(0)} m';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Trajectory Progress ($pct%)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 11,
                color: NavShieldColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                driftLabel,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NavShieldTypography.tabular(
                  size: 11,
                  weight: FontWeight.w700,
                  color: hasData ? barColor : NavShieldColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 6,
            color: const Color(0x1FFFFFFF),
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.04, end: fillRatio),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: isSpoofed
                            ? [
                                NavShieldColors.amberWarning,
                                NavShieldColors.neonCrimson,
                              ]
                            : [
                                NavShieldColors.cobaltAccent,
                                NavShieldColors.electricLime,
                              ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

abstract final class _MapProjection {
  static ({double minLat, double maxLat, double minLon, double maxLon}) bounds(
    List<TelemetryPoint> points,
  ) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLon = points.first.longitude;
    var maxLon = points.first.longitude;

    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLon) minLon = p.longitude;
      if (p.longitude > maxLon) maxLon = p.longitude;
    }

    final latSpan = math.max(maxLat - minLat, 0.02);
    final lonSpan = math.max(maxLon - minLon, 0.02);
    final latPad = latSpan * 0.25;
    final lonPad = lonSpan * 0.25;

    final centerLat = (minLat + maxLat) / 2.0;
    final centerLon = (minLon + maxLon) / 2.0;

    return (
      minLat: centerLat - (latSpan / 2.0) - latPad,
      maxLat: centerLat + (latSpan / 2.0) + latPad,
      minLon: centerLon - (lonSpan / 2.0) - lonPad,
      maxLon: centerLon + (lonSpan / 2.0) + lonPad,
    );
  }

  static List<Offset> projectPoints(
    List<TelemetryPoint> points,
    Size size,
    double routeProgress,
  ) {
    if (points.isEmpty) return const [];
    final b = bounds(points);
    const padX = 36.0;
    const padTop = 48.0;
    const padBottom = 30.0;
    final drawW = math.max(1.0, size.width - padX * 2);
    final drawH = math.max(1.0, size.height - padTop - padBottom);

    return [
      for (final p in points)
        Offset(
          padX + ((p.longitude - b.minLon) / (b.maxLon - b.minLon)) * drawW,
          padTop +
              (1.0 - ((p.latitude - b.minLat) / (b.maxLat - b.minLat))) * drawH,
        ),
    ];
  }

  static ({double latitude, double longitude}) unproject(
    Offset local,
    Size size,
    List<TelemetryPoint> points,
    double routeProgress,
  ) {
    if (points.isEmpty) return (latitude: 11.4000, longitude: 92.7000);
    final b = bounds(points);
    const padX = 36.0;
    const padTop = 48.0;
    const padBottom = 30.0;
    final drawW = math.max(1.0, size.width - padX * 2);
    final drawH = math.max(1.0, size.height - padTop - padBottom);

    final nx = ((local.dx - padX) / drawW).clamp(0.0, 1.0);
    final ny = (1.0 - ((local.dy - padTop) / drawH)).clamp(0.0, 1.0);
    return (
      latitude: b.minLat + ny * (b.maxLat - b.minLat),
      longitude: b.minLon + nx * (b.maxLon - b.minLon),
    );
  }
}

class _DottedMatrixMapPainter extends CustomPainter {
  const _DottedMatrixMapPainter({
    required this.chronologicalPoints,
    required this.pulseValue,
    required this.isSpoofed,
    required this.currentDriftMeters,
    required this.routeProgress,
    required this.originCode,
    required this.destinationCode,
    required this.selectedWaypoint,
  });

  final List<TelemetryPoint> chronologicalPoints;
  final double pulseValue;
  final bool isSpoofed;
  final double currentDriftMeters;
  final double routeProgress;
  final String originCode;
  final String destinationCode;
  final TelemetryPoint? selectedWaypoint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // 1. Ambient radar glow behind sector.
    final glowCenter = Offset(size.width * 0.52, size.height * 0.52);
    final ambientGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              (isSpoofed
                      ? NavShieldColors.neonCrimson
                      : NavShieldColors.ambientCobalt)
                  .withValues(alpha: 0.16),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: glowCenter, radius: size.width * 0.55),
          );
    canvas.drawRect(Offset.zero & size, ambientGlow);

    // 2. Dotted-matrix geographic background grid.
    const spacing = 14.0;
    final seaDotPaint = Paint()..color = const Color(0x2464748B);
    final landDotPaint = Paint()..color = const Color(0x5260A5FA);

    final cols = (size.width / spacing).floor();
    final rows = (size.height / spacing).floor();
    for (var r = 1; r < rows; r++) {
      for (var c = 1; c < cols; c++) {
        final nx = c / cols;
        final ny = r / rows;
        final isLandmass = _isStylizedLandmass(nx, ny);
        canvas.drawCircle(
          Offset(c * spacing, r * spacing),
          isLandmass ? 1.8 : 1.1,
          isLandmass ? landDotPaint : seaDotPaint,
        );
      }
    }

    // 3. Always draw the full Planned KOL -> SIN Corridor Arc (#3B82F6 @ 75%, 2.0px).
    final arcOrigin = Offset(size.width * 0.14, size.height * 0.30);
    final arcDest = Offset(size.width * 0.86, size.height * 0.74);
    final arcCtrl = Offset(size.width * 0.54, size.height * 0.22);
    final guideArc = Path()
      ..moveTo(arcOrigin.dx, arcOrigin.dy)
      ..quadraticBezierTo(arcCtrl.dx, arcCtrl.dy, arcDest.dx, arcDest.dy);
    final guideMetric = guideArc.computeMetrics().first;
    _drawDashedPath(
      canvas,
      guideMetric,
      0,
      guideMetric.length,
      Paint()
        ..color = const Color(0xBF3B82F6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
      phaseOffset: 0.0,
    );

    _drawEndpointNode(canvas, arcOrigin, originCode, const Color(0xFF3B82F6));
    _drawEndpointNode(
      canvas,
      arcDest,
      destinationCode,
      NavShieldColors.pureWhite,
    );

    final hasTelemetry = chronologicalPoints.isNotEmpty;
    final effectiveProgress = hasTelemetry
        ? routeProgress.clamp(0.06, 0.96)
        : 0.04;
    final drLength = guideMetric.length * effectiveProgress;
    final drPos =
        guideMetric.getTangentForOffset(drLength)?.position ?? arcOrigin;

    // 4. Draw Verified Dead-Reckoning Trajectory in electric lime (#D4FF00, 2.5px).
    if (hasTelemetry) {
      final drPath = guideMetric.extractPath(0, drLength);
      canvas.drawPath(
        drPath,
        Paint()
          ..color = NavShieldColors.electricLime.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.0
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        drPath,
        Paint()
          ..color = NavShieldColors.electricLime
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );

      final nominalCount = chronologicalPoints
          .where((p) => !p.isSpoofed)
          .length
          .clamp(1, 8);
      for (var i = 1; i < nominalCount; i++) {
        final t = (i / nominalCount) * drLength;
        final crumb = guideMetric.getTangentForOffset(t)?.position;
        if (crumb != null) {
          canvas.drawCircle(
            crumb,
            2.6,
            Paint()
              ..color = NavShieldColors.electricLime.withValues(alpha: 0.78),
          );
        }
      }
    }

    // 5. Active position node & Spoofed GPS Divergence Vector.
    final spoofActive = isSpoofed || currentDriftMeters > 500.0;
    if (spoofActive && hasTelemetry) {
      // Verified DR anchor point on the corridor arc.
      canvas.drawCircle(
        drPos,
        5.5,
        Paint()..color = NavShieldColors.electricLime.withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        drPos,
        3.6,
        Paint()..color = NavShieldColors.electricLime,
      );

      final spoofPos = _computeSpoofOffsetPosition(drPos, size);
      final divPath = Path()
        ..moveTo(drPos.dx, drPos.dy)
        ..lineTo(spoofPos.dx, spoofPos.dy);

      // Glowing neon-crimson (#FF3B5C, 2.5px) divergence vector.
      canvas.drawPath(
        divPath,
        Paint()
          ..color = NavShieldColors.neonCrimson.withValues(alpha: 0.36)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.5
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawPath(
        divPath,
        Paint()
          ..color = NavShieldColors.neonCrimson
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );

      _drawPulsingNode(canvas, spoofPos, NavShieldColors.neonCrimson);
      _drawDriftBadge(canvas, drPos, spoofPos, size);
    } else if (hasTelemetry) {
      _drawPulsingNode(canvas, drPos, NavShieldColors.electricLime);
    } else {
      canvas.drawCircle(
        drPos,
        4.5,
        Paint()..color = const Color(0xBF3B82F6),
      );
    }

    if (selectedWaypoint != null && hasTelemetry) {
      final projected = _MapProjection.projectPoints(
        chronologicalPoints,
        size,
        routeProgress,
      );
      final idx = chronologicalPoints.indexOf(selectedWaypoint!);
      if (idx >= 0 && idx < projected.length) {
        canvas.drawCircle(
          projected[idx],
          8.0,
          Paint()
            ..color = NavShieldColors.pureWhite.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
  }

  Offset _computeSpoofOffsetPosition(Offset drPos, Size size) {
    TelemetryPoint? lastTrusted;
    TelemetryPoint? lastSpoofed;
    for (final pt in chronologicalPoints) {
      if (!pt.isSpoofed) {
        lastTrusted = pt;
      } else {
        lastSpoofed = pt;
      }
    }

    var dx = 64.0;
    var dy = -54.0;
    if (lastTrusted != null && lastSpoofed != null) {
      final dLon = lastSpoofed.longitude - lastTrusted.longitude;
      final dLat = lastSpoofed.latitude - lastTrusted.latitude;
      final norm = math.sqrt(dLon * dLon + dLat * dLat);
      if (norm > 1e-6) {
        final mag = (46.0 + (currentDriftMeters / 400.0)).clamp(46.0, 92.0);
        dx = (dLon / norm) * mag;
        dy = -(dLat / norm) * mag;
      }
    }

    return Offset(
      (drPos.dx + dx).clamp(28.0, size.width - 28.0),
      (drPos.dy + dy).clamp(38.0, size.height - 28.0),
    );
  }

  void _drawPulsingNode(Canvas canvas, Offset pos, Color color) {
    final pulseRadius = 10.0 + (pulseValue * 20.0);
    final pulseAlpha = (1.0 - pulseValue).clamp(0.0, 1.0) * 0.58;

    canvas.drawCircle(
      pos,
      pulseRadius,
      Paint()
        ..color = color.withValues(alpha: pulseAlpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      pos,
      8.5,
      Paint()..color = color.withValues(alpha: 0.28),
    );
    canvas.drawCircle(pos, 5.2, Paint()..color = color);
    canvas.drawCircle(pos, 2.2, Paint()..color = NavShieldColors.darkInk);
  }

  void _drawDriftBadge(
    Canvas canvas,
    Offset drPos,
    Offset spoofPos,
    Size size,
  ) {
    final label = currentDriftMeters >= 1000.0
        ? 'DRIFT +${(currentDriftMeters / 1000.0).toStringAsFixed(2)} km'
        : 'DRIFT +${currentDriftMeters.toStringAsFixed(0)} m';

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: NavShieldTypography.tabular(
          size: 10,
          weight: FontWeight.w700,
          color: NavShieldColors.pureWhite,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final mid = Offset(
      (drPos.dx + spoofPos.dx) / 2.0,
      (drPos.dy + spoofPos.dy) / 2.0,
    );
    final boxW = tp.width + 14.0;
    final boxH = tp.height + 8.0;
    final left = (mid.dx - boxW / 2.0).clamp(8.0, size.width - boxW - 8.0);
    final top = (spoofPos.dy - boxH - 12.0).clamp(
      36.0,
      size.height - boxH - 8.0,
    );
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, boxW, boxH),
      const Radius.circular(8),
    );

    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xE6220B14),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = NavShieldColors.neonCrimson.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    tp.paint(canvas, Offset(left + 7.0, top + 4.0));
  }

  void _drawEndpointNode(
    Canvas canvas,
    Offset pos,
    String code,
    Color color,
  ) {
    canvas.drawCircle(
      pos,
      6.0,
      Paint()..color = color.withValues(alpha: 0.25),
    );
    canvas.drawCircle(pos, 3.6, Paint()..color = color);

    final tp = TextPainter(
      text: TextSpan(
        text: code,
        style: NavShieldTypography.tabular(
          size: 10,
          weight: FontWeight.w700,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2.0, pos.dy + 8.0));
  }

  bool _isStylizedLandmass(double nx, double ny) {
    final indiaCoast = nx < 0.28 && ny < 0.62 && (nx * 1.1 + ny * 0.4) < 0.45;
    final myanmarCoast =
        nx > 0.44 &&
        nx < 0.72 &&
        ny < 0.48 &&
        (nx - 0.55).abs() + ny * 0.6 < 0.40;
    final malayPeninsula =
        nx > 0.68 &&
        nx < 0.88 &&
        ny > 0.45 &&
        ny < 0.86 &&
        (nx - 0.78).abs() < 0.08;
    final sumatraArc =
        nx > 0.48 &&
        nx < 0.74 &&
        ny > 0.68 &&
        (ny - (0.64 + (nx - 0.48) * 0.9)).abs() < 0.08;
    return indiaCoast || myanmarCoast || malayPeninsula || sumatraArc;
  }

  void _drawDashedPath(
    Canvas canvas,
    PathMetric metric,
    double start,
    double end,
    Paint paint, {
    required double phaseOffset,
  }) {
    const dashLength = 6.0;
    const gapLength = 5.0;
    const cycle = dashLength + gapLength;
    var distance = start + (phaseOffset % cycle);
    while (distance < end) {
      final next = math.min(distance + dashLength, end);
      canvas.drawPath(metric.extractPath(distance, next), paint);
      distance += cycle;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedMatrixMapPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.isSpoofed != isSpoofed ||
        oldDelegate.currentDriftMeters != currentDriftMeters ||
        oldDelegate.routeProgress != routeProgress ||
        oldDelegate.originCode != originCode ||
        oldDelegate.destinationCode != destinationCode ||
        oldDelegate.selectedWaypoint != selectedWaypoint ||
        oldDelegate.chronologicalPoints != chronologicalPoints;
  }
}
