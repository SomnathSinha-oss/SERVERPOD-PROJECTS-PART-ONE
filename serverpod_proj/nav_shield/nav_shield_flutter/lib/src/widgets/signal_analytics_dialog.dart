import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../controllers/nav_shield_controller.dart';
import '../models/dashboard_mock_data.dart';
import '../theme/nav_shield_theme.dart';

/// Opens the live-updating Signal & Corridor Analytics modal backed by real
/// PostgreSQL telemetry and active alerts from [controller].
Future<void> showSignalAnalyticsDialog(
  BuildContext context,
  NavShieldController controller,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => _SignalAnalyticsDialog(controller: controller),
  );
}

class _SignalAnalyticsDialog extends StatelessWidget {
  const _SignalAnalyticsDialog({required this.controller});

  final NavShieldController controller;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 720),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final history = controller.telemetryHistory;
            final alerts = controller.activeAlerts;
            final totalPoints = history.length;
            final spoofedPoints = history.where((p) => p.isSpoofed).length;
            final spoofRate = totalPoints > 0
                ? (spoofedPoints / totalPoints) * 100.0
                : 0.0;

            var peakDrift = 0.0;
            for (final p in history) {
              if (p.driftMeters > peakDrift) peakDrift = p.driftMeters;
            }
            for (final a in alerts) {
              if (a.driftMeters > peakDrift) peakDrift = a.driftMeters;
            }

            final avgSpeed = totalPoints > 0
                ? history
                          .map((p) => p.reportedSpeedKnots)
                          .reduce((a, b) => a + b) /
                      totalPoints
                : 0.0;

            final chartPoints = history.take(20).toList().reversed.toList();

            return GlassCard(
              borderRadius: 22,
              backgroundColor: NavShieldColors.cardSurfaceElevated,
              borderColor: NavShieldColors.cardBorder,
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.analytics_outlined,
                          size: 22,
                          color: NavShieldColors.electricLime,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Signal & Corridor Analytics',
                                style: NavShieldTypography.display(
                                  size: 19,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Live telemetry analytics for ${controller.selectedVesselId} (${controller.activeCorridorRoute})',
                                style: NavShieldTypography.tabular(
                                  size: 11,
                                  color: NavShieldColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPillBadge(
                          label: controller.isLiveMonitoring
                              ? 'LIVE STREAM'
                              : 'PAUSED',
                          backgroundColor: controller.isLiveMonitoring
                              ? NavShieldColors.electricLime.withValues(
                                  alpha: 0.14,
                                )
                              : NavShieldColors.slateChannel.withValues(
                                  alpha: 0.35,
                                ),
                          foregroundColor: controller.isLiveMonitoring
                              ? NavShieldColors.electricLime
                              : NavShieldColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: NavShieldColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Summary KPI Row.
                    LayoutBuilder(
                      builder: (context, kpiConstraints) {
                        final compact = kpiConstraints.maxWidth < 600;
                        final kpis = [
                          _KpiMetricCard(
                            label: 'TOTAL POINTS INGESTED',
                            value: '$totalPoints',
                            accent: NavShieldColors.cobaltAccent,
                          ),
                          _KpiMetricCard(
                            label: 'SPOOF RATE',
                            value: '${spoofRate.toStringAsFixed(1)}%',
                            accent: spoofRate > 0
                                ? NavShieldColors.neonCrimson
                                : NavShieldColors.electricLime,
                          ),
                          _KpiMetricCard(
                            label: 'PEAK DR DRIFT',
                            value: peakDrift >= 1000
                                ? '${(peakDrift / 1000).toStringAsFixed(2)} km'
                                : '${peakDrift.toStringAsFixed(1)} m',
                            accent: peakDrift > controller.driftThresholdMeters
                                ? NavShieldColors.neonCrimson
                                : NavShieldColors.electricLime,
                          ),
                          _KpiMetricCard(
                            label: 'AVERAGE SPEED',
                            value: '${avgSpeed.toStringAsFixed(1)} kt',
                            accent: NavShieldColors.textPrimary,
                          ),
                        ];

                        if (compact) {
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final card in kpis)
                                SizedBox(
                                  width: (kpiConstraints.maxWidth - 10) / 2,
                                  child: card,
                                ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            for (var i = 0; i < kpis.length; i++) ...[
                              Expanded(child: kpis[i]),
                              if (i < kpis.length - 1)
                                const SizedBox(width: 10),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Live Drift Trend Chart (last 20 TelemetryPoint records).
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0x66090E1A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: NavShieldColors.cardBorderSubtle,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Live Drift Trend (Last ${chartPoints.length} Points)',
                                  style: NavShieldTypography.display(
                                    size: 14,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                'Threshold: ${controller.driftThresholdMeters.toStringAsFixed(0)} m',
                                style: NavShieldTypography.tabular(
                                  size: 11,
                                  color: NavShieldColors.amberWarning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 170,
                            child: chartPoints.isEmpty
                                ? Center(
                                    child: Text(
                                      'Awaiting telemetry points to plot drift trend...',
                                      style: NavShieldTypography.body(
                                        size: 12,
                                        color: NavShieldColors.textMuted,
                                      ),
                                    ),
                                  )
                                : CustomPaint(
                                    painter: _DriftTrendChartPainter(
                                      points: chartPoints,
                                      thresholdMeters:
                                          controller.driftThresholdMeters,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Corridor & Constellation Breakdown.
                    LayoutBuilder(
                      builder: (context, bdConstraints) {
                        final wide = bdConstraints.maxWidth >= 620;
                        final corridorCard = _CorridorBreakdownCard(
                          history: history,
                          alerts: alerts,
                        );
                        final constellationCard = _ConstellationHealthCard(
                          channels: controller.liveChannels,
                        );

                        if (wide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: corridorCard),
                              const SizedBox(width: 12),
                              Expanded(child: constellationCard),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            corridorCard,
                            const SizedBox(height: 12),
                            constellationCard,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x66090E1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NavShieldColors.cardBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NavShieldTypography.body(
              size: 10,
              weight: FontWeight.w700,
              color: NavShieldColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NavShieldTypography.tabular(
              size: 20,
              weight: FontWeight.w700,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _CorridorBreakdownCard extends StatelessWidget {
  const _CorridorBreakdownCard({
    required this.history,
    required this.alerts,
  });

  final List<TelemetryPoint> history;
  final List<SpoofingAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final corridors = [
      CorridorPreset.kolSin,
      CorridorPreset.bomDxb,
      CorridorPreset.delSin,
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x66090E1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NavShieldColors.cardBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Corridor Breakdown',
            style: NavShieldTypography.display(
              size: 14,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final corridor in corridors) ...[
            _buildCorridorRow(corridor),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildCorridorRow(CorridorPreset corridor) {
    final nominalCount = history
        .where((p) => p.vesselId == corridor.vesselId && !p.isSpoofed)
        .length;
    final historySpoofs = history
        .where((p) => p.vesselId == corridor.vesselId && p.isSpoofed)
        .length;
    final alertSpoofs = alerts
        .where((a) => a.vesselId == corridor.vesselId)
        .length;
    final spoofCount = math.max(historySpoofs, alertSpoofs);

    return Row(
      children: [
        Expanded(
          child: Text(
            corridor.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NavShieldTypography.body(
              size: 12,
              color: NavShieldColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$nominalCount nom',
          style: NavShieldTypography.tabular(
            size: 11,
            color: NavShieldColors.electricLime,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$spoofCount spoof',
          style: NavShieldTypography.tabular(
            size: 11,
            color: spoofCount > 0
                ? NavShieldColors.neonCrimson
                : NavShieldColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _ConstellationHealthCard extends StatelessWidget {
  const _ConstellationHealthCard({required this.channels});

  final List<GnssSensorChannel> channels;

  @override
  Widget build(BuildContext context) {
    const groups = [
      ('GPS', 'GPS'),
      ('GAL', 'Galileo'),
      ('GLO', 'GLONASS'),
      ('BDS', 'BeiDou'),
      ('INS', 'IMU / INS'),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x66090E1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NavShieldColors.cardBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'GNSS Constellation Health',
            style: NavShieldTypography.display(
              size: 14,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final (code, name) in groups) ...[
            _buildConstellationRow(code, name),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildConstellationRow(String code, String name) {
    final subset = channels.where((c) => c.constellation == code).toList();
    final spoofed = subset
        .where((c) => c.status == GnssChannelStatus.spoofed)
        .length;
    final locked = subset
        .where((c) => c.status == GnssChannelStatus.locked)
        .length;
    final avgSnr = subset.isNotEmpty
        ? subset.map((c) => c.snrDb).reduce((a, b) => a + b) / subset.length
        : 0.0;

    final statusColor = spoofed > 0
        ? NavShieldColors.neonCrimson
        : (locked > 0
              ? NavShieldColors.electricLime
              : NavShieldColors.textSecondary);
    final statusLabel = spoofed > 0
        ? '$spoofed SPOOFED'
        : '$locked/${subset.length} LOCK';

    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: NavShieldTypography.body(
              size: 12,
              color: NavShieldColors.textPrimary,
            ),
          ),
        ),
        Text(
          '${avgSnr.toStringAsFixed(1)} dB',
          style: NavShieldTypography.tabular(
            size: 11,
            color: NavShieldColors.textSecondary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          statusLabel,
          style: NavShieldTypography.tabular(
            size: 11,
            weight: FontWeight.w700,
            color: statusColor,
          ),
        ),
      ],
    );
  }
}

class _DriftTrendChartPainter extends CustomPainter {
  const _DriftTrendChartPainter({
    required this.points,
    required this.thresholdMeters,
  });

  final List<TelemetryPoint> points;
  final double thresholdMeters;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= 0 || size.height <= 0) return;

    const padLeft = 10.0;
    const padRight = 10.0;
    const padTop = 14.0;
    const padBottom = 18.0;

    final drawW = math.max(1.0, size.width - padLeft - padRight);
    final drawH = math.max(1.0, size.height - padTop - padBottom);

    var maxDrift = thresholdMeters * 1.3;
    for (final p in points) {
      if (p.driftMeters > maxDrift) maxDrift = p.driftMeters * 1.1;
    }

    // Horizontal breach threshold line (dashed).
    final thresholdRatio = (thresholdMeters / maxDrift).clamp(0.0, 1.0);
    final thresholdY = padTop + (1.0 - thresholdRatio) * drawH;
    final threshPaint = Paint()
      ..color = NavShieldColors.amberWarning.withValues(alpha: 0.7)
      ..strokeWidth = 1.4;

    var dashX = padLeft;
    while (dashX < size.width - padRight) {
      final nextX = math.min(dashX + 6.0, size.width - padRight);
      canvas.drawLine(
        Offset(dashX, thresholdY),
        Offset(nextX, thresholdY),
        threshPaint,
      );
      dashX += 11.0;
    }

    final thresholdTp = TextPainter(
      text: TextSpan(
        text: '${thresholdMeters.toStringAsFixed(0)} m BREACH',
        style: NavShieldTypography.tabular(
          size: 9,
          weight: FontWeight.w700,
          color: NavShieldColors.amberWarning,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    thresholdTp.paint(
      canvas,
      Offset(padLeft + 4, math.max(0.0, thresholdY - 13.0)),
    );

    // Compute plotted points.
    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? padLeft + drawW / 2.0
          : padLeft + (i / (points.length - 1)) * drawW;
      final yRatio = (points[i].driftMeters / maxDrift).clamp(0.0, 1.0);
      final y = padTop + (1.0 - yRatio) * drawH;
      coords.add(Offset(x, y));
    }

    // Connecting line segments.
    for (var i = 1; i < coords.length; i++) {
      final isBreach =
          points[i].isSpoofed || points[i].driftMeters > thresholdMeters;
      canvas.drawLine(
        coords[i - 1],
        coords[i],
        Paint()
          ..color =
              (isBreach
                      ? NavShieldColors.neonCrimson
                      : NavShieldColors.electricLime)
                  .withValues(alpha: 0.78)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // Data point nodes.
    for (var i = 0; i < coords.length; i++) {
      final isBreach =
          points[i].isSpoofed || points[i].driftMeters > thresholdMeters;
      final color = isBreach
          ? NavShieldColors.neonCrimson
          : NavShieldColors.electricLime;
      canvas.drawCircle(
        coords[i],
        5.5,
        Paint()..color = color.withValues(alpha: 0.25),
      );
      canvas.drawCircle(coords[i], 3.4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _DriftTrendChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.thresholdMeters != thresholdMeters;
  }
}
