import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/quant_pod_controller.dart';
import '../theme/quant_theme.dart';

/// Dual-pane CustomPainter chart displaying Strategy Equity vs. Buy & Hold
/// Benchmark (top) and synchronized Underwater Drawdown % (bottom).
class EquityChartView extends StatefulWidget {
  const EquityChartView({
    super.key,
    required this.points,
    required this.runCode,
    required this.symbol,
    this.height = 370,
  });

  final List<EquityPoint> points;
  final String runCode;
  final String symbol;
  final double height;

  @override
  State<EquityChartView> createState() => _EquityChartViewState();
}

class _EquityChartViewState extends State<EquityChartView> {
  static const double _leftAxisWidth = 74;
  static const double _rightPadding = 16;

  int? _hoverIndex;
  Offset? _hoverPosition;

  void _updateHover(Offset localPosition, double width) {
    if (widget.points.isEmpty) return;
    final plotWidth = math.max(1.0, width - _leftAxisWidth - _rightPadding);
    final relX = (localPosition.dx - _leftAxisWidth).clamp(0.0, plotWidth);
    final fraction = widget.points.length == 1 ? 0.0 : relX / plotWidth;
    final index = (fraction * (widget.points.length - 1)).round().clamp(
      0,
      widget.points.length - 1,
    );
    if (_hoverIndex != index || _hoverPosition != localPosition) {
      setState(() {
        _hoverIndex = index;
        _hoverPosition = localPosition;
      });
    }
  }

  void _clearHover() {
    if (_hoverIndex != null || _hoverPosition != null) {
      setState(() {
        _hoverIndex = null;
        _hoverPosition = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final hoveredPoint = (_hoverIndex != null && _hoverIndex! < points.length)
        ? points[_hoverIndex!]
        : null;

    return Container(
      decoration: QuantDecorations.panel(),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildChartHeader(hoveredPoint),
          const SizedBox(height: 10),
          SizedBox(
            height: widget.height,
            child: points.length < 2
                ? Center(
                    child: Text(
                      'Run a backtest on a CSV with >= 2 rows to render equity and drawdown curves.',
                      style: QuantTypography.mono(
                        fontSize: 12,
                        color: QuantColors.textMuted,
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final height = constraints.maxHeight;
                      return MouseRegion(
                        cursor: SystemMouseCursors.precise,
                        onHover: (event) =>
                            _updateHover(event.localPosition, width),
                        onExit: (_) => _clearHover(),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (details) =>
                              _updateHover(details.localPosition, width),
                          onPanUpdate: (details) =>
                              _updateHover(details.localPosition, width),
                          child: Stack(
                            clipBehavior: Clip.hardEdge,
                            children: <Widget>[
                              CustomPaint(
                                size: Size(width, height),
                                painter: _EquityAndDrawdownPainter(
                                  points: points,
                                  hoverIndex: _hoverIndex,
                                  leftAxisWidth: _leftAxisWidth,
                                  rightPadding: _rightPadding,
                                ),
                              ),
                              if (hoveredPoint != null &&
                                  _hoverPosition != null)
                                _buildHoverTooltip(
                                  point: hoveredPoint,
                                  chartWidth: width,
                                  chartHeight: height,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartHeader(EquityPoint? hovered) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: QuantDecorations.pill(
                backgroundColor: QuantColors.cyanDim,
                borderColor: QuantColors.cyanBorder,
              ),
              child: Text(
                widget.runCode,
                style: QuantTypography.badge.copyWith(color: QuantColors.cyan),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'EQUITY CURVE & UNDERWATER DRAWDOWN',
              style: QuantTypography.tableHeader.copyWith(
                color: QuantColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(${widget.symbol})',
              style: QuantTypography.mono(
                fontSize: 11,
                color: QuantColors.textSecondary,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const _LegendChip(
              color: QuantColors.emerald,
              label: 'Strategy Equity',
              dashed: false,
            ),
            const SizedBox(width: 12),
            const _LegendChip(
              color: QuantColors.amber,
              label: 'Buy & Hold',
              dashed: true,
            ),
            const SizedBox(width: 12),
            const _LegendChip(
              color: QuantColors.crimson,
              label: 'Drawdown %',
              dashed: false,
            ),
            if (hovered != null) ...<Widget>[
              const SizedBox(width: 14),
              Text(
                '${hovered.date}  ${_formatCurrency(hovered.equity)}',
                style: QuantTypography.mono(
                  fontSize: 11,
                  color: QuantColors.cyan,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildHoverTooltip({
    required EquityPoint point,
    required double chartWidth,
    required double chartHeight,
  }) {
    const cardWidth = 218.0;
    const cardHeight = 104.0;
    final plotWidth = math.max(
      1.0,
      chartWidth - _leftAxisWidth - _rightPadding,
    );
    final idx = _hoverIndex ?? 0;
    final pointX = widget.points.length <= 1
        ? _leftAxisWidth
        : _leftAxisWidth + (idx / (widget.points.length - 1)) * plotWidth;

    final placeLeft = pointX + cardWidth + 18 > chartWidth;
    final left = (placeLeft ? pointX - cardWidth - 12 : pointX + 12)
        .clamp(
          _leftAxisWidth + 4,
          math.max(_leftAxisWidth + 4, chartWidth - cardWidth - 8),
        )
        .toDouble();
    final top = ((_hoverPosition?.dy ?? 20) - 24)
        .clamp(
          8.0,
          math.max(8.0, chartHeight - cardHeight - 28),
        )
        .toDouble();

    return Positioned(
      left: left,
      top: top,
      width: cardWidth,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: QuantDecorations.panel(
            color: QuantColors.slate.withValues(alpha: 0.96),
            borderColor: QuantColors.cyanBorder,
            radius: 6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                point.date,
                style: QuantTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: QuantColors.cyan,
                ),
              ),
              const SizedBox(height: 5),
              _TooltipRow(
                label: 'EQUITY',
                value: _formatCurrency(point.equity),
                valueColor: QuantColors.emerald,
              ),
              _TooltipRow(
                label: 'BENCHMARK',
                value: _formatCurrency(point.benchmark),
                valueColor: QuantColors.amber,
              ),
              _TooltipRow(
                label: 'DRAWDOWN',
                value: '${point.drawdownPct.toStringAsFixed(2)}%',
                valueColor: point.drawdownPct < 0
                    ? QuantColors.crimson
                    : QuantColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    required this.dashed,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: 14,
          height: 3,
          child: dashed
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(width: 5, height: 2, color: color),
                    Container(width: 5, height: 2, color: color),
                  ],
                )
              : Container(height: 2.5, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: QuantTypography.sans(
            fontSize: 11,
            color: QuantColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TooltipRow extends StatelessWidget {
  const _TooltipRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: QuantTypography.mono(
              fontSize: 10,
              color: QuantColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: QuantTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EquityAndDrawdownPainter extends CustomPainter {
  _EquityAndDrawdownPainter({
    required this.points,
    required this.hoverIndex,
    required this.leftAxisWidth,
    required this.rightPadding,
  });

  final List<EquityPoint> points;
  final int? hoverIndex;
  final double leftAxisWidth;
  final double rightPadding;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    const topPadding = 10.0;
    const paneGap = 18.0;
    const bottomAxisHeight = 22.0;

    final availableHeight = math.max(
      120.0,
      size.height - topPadding - paneGap - bottomAxisHeight,
    );
    final equityHeight = availableHeight * 0.68;
    final drawdownHeight = availableHeight * 0.32;

    final equityRect = Rect.fromLTWH(
      leftAxisWidth,
      topPadding,
      math.max(10.0, size.width - leftAxisWidth - rightPadding),
      equityHeight,
    );
    final drawdownRect = Rect.fromLTWH(
      leftAxisWidth,
      equityRect.bottom + paneGap,
      equityRect.width,
      drawdownHeight,
    );

    _paintEquityPane(canvas, equityRect);
    _paintDrawdownPane(canvas, drawdownRect);
    _paintDateAxis(canvas, drawdownRect);
    _paintCrosshair(canvas, equityRect, drawdownRect);
  }

  void _paintEquityPane(Canvas canvas, Rect rect) {
    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    for (final p in points) {
      minVal = math.min(minVal, math.min(p.equity, p.benchmark));
      maxVal = math.max(maxVal, math.max(p.equity, p.benchmark));
    }
    if (!minVal.isFinite || !maxVal.isFinite) return;
    if ((maxVal - minVal).abs() < 1e-6) {
      minVal -= 1000;
      maxVal += 1000;
    } else {
      final pad = (maxVal - minVal) * 0.08;
      minVal -= pad;
      maxVal += pad;
    }

    final gridPaint = Paint()
      ..color = QuantColors.border.withValues(alpha: 0.75)
      ..strokeWidth = 1;

    const gridSteps = 4;
    for (var i = 0; i <= gridSteps; i++) {
      final t = i / gridSteps;
      final y = rect.top + rect.height * t;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);
      final value = maxVal - (maxVal - minVal) * t;
      _drawAxisText(
        canvas,
        _formatCompactCurrency(value),
        Offset(4, y - 7),
        rect.left - 10,
      );
    }

    final equityPath = Path();
    final benchmarkPath = Path();
    final areaPath = Path();

    for (var i = 0; i < points.length; i++) {
      final x = rect.left + (i / (points.length - 1)) * rect.width;
      final eqY = _valueToY(points[i].equity, minVal, maxVal, rect);
      final bmY = _valueToY(points[i].benchmark, minVal, maxVal, rect);

      if (i == 0) {
        equityPath.moveTo(x, eqY);
        benchmarkPath.moveTo(x, bmY);
        areaPath.moveTo(x, rect.bottom);
        areaPath.lineTo(x, eqY);
      } else {
        final prevX = rect.left + ((i - 1) / (points.length - 1)) * rect.width;
        final prevEqY = _valueToY(points[i - 1].equity, minVal, maxVal, rect);
        final midX = (prevX + x) / 2;
        equityPath.cubicTo(midX, prevEqY, midX, eqY, x, eqY);
        areaPath.cubicTo(midX, prevEqY, midX, eqY, x, eqY);
        benchmarkPath.lineTo(x, bmY);
      }
    }
    areaPath.lineTo(rect.right, rect.bottom);
    areaPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          QuantColors.emerald.withValues(alpha: 0.24),
          QuantColors.emerald.withValues(alpha: 0.01),
        ],
      ).createShader(rect);
    canvas.drawPath(areaPath, fillPaint);

    final benchmarkPaint = Paint()
      ..color = QuantColors.amber.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    _drawDashedPath(canvas, benchmarkPath, benchmarkPaint, dash: 5, gap: 4);

    final equityPaint = Paint()
      ..color = QuantColors.emerald
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(equityPath, equityPaint);
  }

  void _paintDrawdownPane(Canvas canvas, Rect rect) {
    var minDd = 0.0;
    for (final p in points) {
      if (p.drawdownPct < minDd) minDd = p.drawdownPct;
    }
    final floorDd = minDd < -0.5 ? minDd * 1.12 : -1.0;

    final gridPaint = Paint()
      ..color = QuantColors.border.withValues(alpha: 0.75)
      ..strokeWidth = 1;

    for (final t in <double>[0.0, 0.5, 1.0]) {
      final y = rect.top + rect.height * t;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);
      final labelVal = floorDd * t;
      _drawAxisText(
        canvas,
        '${labelVal.toStringAsFixed(1)}%',
        Offset(4, y - 7),
        rect.left - 10,
      );
    }

    final ddPath = Path();
    final ddArea = Path();
    for (var i = 0; i < points.length; i++) {
      final x = rect.left + (i / (points.length - 1)) * rect.width;
      final normalized = (points[i].drawdownPct / floorDd).clamp(0.0, 1.0);
      final y = rect.top + normalized * rect.height;
      if (i == 0) {
        ddPath.moveTo(x, y);
        ddArea.moveTo(x, rect.top);
        ddArea.lineTo(x, y);
      } else {
        ddPath.lineTo(x, y);
        ddArea.lineTo(x, y);
      }
    }
    ddArea.lineTo(rect.right, rect.top);
    ddArea.close();

    final ddFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          QuantColors.crimson.withValues(alpha: 0.08),
          QuantColors.crimson.withValues(alpha: 0.36),
        ],
      ).createShader(rect);
    canvas.drawPath(ddArea, ddFill);

    final ddLine = Paint()
      ..color = QuantColors.crimson
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(ddPath, ddLine);
  }

  void _paintDateAxis(Canvas canvas, Rect drawdownRect) {
    final tickIndices = <int>{
      0,
      (points.length - 1) ~/ 4,
      (points.length - 1) ~/ 2,
      ((points.length - 1) * 3) ~/ 4,
      points.length - 1,
    };

    for (final idx in tickIndices) {
      final x =
          drawdownRect.left + (idx / (points.length - 1)) * drawdownRect.width;
      final label = points[idx].date;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: QuantTypography.mono(
            fontSize: 10,
            color: QuantColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 90);
      final dx = (x - tp.width / 2)
          .clamp(
            drawdownRect.left,
            math.max(drawdownRect.left, drawdownRect.right - tp.width),
          )
          .toDouble();
      tp.paint(canvas, Offset(dx, drawdownRect.bottom + 6));
    }
  }

  void _paintCrosshair(Canvas canvas, Rect equityRect, Rect drawdownRect) {
    if (hoverIndex == null || hoverIndex! >= points.length) return;
    final idx = hoverIndex!;
    final x = equityRect.left + (idx / (points.length - 1)) * equityRect.width;

    final crosshairPaint = Paint()
      ..color = QuantColors.cyan.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(x, equityRect.top),
      Offset(x, drawdownRect.bottom),
      crosshairPaint,
    );

    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    var minDd = 0.0;
    for (final p in points) {
      minVal = math.min(minVal, math.min(p.equity, p.benchmark));
      maxVal = math.max(maxVal, math.max(p.equity, p.benchmark));
      if (p.drawdownPct < minDd) minDd = p.drawdownPct;
    }
    if ((maxVal - minVal).abs() < 1e-6) {
      minVal -= 1000;
      maxVal += 1000;
    } else {
      final pad = (maxVal - minVal) * 0.08;
      minVal -= pad;
      maxVal += pad;
    }
    final floorDd = minDd < -0.5 ? minDd * 1.12 : -1.0;

    final point = points[idx];
    final eqY = _valueToY(point.equity, minVal, maxVal, equityRect);
    final bmY = _valueToY(point.benchmark, minVal, maxVal, equityRect);
    final ddY =
        drawdownRect.top +
        (point.drawdownPct / floorDd).clamp(0.0, 1.0) * drawdownRect.height;

    _drawMarker(canvas, Offset(x, eqY), QuantColors.emerald);
    _drawMarker(canvas, Offset(x, bmY), QuantColors.amber);
    _drawMarker(canvas, Offset(x, ddY), QuantColors.crimson);
  }

  void _drawMarker(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center,
      5,
      Paint()..color = color.withValues(alpha: 0.25),
    );
    canvas.drawCircle(center, 3.2, Paint()..color = color);
    canvas.drawCircle(
      center,
      3.2,
      Paint()
        ..color = QuantColors.obsidian
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  double _valueToY(double val, double minVal, double maxVal, Rect rect) {
    final norm = ((val - minVal) / (maxVal - minVal)).clamp(0.0, 1.0);
    return rect.bottom - norm * rect.height;
  }

  void _drawAxisText(
    Canvas canvas,
    String text,
    Offset offset,
    double maxWidth,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: QuantTypography.mono(
          fontSize: 10,
          color: QuantColors.textMuted,
        ),
      ),
      textAlign: TextAlign.right,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    tp.paint(canvas, offset);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EquityAndDrawdownPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.hoverIndex != hoverIndex;
  }
}

String _formatCurrency(double value) {
  final sign = value < 0 ? '-' : '';
  final abs = value.abs();
  final fixed = abs.toStringAsFixed(0);
  final buffer = StringBuffer();
  for (var i = 0; i < fixed.length; i++) {
    final revIdx = fixed.length - i;
    buffer.write(fixed[i]);
    if (revIdx > 1 && revIdx % 3 == 1) buffer.write(',');
  }
  return '$sign\$${buffer.toString()}';
}

String _formatCompactCurrency(double value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1000000) {
    return '$sign\$${(abs / 1000000).toStringAsFixed(2)}M';
  }
  if (abs >= 1000) {
    return '$sign\$${(abs / 1000).toStringAsFixed(1)}k';
  }
  return '$sign\$${abs.toStringAsFixed(0)}';
}
