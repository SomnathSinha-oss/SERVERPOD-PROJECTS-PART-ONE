import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dashboard_mock_data.dart';
import '../theme/nav_shield_theme.dart';

/// Right column (~30%) tall glassmorphic GNSS & Sensor Integrity Panel featuring
/// a continuous 360° rotating radar sweep, breathing hull glow, and interactive
/// live Satellite & IMU lock matrix.
class GnssIntegrityPanel extends StatefulWidget {
  const GnssIntegrityPanel({
    super.key,
    required this.isSpoofedActive,
    required this.currentDriftMeters,
    required this.activeAlertCount,
    required this.channels,
    required this.onExportReport,
    required this.onVerifyLock,
  });

  final bool isSpoofedActive;
  final double currentDriftMeters;
  final int activeAlertCount;
  final List<GnssSensorChannel> channels;
  final VoidCallback onExportReport;
  final VoidCallback onVerifyLock;

  @override
  State<GnssIntegrityPanel> createState() => _GnssIntegrityPanelState();
}

class _GnssIntegrityPanelState extends State<GnssIntegrityPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarController;
  String? _selectedChannelId;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  GnssSensorChannel? get _selectedChannel {
    if (_selectedChannelId == null) return null;
    for (final c in widget.channels) {
      if (c.id == _selectedChannelId) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final channels = widget.channels;
    final lockedCount = channels
        .where((c) => c.status == GnssChannelStatus.locked)
        .length;
    final spoofedCount = channels
        .where((c) => c.status == GnssChannelStatus.spoofed)
        .length;

    final driftText = widget.currentDriftMeters >= 1000
        ? '+${(widget.currentDriftMeters / 1000).toStringAsFixed(2)} km'
        : '${widget.currentDriftMeters.toStringAsFixed(1)} m';

    final selected = _selectedChannel;

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with full non-truncated title and compact status pill.
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GNSS & Sensor Integrity',
                    style: NavShieldTypography.display(
                      size: 16,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'DR Drift Delta: $driftText • ${widget.activeAlertCount} alerts',
                    style: NavShieldTypography.tabular(
                      size: 11,
                      color: widget.isSpoofedActive
                          ? NavShieldColors.neonCrimson
                          : NavShieldColors.textSecondary,
                    ),
                  ),
                ],
              ),
              StatusPillBadge(
                label: spoofedCount > 0
                    ? '$spoofedCount JAMMED'
                    : '$lockedCount/${channels.length} LOCKED',
                backgroundColor: spoofedCount > 0
                    ? NavShieldColors.neonCrimsonBg
                    : NavShieldColors.cobaltPillBg,
                foregroundColor: spoofedCount > 0
                    ? NavShieldColors.neonCrimson
                    : NavShieldColors.electricLime,
                borderColor: spoofedCount > 0
                    ? NavShieldColors.neonCrimson.withValues(alpha: 0.45)
                    : NavShieldColors.electricLime.withValues(alpha: 0.35),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x66090E1A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: NavShieldColors.cardBorderSubtle),
              ),
              child: AnimatedBuilder(
                animation: _radarController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _CraftSilhouetteRadarPainter(
                      isSpoofed: widget.isSpoofedActive,
                      sweepPhase: _radarController.value,
                    ),
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'SATELLITE & IMU MATRIX',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NavShieldTypography.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: NavShieldColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const _ChannelLegend(),
            ],
          ),
          const SizedBox(height: 8),
          _SensorLockGrid(
            channels: channels,
            selectedChannelId: _selectedChannelId,
            onChannelTapped: (c) {
              setState(() {
                _selectedChannelId = _selectedChannelId == c.id ? null : c.id;
              });
            },
          ),
          if (selected != null) ...[
            const SizedBox(height: 8),
            _ChannelDetailBanner(channel: selected),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: NavShieldPillButton(
                  label: 'Export Report',
                  backgroundColor: NavShieldColors.pureWhite,
                  foregroundColor: NavShieldColors.darkInk,
                  onPressed: widget.onExportReport,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NavShieldPillButton(
                  label: 'Verify Lock',
                  backgroundColor: NavShieldColors.electricLime,
                  foregroundColor: NavShieldColors.darkInk,
                  onPressed: widget.onVerifyLock,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChannelDetailBanner extends StatelessWidget {
  const _ChannelDetailBanner({required this.channel});

  final GnssSensorChannel channel;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (channel.status) {
      GnssChannelStatus.locked => ('LOCKED', NavShieldColors.electricLime),
      GnssChannelStatus.nominal => ('NOMINAL', NavShieldColors.cobaltAccent),
      GnssChannelStatus.spoofed => ('SPOOFED', NavShieldColors.neonCrimson),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x80090E1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Text(
            '${channel.constellation} ${channel.id}',
            style: NavShieldTypography.tabular(
              size: 12,
              weight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'SNR ${channel.snrDb.toStringAsFixed(1)} dB-Hz • $label',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 11,
                color: NavShieldColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChannelLegend extends StatelessWidget {
  const _ChannelLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendDot(color: NavShieldColors.electricLime, label: 'Lock'),
        const SizedBox(width: 8),
        _LegendDot(color: NavShieldColors.slateChannel, label: 'Nom'),
        const SizedBox(width: 8),
        _LegendDot(color: NavShieldColors.neonCrimson, label: 'Spoof'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: NavShieldTypography.body(
            size: 10,
            color: NavShieldColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SensorLockGrid extends StatelessWidget {
  const _SensorLockGrid({
    required this.channels,
    required this.selectedChannelId,
    required this.onChannelTapped,
  });

  final List<GnssSensorChannel> channels;
  final String? selectedChannelId;
  final ValueChanged<GnssSensorChannel> onChannelTapped;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: channels.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.12,
      ),
      itemBuilder: (context, index) {
        final channel = channels[index];
        final isSelected = channel.id == selectedChannelId;
        final (bgColor, borderColor, textColor) = switch (channel.status) {
          GnssChannelStatus.locked => (
            NavShieldColors.electricLime.withValues(alpha: 0.14),
            NavShieldColors.electricLime.withValues(alpha: 0.55),
            NavShieldColors.electricLime,
          ),
          GnssChannelStatus.nominal => (
            NavShieldColors.slateChannel.withValues(alpha: 0.35),
            NavShieldColors.cardBorder,
            NavShieldColors.textSecondary,
          ),
          GnssChannelStatus.spoofed => (
            NavShieldColors.neonCrimsonBg,
            NavShieldColors.neonCrimson.withValues(alpha: 0.65),
            NavShieldColors.neonCrimson,
          ),
        };

        return Tooltip(
          message:
              '${channel.constellation} ${channel.id}: ${channel.snrDb.toStringAsFixed(1)} dB-Hz',
          child: Material(
            color: bgColor,
            borderRadius: BorderRadius.circular(11),
            child: InkWell(
              onTap: () => onChannelTapped(channel),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: isSelected ? NavShieldColors.pureWhite : borderColor,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      channel.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NavShieldTypography.tabular(
                        size: 11,
                        weight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${channel.snrDb.toStringAsFixed(0)}dB',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NavShieldTypography.tabular(
                        size: 9,
                        weight: FontWeight.w600,
                        color: textColor.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CraftSilhouetteRadarPainter extends CustomPainter {
  const _CraftSilhouetteRadarPainter({
    required this.isSpoofed,
    required this.sweepPhase,
  });

  final bool isSpoofed;
  final double sweepPhase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final accent = isSpoofed
        ? NavShieldColors.neonCrimson
        : NavShieldColors.electricLime;
    final breathing = 0.5 + 0.5 * math.sin(sweepPhase * 2 * math.pi);
    final maxRadius = size.shortestSide * 0.46;

    // Breathing radial ambient glow behind craft silhouette.
    final glowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              accent.withValues(alpha: 0.14 + (breathing * 0.14)),
              NavShieldColors.ambientCobalt.withValues(alpha: 0.10),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: size.shortestSide * 0.54),
          );
    canvas.drawRect(Offset.zero & size, glowPaint);

    // Concentric radar / sonar rings.
    final ringPaint = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final factor in [0.24, 0.36, 0.46]) {
      canvas.drawCircle(center, size.shortestSide * factor, ringPaint);
    }

    // 360-degree rotating radar sweep wedge & leading beam.
    final angle = sweepPhase * 2.0 * math.pi;
    final sweepRect = Rect.fromCircle(center: center, radius: maxRadius);
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: math.pi / 2.2,
        colors: [
          Colors.transparent,
          accent.withValues(alpha: 0.22),
        ],
        transform: GradientRotation(angle - (math.pi / 2.2)),
      ).createShader(sweepRect);
    canvas.drawCircle(center, maxRadius, sweepPaint);

    final beamEnd = Offset(
      center.dx + math.cos(angle) * maxRadius,
      center.dy + math.sin(angle) * maxRadius,
    );
    canvas.drawLine(
      center,
      beamEnd,
      Paint()
        ..color = accent.withValues(alpha: 0.72)
        ..strokeWidth = 1.6,
    );

    // Crosshair axes.
    final axisPaint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(center.dx, size.height * 0.10),
      Offset(center.dx, size.height * 0.90),
      axisPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.16, center.dy),
      Offset(size.width * 0.84, center.dy),
      axisPaint,
    );

    // Top-down maritime vessel / stealth hull silhouette.
    final h = size.height * 0.34;
    final w = size.width * 0.12;
    final hullPath = Path()
      ..moveTo(center.dx, center.dy - h)
      ..quadraticBezierTo(
        center.dx + w * 0.95,
        center.dy - h * 0.35,
        center.dx + w,
        center.dy + h * 0.42,
      )
      ..lineTo(center.dx + w * 0.72, center.dy + h * 0.88)
      ..lineTo(center.dx - w * 0.72, center.dy + h * 0.88)
      ..lineTo(center.dx - w, center.dy + h * 0.42)
      ..quadraticBezierTo(
        center.dx - w * 0.95,
        center.dy - h * 0.35,
        center.dx,
        center.dy - h,
      )
      ..close();

    canvas.drawPath(
      hullPath,
      Paint()
        ..color = accent.withValues(alpha: 0.28 + breathing * 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    canvas.drawPath(
      hullPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1F335E),
            Color(0xFF0E172E),
          ],
        ).createShader(hullPath.getBounds()),
    );

    canvas.drawPath(
      hullPath,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    final bridgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + h * 0.18),
        width: w * 1.15,
        height: h * 0.36,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      bridgeRect,
      Paint()
        ..color = const Color(0xFF284176)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      bridgeRect,
      Paint()
        ..color = NavShieldColors.cobaltAccent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final nodePaint = Paint()..color = accent;
    canvas.drawCircle(Offset(center.dx, center.dy - h * 0.52), 3.6, nodePaint);
    canvas.drawCircle(Offset(center.dx, center.dy + h * 0.55), 3.6, nodePaint);
  }

  @override
  bool shouldRepaint(covariant _CraftSilhouetteRadarPainter oldDelegate) {
    return oldDelegate.isSpoofed != isSpoofed ||
        oldDelegate.sweepPhase != sweepPhase;
  }
}
