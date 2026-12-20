import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:recall_pod_client/recall_pod_client.dart';

import '../client.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../utils/error_utils.dart';

/// Analytics & Streak screen displaying KPI metrics and a 7-day daily review
/// bar chart rendered via `fl_chart`.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    super.key,
    this.onStreakLoaded,
  });

  final ValueChanged<UserStreak>? onStreakLoaded;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  StudyAnalytics? _analytics;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final analytics = await client.study.getAnalytics();
      if (!mounted) return;
      widget.onStreakLoaded?.call(analytics.streak);
      setState(() {
        _analytics = analytics;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = formatRecallError(error);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Study Analytics & Streaks',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Track daily consistency and 7-day recall volume.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh analytics',
                    onPressed: _isLoading ? null : _loadAnalytics,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(child: _buildBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: AppRadius.xlAll,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 38,
                color: AppColors.ratingAgain,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Failed to load analytics',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _loadAnalytics,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final analytics = _analytics!;
    final streak = analytics.streak;
    final entries = analytics.dailyReviewCounts.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final lastSevenTotal = entries.fold<int>(0, (sum, e) => sum + e.value);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;
              final cards = [
                _KpiCard(
                  label: 'Current Streak',
                  value: '${streak.currentStreak}',
                  unit: streak.currentStreak == 1 ? 'day' : 'days',
                  subtitle: streak.lastStudyDate != null
                      ? 'Last studied ${formatShortDate(streak.lastStudyDate!)}'
                      : 'Complete a review to start',
                  icon: Icons.local_fire_department_rounded,
                  accentColor: AppColors.ratingHard,
                  accentBg: AppColors.ratingHardBg,
                ),
                _KpiCard(
                  label: 'Longest Streak',
                  value: '${streak.longestStreak}',
                  unit: streak.longestStreak == 1 ? 'day' : 'days',
                  subtitle: 'Personal best consistency',
                  icon: Icons.emoji_events_rounded,
                  accentColor: AppColors.ratingEasy,
                  accentBg: AppColors.ratingEasyBg,
                ),
                _KpiCard(
                  label: 'Total Reviews',
                  value: '${streak.totalReviews}',
                  unit: 'cards',
                  subtitle: '$lastSevenTotal in the last 7 days',
                  icon: Icons.bolt_rounded,
                  accentColor: AppColors.ratingGood,
                  accentBg: AppColors.ratingGoodBg,
                ),
              ];

              if (isWide) {
                return Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      Expanded(child: cards[i]),
                      if (i < cards.length - 1)
                        const SizedBox(width: AppSpacing.lg),
                    ],
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    cards[i],
                    if (i < cards.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          _SevenDayBarChartCard(entries: entries),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.accentBg,
  });

  final String label;
  final String value;
  final String unit;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color accentBg;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(icon, size: 22, color: accentColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(label, style: textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTypography.mono(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                unit,
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SevenDayBarChartCard extends StatelessWidget {
  const _SevenDayBarChartCard({required this.entries});

  final List<MapEntry<String, int>> entries;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final peakCount = entries.fold<int>(
      0,
      (maxVal, entry) => math.max(maxVal, entry.value),
    );
    final maxY = math.max(5, ((peakCount / 5).ceil() * 5)).toDouble();
    final interval = math.max(1, (maxY / 5).ceil()).toDouble();

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7-Day Review Activity',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Daily completed card reviews (UTC)',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: AppRadius.pillAll,
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  'Peak: $peakCount',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.primaryBright,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            height: 300,
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      'No review data available yet.',
                      style: textTheme.bodyMedium,
                    ),
                  )
                : BarChart(
                    BarChartData(
                      maxY: maxY,
                      minY: 0,
                      alignment: BarChartAlignment.spaceAround,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: interval,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: AppColors.divider,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          bottom: BorderSide(color: AppColors.cardBorder),
                          left: BorderSide(color: AppColors.cardBorder),
                        ),
                      ),
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => AppColors.surfaceHighest,
                          tooltipBorder: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                          tooltipBorderRadius: AppRadius.smAll,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final entry = entries[group.x];
                            final count = entry.value;
                            return BarTooltipItem(
                              '${entry.key}\n',
                              textTheme.bodySmall!.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      '$count ${count == 1 ? 'review' : 'reviews'}',
                                  style: AppTypography.mono(
                                    fontSize: 13,
                                    color: AppColors.primaryBright,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 38,
                            interval: interval,
                            getTitlesWidget: (value, meta) {
                              if (value % 1 != 0) {
                                return const SizedBox.shrink();
                              }
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  '${value.toInt()}',
                                  style: AppTypography.mono(
                                    fontSize: 11,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 34,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= entries.length) {
                                return const SizedBox.shrink();
                              }
                              final isToday = idx == entries.length - 1;
                              return SideTitleWidget(
                                meta: meta,
                                space: 8,
                                child: Text(
                                  formatChartDayLabel(
                                    entries[idx].key,
                                    isLast: isToday,
                                  ),
                                  style: AppTypography.mono(
                                    fontSize: 11,
                                    color: isToday
                                        ? AppColors.primaryBright
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < entries.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: entries[i].value.toDouble(),
                                width: 28,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppRadius.sm),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: i == entries.length - 1
                                      ? const [
                                          AppColors.primary,
                                          AppColors.ratingEasy,
                                        ]
                                      : const [
                                          AppColors.primary,
                                          AppColors.primaryBright,
                                        ],
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: maxY,
                                  color: AppColors.surfaceElevated,
                                ),
                              ),
                            ],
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
