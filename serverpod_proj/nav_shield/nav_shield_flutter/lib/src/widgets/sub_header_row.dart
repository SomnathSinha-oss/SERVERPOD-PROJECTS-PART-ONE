// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';
import 'data_source_toggle_pill.dart';

/// Sub-header row displaying the section title, data source toggle pill,
/// search bar with Ctrl+K hint, and filter/analytics action icon buttons.
class SubHeaderRow extends StatelessWidget {
  const SubHeaderRow({
    super.key,
    required this.title,
    required this.searchController,
    required this.dataSourceMode,
    required this.onDataSourceChanged,
    required this.onFilterPressed,
    required this.onAnalyticsPressed,
    this.searchFocusNode,
    this.hasActiveFilter = false,
  });

  final String title;
  final TextEditingController searchController;
  final DataSourceMode dataSourceMode;
  final ValueChanged<DataSourceMode> onDataSourceChanged;
  final VoidCallback onFilterPressed;
  final VoidCallback onAnalyticsPressed;
  final FocusNode? searchFocusNode;
  final bool hasActiveFilter;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 980;

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: NavShieldTypography.display(
                      size: 26,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  _SubHeaderActionButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'Filter corridors',
                    showActiveDot: hasActiveFilter,
                    onPressed: onFilterPressed,
                  ),
                  const SizedBox(width: 8),
                  _SubHeaderActionButton(
                    icon: Icons.analytics_outlined,
                    tooltip: 'Signal analytics',
                    onPressed: onAnalyticsPressed,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataSourceTogglePill(
                  mode: dataSourceMode,
                  onModeChanged: onDataSourceChanged,
                ),
              ),
              const SizedBox(height: 12),
              _DarkGlassSearchField(
                controller: searchController,
                focusNode: searchFocusNode,
              ),
            ],
          );
        }

        return Row(
          children: [
            Text(
              title,
              style: NavShieldTypography.display(
                size: 28,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 18),
            Flexible(
              child: DataSourceTogglePill(
                mode: dataSourceMode,
                onModeChanged: onDataSourceChanged,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 280,
              child: _DarkGlassSearchField(
                controller: searchController,
                focusNode: searchFocusNode,
              ),
            ),
            const SizedBox(width: 10),
            _SubHeaderActionButton(
              icon: Icons.tune_rounded,
              tooltip: 'Filter corridors',
              showActiveDot: hasActiveFilter,
              onPressed: onFilterPressed,
            ),
            const SizedBox(width: 8),
            _SubHeaderActionButton(
              icon: Icons.analytics_outlined,
              tooltip: 'Signal analytics',
              onPressed: onAnalyticsPressed,
            ),
          ],
        );
      },
    );
  }
}

class _DarkGlassSearchField extends StatelessWidget {
  const _DarkGlassSearchField({
    required this.controller,
    this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: NavShieldColors.cardSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NavShieldColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 18,
            color: NavShieldColors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: NavShieldTypography.body(
                size: 13,
                color: NavShieldColors.textPrimary,
              ),
              cursorColor: NavShieldColors.electricLime,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search vessel ID, ICAO, corridor...',
                hintStyle: NavShieldTypography.body(
                  size: 13,
                  color: NavShieldColors.textMuted,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0x14FFFFFF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: NavShieldColors.cardBorder),
            ),
            child: Text(
              'Ctrl+K',
              style: NavShieldTypography.tabular(
                size: 11,
                weight: FontWeight.w600,
                color: NavShieldColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubHeaderActionButton extends StatelessWidget {
  const _SubHeaderActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showActiveDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool showActiveDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: NavShieldColors.cardSurface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: showActiveDot
                        ? NavShieldColors.electricLime.withValues(alpha: 0.6)
                        : NavShieldColors.cardBorder,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: showActiveDot
                      ? NavShieldColors.electricLime
                      : NavShieldColors.textPrimary,
                ),
              ),
            ),
          ),
          if (showActiveDot)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: NavShieldColors.electricLime,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NavShieldColors.backgroundTop,
                    width: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
