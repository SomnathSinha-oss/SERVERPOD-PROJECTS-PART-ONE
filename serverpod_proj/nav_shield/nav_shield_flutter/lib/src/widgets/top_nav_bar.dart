// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../models/dashboard_mock_data.dart';
import '../theme/nav_shield_theme.dart';

/// Top navigation bar with NavShield brand mark, frosted-glass tab switcher,
/// notification bell alert dropdown, and operator profile pill.
class TopNavBar extends StatelessWidget {
  const TopNavBar({
    super.key,
    required this.activeTabIndex,
    required this.onTabSelected,
    required this.activeAlerts,
    required this.isLiveMonitoring,
    this.onSearchPressed,
    this.onInspectAlert,
    this.onViewAllAlerts,
  });

  final int activeTabIndex;
  final ValueChanged<int> onTabSelected;
  final List<SpoofingAlert> activeAlerts;
  final bool isLiveMonitoring;
  final VoidCallback? onSearchPressed;
  final ValueChanged<SpoofingAlert>? onInspectAlert;
  final VoidCallback? onViewAllAlerts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 980;

        return Row(
          children: [
            const _BrandWordmark(),
            const SizedBox(width: 16),
            if (!compact)
              Expanded(
                child: Center(
                  child: _FrostedTabPillBar(
                    activeTabIndex: activeTabIndex,
                    onTabSelected: onTabSelected,
                  ),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 12),
            _RightActionCluster(
              activeAlerts: activeAlerts,
              isLiveMonitoring: isLiveMonitoring,
              compact: compact,
              onSearchPressed: onSearchPressed,
              onInspectAlert: onInspectAlert,
              onViewAllAlerts: onViewAllAlerts,
            ),
          ],
        );
      },
    );
  }
}

/// Secondary compact tab bar rendered below the header on narrow viewports.
class CompactTabRow extends StatelessWidget {
  const CompactTabRow({
    super.key,
    required this.activeTabIndex,
    required this.onTabSelected,
  });

  final int activeTabIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: _FrostedTabPillBar(
        activeTabIndex: activeTabIndex,
        onTabSelected: onTabSelected,
      ),
    );
  }
}

class _BrandWordmark extends StatelessWidget {
  const _BrandWordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: NavShieldColors.electricLime.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: NavShieldColors.electricLime.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: CustomPaint(
            painter: _NavShieldLogoPainter(),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'NavShield',
          style: NavShieldTypography.display(
            size: 20,
            weight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _NavShieldLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shieldPath = Path()
      ..moveTo(w * 0.50, h * 0.18)
      ..lineTo(w * 0.78, h * 0.30)
      ..lineTo(w * 0.74, h * 0.62)
      ..lineTo(w * 0.50, h * 0.82)
      ..lineTo(w * 0.26, h * 0.62)
      ..lineTo(w * 0.22, h * 0.30)
      ..close();

    final outlinePaint = Paint()
      ..color = NavShieldColors.electricLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round;

    final chevronPath = Path()
      ..moveTo(w * 0.50, h * 0.33)
      ..lineTo(w * 0.63, h * 0.60)
      ..lineTo(w * 0.50, h * 0.53)
      ..lineTo(w * 0.37, h * 0.60)
      ..close();

    final fillPaint = Paint()
      ..color = NavShieldColors.electricLime
      ..style = PaintingStyle.fill;

    canvas.drawPath(shieldPath, outlinePaint);
    canvas.drawPath(chevronPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FrostedTabPillBar extends StatelessWidget {
  const _FrostedTabPillBar({
    required this.activeTabIndex,
    required this.onTabSelected,
  });

  final int activeTabIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final tabs = DashboardMockData.navTabs;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NavShieldColors.cardSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: NavShieldColors.cardBorder,
          width: 1,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < tabs.length; i++)
              _NavTabItem(
                label: tabs[i],
                isActive: i == activeTabIndex,
                onTap: () => onTabSelected(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: isActive ? NavShieldColors.pureWhite : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            child: Text(
              label,
              style: NavShieldTypography.body(
                size: 13,
                weight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? NavShieldColors.darkInk
                    : NavShieldColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RightActionCluster extends StatelessWidget {
  const _RightActionCluster({
    required this.activeAlerts,
    required this.isLiveMonitoring,
    required this.compact,
    this.onSearchPressed,
    this.onInspectAlert,
    this.onViewAllAlerts,
  });

  final List<SpoofingAlert> activeAlerts;
  final bool isLiveMonitoring;
  final bool compact;
  final VoidCallback? onSearchPressed;
  final ValueChanged<SpoofingAlert>? onInspectAlert;
  final VoidCallback? onViewAllAlerts;

  @override
  Widget build(BuildContext context) {
    final alertCount = activeAlerts.length;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact) ...[
          StatusPillBadge(
            label: isLiveMonitoring ? 'LIVE 2S' : 'PAUSED',
            backgroundColor: isLiveMonitoring
                ? NavShieldColors.electricLime.withValues(alpha: 0.14)
                : NavShieldColors.slateChannel.withValues(alpha: 0.4),
            foregroundColor: isLiveMonitoring
                ? NavShieldColors.electricLime
                : NavShieldColors.textSecondary,
            dotColor: isLiveMonitoring
                ? NavShieldColors.electricLime
                : NavShieldColors.textMuted,
          ),
          const SizedBox(width: 8),
        ],
        _GlassIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Quick search (Ctrl+K)',
          onPressed: onSearchPressed,
        ),
        const SizedBox(width: 8),
        _AlertsNotificationMenu(
          activeAlerts: activeAlerts,
          alertCount: alertCount,
          onInspectAlert: onInspectAlert,
          onViewAllAlerts: onViewAllAlerts,
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(5, 4, 12, 4),
          decoration: BoxDecoration(
            color: NavShieldColors.cardSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: NavShieldColors.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      NavShieldColors.electricLime,
                      Color(0xFF7DD3FC),
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'OP',
                  style: NavShieldTypography.tabular(
                    size: 11,
                    weight: FontWeight.w700,
                    color: NavShieldColors.darkInk,
                  ),
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Cmdr. A. Rao',
                      style: NavShieldTypography.body(
                        size: 12,
                        weight: FontWeight.w600,
                        color: NavShieldColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Watch Officer',
                      style: NavShieldTypography.body(
                        size: 10,
                        color: NavShieldColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AlertsNotificationMenu extends StatelessWidget {
  const _AlertsNotificationMenu({
    required this.activeAlerts,
    required this.alertCount,
    this.onInspectAlert,
    this.onViewAllAlerts,
  });

  final List<SpoofingAlert> activeAlerts;
  final int alertCount;
  final ValueChanged<SpoofingAlert>? onInspectAlert;
  final VoidCallback? onViewAllAlerts;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Recent spoofing alerts',
      color: NavShieldColors.cardSurfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: NavShieldColors.cardBorder),
      ),
      offset: const Offset(0, 44),
      onSelected: (value) {
        if (value == '__ALL__') {
          onViewAllAlerts?.call();
        } else {
          final index = int.tryParse(value);
          if (index != null && index >= 0 && index < activeAlerts.length) {
            onInspectAlert?.call(activeAlerts[index]);
          }
        }
      },
      itemBuilder: (context) {
        if (activeAlerts.isEmpty) {
          return [
            PopupMenuItem<String>(
              value: '__ALL__',
              child: Text(
                'No active spoofing alerts',
                style: NavShieldTypography.body(
                  size: 12,
                  color: NavShieldColors.textSecondary,
                ),
              ),
            ),
          ];
        }

        final recent = activeAlerts.take(4).toList();
        return [
          for (var i = 0; i < recent.length; i++)
            PopupMenuItem<String>(
              value: '$i',
              child: SizedBox(
                width: 260,
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: recent[i].severity.toUpperCase() == 'CRITICAL'
                            ? NavShieldColors.neonCrimson
                            : NavShieldColors.amberWarning,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${recent[i].vesselId} • ${recent[i].severity}',
                            style: NavShieldTypography.tabular(
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Drift ${recent[i].driftMeters.toStringAsFixed(0)} m • ${recent[i].calculatedSpeedKnots.toStringAsFixed(0)} kt',
                            style: NavShieldTypography.tabular(
                              size: 11,
                              color: NavShieldColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: '__ALL__',
            child: Center(
              child: Text(
                'Open Full Alert Log ($alertCount)',
                style: NavShieldTypography.body(
                  size: 12,
                  weight: FontWeight.w700,
                  color: NavShieldColors.electricLime,
                ),
              ),
            ),
          ),
        ];
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: NavShieldColors.cardSurface,
              shape: BoxShape.circle,
              border: Border.all(color: NavShieldColors.cardBorder),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 18,
              color: NavShieldColors.textPrimary,
            ),
          ),
          if (alertCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: NavShieldColors.neonCrimson,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: NavShieldColors.backgroundTop,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '$alertCount',
                  style: NavShieldTypography.tabular(
                    size: 10,
                    weight: FontWeight.w700,
                    color: NavShieldColors.pureWhite,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: NavShieldColors.cardSurface,
        shape: const CircleBorder(
          side: BorderSide(color: NavShieldColors.cardBorder),
        ),
        child: InkWell(
          onTap: onPressed ?? () {},
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              icon,
              size: 18,
              color: NavShieldColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
