import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';

/// Frosted-glass segmented pill toggling between synthetic `KOL -> SIN Sim`
/// and real Fintraffic Digitraffic `Live Ships (Baltic)` AIS telemetry.
class DataSourceTogglePill extends StatefulWidget {
  const DataSourceTogglePill({
    super.key,
    required this.mode,
    required this.onModeChanged,
  });

  final DataSourceMode mode;
  final ValueChanged<DataSourceMode> onModeChanged;

  @override
  State<DataSourceTogglePill> createState() => _DataSourceTogglePillState();
}

class _DataSourceTogglePillState extends State<DataSourceTogglePill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSim = widget.mode == DataSourceMode.simulatorKolSin;
    final isBaltic = widget.mode == DataSourceMode.liveBalticAis;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NavShieldColors.cardSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NavShieldColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: _SegmentButton(
              label: 'KOL → SIN Sim',
              selected: isSim,
              onTap: () => widget.onModeChanged(DataSourceMode.simulatorKolSin),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: _SegmentButton(
              label: 'Live Ships (Baltic)',
              selected: isBaltic,
              trailing: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final alpha = 0.45 + (_pulseController.value * 0.55);
                  return Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isBaltic
                          ? NavShieldColors.darkInk
                          : NavShieldColors.electricLime.withValues(
                              alpha: 0.14,
                            ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: NavShieldColors.electricLime.withValues(
                              alpha: alpha,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'LIVE AIS',
                          style: NavShieldTypography.tabular(
                            size: 9,
                            weight: FontWeight.w700,
                            color: NavShieldColors.electricLime,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              onTap: () => widget.onModeChanged(DataSourceMode.liveBalticAis),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? NavShieldColors.pureWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NavShieldTypography.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: selected
                        ? NavShieldColors.darkInk
                        : NavShieldColors.textSecondary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Convenience helper for firing async mode switches from UI callbacks.
void switchDataSourceMode(NavShieldController controller, DataSourceMode mode) {
  unawaited(controller.setDataSourceMode(mode));
}
