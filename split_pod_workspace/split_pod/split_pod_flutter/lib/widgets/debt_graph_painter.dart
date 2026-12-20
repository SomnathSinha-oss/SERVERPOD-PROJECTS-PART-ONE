import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';

/// Interactive directed debt-graph visualization powered by [CustomPainter].
///
/// Nodes represent group members colored by net standing (`#00FF66` creditor,
/// `#FF0055` debtor, muted settled). Weighted curved arrows show the minimum
/// set of transfers returned by the Min-Cash-Flow algorithm.
class DebtGraphView extends StatefulWidget {
  const DebtGraphView({
    super.key,
    required this.members,
    required this.summary,
    required this.currencyCode,
    this.height = 290,
  });

  final List<GroupMember> members;
  final GroupBalanceSummary summary;
  final String currencyCode;
  final double height;

  @override
  State<DebtGraphView> createState() => _DebtGraphViewState();
}

class _DebtGraphViewState extends State<DebtGraphView> {
  UuidValue? _focusedMemberId;

  Map<UuidValue, Offset> _computeNodePositions(Size size) {
    final positions = <UuidValue, Offset>{};
    final count = widget.members.length;
    if (count == 0) return positions;

    final center = Offset(size.width / 2, size.height / 2);
    if (count == 1 && widget.members.first.id != null) {
      positions[widget.members.first.id!] = center;
      return positions;
    }

    final radiusX = math.max(56.0, size.width / 2 - 48);
    final radiusY = math.max(56.0, size.height / 2 - 48);
    final startAngle = -math.pi / 2;

    for (var i = 0; i < count; i++) {
      final id = widget.members[i].id;
      if (id == null) continue;
      final angle = startAngle + (2 * math.pi * i / count);
      positions[id] = Offset(
        center.dx + radiusX * math.cos(angle),
        center.dy + radiusY * math.sin(angle),
      );
    }
    return positions;
  }

  void _handleTap(TapUpDetails details, Size size) {
    final positions = _computeNodePositions(size);
    UuidValue? hit;
    for (final entry in positions.entries) {
      if ((entry.value - details.localPosition).distance <= 28) {
        hit = entry.key;
        break;
      }
    }
    setState(() {
      _focusedMemberId = (hit != null && hit == _focusedMemberId) ? null : hit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final focusedMember = _focusedMemberId == null
        ? null
        : widget.members.where((m) => m.id == _focusedMemberId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: widget.height,
          decoration: SplitDecorations.card(
            color: SplitColors.obsidian,
            borderColor: SplitColors.border,
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return GestureDetector(
                onTapUp: (details) => _handleTap(details, size),
                child: CustomPaint(
                  size: size,
                  painter: _DebtGraphPainter(
                    members: widget.members,
                    summary: widget.summary,
                    currencyCode: widget.currencyCode,
                    nodePositions: _computeNodePositions(size),
                    focusedMemberId: _focusedMemberId,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: SplitSpacing.xs),
        Wrap(
          spacing: SplitSpacing.sm,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            _legendDot(SplitColors.emerald, 'Creditor'),
            _legendDot(SplitColors.crimson, 'Debtor'),
            _legendDot(SplitColors.textMuted, 'Settled'),
            Text(
              focusedMember == null
                  ? 'Tap a node to isolate'
                  : 'Showing ${focusedMember.displayName}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: focusedMember == null
                    ? SplitColors.textMuted
                    : SplitColors.info,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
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
          style: const TextStyle(
            fontSize: 11,
            color: SplitColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _DebtGraphPainter extends CustomPainter {
  _DebtGraphPainter({
    required this.members,
    required this.summary,
    required this.currencyCode,
    required this.nodePositions,
    required this.focusedMemberId,
  });

  final List<GroupMember> members;
  final GroupBalanceSummary summary;
  final String currencyCode;
  final Map<UuidValue, Offset> nodePositions;
  final UuidValue? focusedMemberId;

  static const double _nodeRadius = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGrid(canvas, size);

    final debts = summary.simplifiedDebts;
    final maxAmount = debts.fold<int>(
      1,
      (prev, d) => math.max(prev, d.amountCents),
    );

    // Draw directed weighted edges behind nodes.
    for (var i = 0; i < debts.length; i++) {
      final debt = debts[i];
      final from = nodePositions[debt.fromMemberId];
      final to = nodePositions[debt.toMemberId];
      if (from == null || to == null) continue;

      final isHighlighted =
          focusedMemberId == null ||
          debt.fromMemberId == focusedMemberId ||
          debt.toMemberId == focusedMemberId;

      _paintDirectedEdge(
        canvas,
        from: from,
        to: to,
        amountCents: debt.amountCents,
        maxAmountCents: maxAmount,
        isHighlighted: isHighlighted,
        curveSign: i.isEven ? 1.0 : -1.0,
      );
    }

    // Draw member nodes on top.
    for (final member in members) {
      final id = member.id;
      if (id == null) continue;
      final center = nodePositions[id];
      if (center == null) continue;

      final balance = summary.memberBalances[id] ?? 0;
      final isFocused = focusedMemberId == id;
      final isDimmed = focusedMemberId != null && !isFocused;

      _paintNode(
        canvas,
        center: center,
        member: member,
        balanceCents: balance,
        isFocused: isFocused,
        isDimmed: isDimmed,
      );
    }

    if (debts.isEmpty) {
      final tp = TextPainter(
        text: const TextSpan(
          text: 'All settled — zero transfers needed',
          style: TextStyle(
            color: SplitColors.emerald,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset((size.width - tp.width) / 2, size.height - 24),
      );
    }
  }

  void _paintGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SplitColors.border.withValues(alpha: 0.35)
      ..strokeWidth = 0.6;
    const step = 28.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _paintDirectedEdge(
    Canvas canvas, {
    required Offset from,
    required Offset to,
    required int amountCents,
    required int maxAmountCents,
    required bool isHighlighted,
    required double curveSign,
  }) {
    final delta = to - from;
    final dist = delta.distance;
    if (dist < _nodeRadius * 2 + 6) return;

    final dir = delta / dist;
    final normal = Offset(-dir.dy, dir.dx) * curveSign;

    final curveOffset = math.min(34.0, dist * 0.16);
    final mid = (from + to) / 2;
    final control = mid + normal * curveOffset;

    final start = from + dir * (_nodeRadius + 2);
    final endTangent = to - control;
    final endLen = endTangent.distance;
    final endDir = endLen > 0 ? endTangent / endLen : dir;
    final end = to - endDir * (_nodeRadius + 5);

    final weightRatio = amountCents / maxAmountCents;
    final strokeWidth = 1.4 + weightRatio * 2.2;
    final edgeColor = isHighlighted
        ? SplitColors.amber.withValues(alpha: 0.85)
        : SplitColors.borderStrong.withValues(alpha: 0.25);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

    final linePaint = Paint()
      ..color = edgeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Arrowhead
    const arrowLen = 8.5;
    const arrowSpread = 0.48;
    final angle = math.atan2(endDir.dy, endDir.dx);
    final arrowPath = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - arrowLen * math.cos(angle - arrowSpread),
        end.dy - arrowLen * math.sin(angle - arrowSpread),
      )
      ..lineTo(
        end.dx - arrowLen * math.cos(angle + arrowSpread),
        end.dy - arrowLen * math.sin(angle + arrowSpread),
      )
      ..close();

    canvas.drawPath(arrowPath, Paint()..color = edgeColor);

    if (!isHighlighted) return;

    // Label at quadratic bezier t=0.5
    final labelCenter = Offset(
      0.25 * start.dx + 0.5 * control.dx + 0.25 * end.dx,
      0.25 * start.dy + 0.5 * control.dy + 0.25 * end.dy,
    );

    final formatted = formatCurrencyCents(
      amountCents,
      currencyCode: currencyCode,
    );
    final textPainter = TextPainter(
      text: TextSpan(
        text: formatted,
        style: SplitTypography.mono(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: SplitColors.amber,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: labelCenter,
        width: textPainter.width + 10,
        height: textPainter.height + 4,
      ),
      const Radius.circular(6),
    );

    canvas.drawRRect(badgeRect, Paint()..color = SplitColors.surface);
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = SplitColors.amberBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    textPainter.paint(
      canvas,
      Offset(
        labelCenter.dx - textPainter.width / 2,
        labelCenter.dy - textPainter.height / 2,
      ),
    );
  }

  void _paintNode(
    Canvas canvas, {
    required Offset center,
    required GroupMember member,
    required int balanceCents,
    required bool isFocused,
    required bool isDimmed,
  }) {
    final ringColor = SplitColors.balanceColor(balanceCents);
    final alpha = isDimmed ? 0.35 : 1.0;

    if (balanceCents != 0 && !isDimmed) {
      canvas.drawCircle(
        center,
        _nodeRadius + (isFocused ? 5 : 2),
        Paint()
          ..color = ringColor.withValues(alpha: isFocused ? 0.28 : 0.14)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    canvas.drawCircle(
      center,
      _nodeRadius,
      Paint()..color = SplitColors.surface.withValues(alpha: alpha),
    );
    canvas.drawCircle(
      center,
      _nodeRadius,
      Paint()
        ..color = ringColor.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isFocused ? 2.6 : 1.7,
    );

    final initialsPainter = TextPainter(
      text: TextSpan(
        text: initialsFor(member.displayName),
        style: TextStyle(
          color: SplitColors.textPrimary.withValues(alpha: alpha),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    initialsPainter.paint(
      canvas,
      Offset(
        center.dx - initialsPainter.width / 2,
        center.dy - initialsPainter.height / 2,
      ),
    );

    final namePainter = TextPainter(
      text: TextSpan(
        text: member.displayName,
        style: TextStyle(
          color: SplitColors.textSecondary.withValues(alpha: alpha),
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 74);
    namePainter.paint(
      canvas,
      Offset(center.dx - namePainter.width / 2, center.dy + _nodeRadius + 4),
    );
  }

  @override
  bool shouldRepaint(covariant _DebtGraphPainter oldDelegate) {
    return oldDelegate.members != members ||
        oldDelegate.summary != summary ||
        oldDelegate.currencyCode != currencyCode ||
        oldDelegate.focusedMemberId != focusedMemberId;
  }
}
