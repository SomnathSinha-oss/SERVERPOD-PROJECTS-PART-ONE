// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:recall_pod_client/recall_pod_client.dart';

import 'client.dart';
import 'screens/analytics_screen.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const RecallPodApp());
}

/// Root application widget for RecallPod.
class RecallPodApp extends StatelessWidget {
  const RecallPodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RecallPod',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const RecallPodShell(),
    );
  }
}

/// Responsive desktop/web shell with a persistent navigation rail (Decks,
/// Analytics) and a top header displaying the live daily streak badge.
class RecallPodShell extends StatefulWidget {
  const RecallPodShell({super.key});

  @override
  State<RecallPodShell> createState() => _RecallPodShellState();
}

class _RecallPodShellState extends State<RecallPodShell> {
  int _selectedIndex = 0;
  UserStreak? _streak;

  @override
  void initState() {
    super.initState();
    _refreshStreak();
  }

  Future<void> _refreshStreak() async {
    try {
      final analytics = await client.study.getAnalytics();
      if (!mounted) return;
      setState(() => _streak = analytics.streak);
    } catch (_) {
      // Keep shell responsive even if initial analytics fetch fails.
    }
  }

  void _handleStreakUpdated(UserStreak streak) {
    if (!mounted) return;
    setState(() => _streak = streak);
  }

  @override
  Widget build(BuildContext context) {
    final activeTitle = _selectedIndex == 0 ? 'Decks' : 'Analytics';

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 720;

        return Scaffold(
          bottomNavigationBar: useRail
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  backgroundColor: AppColors.surface,
                  indicatorColor: AppColors.primaryMuted,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                    _refreshStreak();
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.layers_outlined),
                      selectedIcon: Icon(Icons.layers_rounded),
                      label: 'Decks',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bar_chart_outlined),
                      selectedIcon: Icon(Icons.bar_chart_rounded),
                      label: 'Analytics',
                    ),
                  ],
                ),
          body: Row(
            children: [
              if (useRail) _buildNavigationRail(context),
              if (useRail) const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: [
                    _TopHeaderBar(
                      sectionTitle: activeTitle,
                      streak: _streak,
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: _selectedIndex == 0
                          ? DashboardScreen(
                              onStreakUpdated: _handleStreakUpdated,
                              onRefreshStreakRequested: _refreshStreak,
                            )
                          : AnalyticsScreen(
                              onStreakLoaded: _handleStreakUpdated,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavigationRail(BuildContext context) {
    return NavigationRail(
      selectedIndex: _selectedIndex,
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryMuted,
      extended: true,
      minExtendedWidth: 210,
      selectedIconTheme: const IconThemeData(color: AppColors.primaryBright),
      unselectedIconTheme: const IconThemeData(color: AppColors.textTertiary),
      selectedLabelTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppColors.textPrimary,
      ),
      unselectedLabelTextStyle: Theme.of(context).textTheme.labelLarge
          ?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
        _refreshStreak();
      },
      leading: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.ratingEasy],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.mdAll,
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: AppColors.onPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              'RecallPod',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.layers_outlined),
          selectedIcon: Icon(Icons.layers_rounded),
          label: Text('Decks'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: Text('Analytics'),
        ),
      ],
    );
  }
}

class _TopHeaderBar extends StatelessWidget {
  const _TopHeaderBar({
    required this.sectionTitle,
    required this.streak,
  });

  final String sectionTitle;
  final UserStreak? streak;

  @override
  Widget build(BuildContext context) {
    final currentStreak = streak?.currentStreak ?? 0;
    final hasActiveStreak = currentStreak > 0;

    return Container(
      height: 64,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        children: [
          Text(
            sectionTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Spacer(),
          Tooltip(
            message: streak?.lastStudyDate != null
                ? 'Longest streak: ${streak!.longestStreak}d · Total reviews: ${streak!.totalReviews}'
                : 'Complete a card review to begin your daily streak',
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: hasActiveStreak
                    ? AppColors.ratingHardBg
                    : AppColors.surfaceElevated,
                borderRadius: AppRadius.pillAll,
                border: Border.all(
                  color: hasActiveStreak
                      ? AppColors.ratingHard.withValues(alpha: 0.45)
                      : AppColors.cardBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 18,
                    color: hasActiveStreak
                        ? AppColors.ratingHard
                        : AppColors.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '$currentStreak ${currentStreak == 1 ? 'day' : 'days'} streak',
                    style: AppTypography.mono(
                      fontSize: 12,
                      color: hasActiveStreak
                          ? AppColors.ratingHard
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
