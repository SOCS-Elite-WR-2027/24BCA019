import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal_category.dart';
import '../providers/meal_provider.dart';
import '../services/meal_analytics_service.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stat_card.dart';

/// Interactive analytics dashboard powered by `fl_chart`.
///
/// Displays:
/// - Total meals per day (BarChart)
/// - Weekly meal frequency trend (LineChart)
/// - Meal category distribution (PieChart)
/// - Average Breakfast, Lunch, and Dinner times
/// - Most frequently consumed foods
/// - Pattern consistency score & simple actionable insights
class AnalyticsScreen extends StatefulWidget {
  final VoidCallback? onAddMeal;
  final VoidCallback? onOpenProfile;

  const AnalyticsScreen({
    super.key,
    this.onAddMeal,
    this.onOpenProfile,
  });

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final summary = provider.analyticsSummary;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Analytics'),
        actions: <Widget>[
          if (widget.onOpenProfile != null)
            IconButton(
              tooltip: 'Profile & Settings',
              icon: const Icon(Icons.person_outline_rounded),
              onPressed: widget.onOpenProfile,
            ),
        ],
      ),
      body: SafeArea(
        child: !provider.hasMeals
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  EmptyStateWidget(
                    icon: Icons.bar_chart_rounded,
                    title: 'No analytics data yet',
                    message:
                        'Record meals across a few days to visualize meal frequency, category balance, average meal times, and consistency.',
                    primaryActionLabel: 'Add First Meal',
                    onPrimaryAction: widget.onAddMeal,
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                children: <Widget>[
                  // Consistency score hero card
                  _ConsistencyCard(score: summary.consistencyScore, summary: summary),
                  const SizedBox(height: 14),

                  // Quick metrics grid
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StatCard(
                          label: 'Total Meals',
                          value: '${summary.totalMeals}',
                          subtitle: '${summary.activeDays} days tracked',
                          icon: Icons.restaurant_rounded,
                          color: AppTheme.primaryEmerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Avg per Day',
                          value: summary.averageMealsPerDay.toStringAsFixed(1),
                          subtitle: 'meals / active day',
                          icon: Icons.speed_rounded,
                          color: AppTheme.accentAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Average Breakfast / Lunch / Dinner times
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Average Meal Times', style: textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _AvgTimeChip(
                                category: MealCategory.breakfast,
                                formattedTime:
                                    DateTimeUtils.formatMinutesSinceMidnight(
                                  summary.avgBreakfastMinutes,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AvgTimeChip(
                                category: MealCategory.lunch,
                                formattedTime:
                                    DateTimeUtils.formatMinutesSinceMidnight(
                                  summary.avgLunchMinutes,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AvgTimeChip(
                                category: MealCategory.dinner,
                                formattedTime:
                                    DateTimeUtils.formatMinutesSinceMidnight(
                                  summary.avgDinnerMinutes,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // BarChart: Total meals per day (last 7 days)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Total Meals per Day',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Last 7 days · Tap bars for details',
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 200,
                          child: _DailyMealsBarChart(
                            dailyCounts: summary.dailyCountsLast7Days,
                            primaryColor: colorScheme.primary,
                            mutedColor: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // PieChart: Category distribution
                  _CategoryDistributionCard(
                    categoryCounts: summary.categoryCounts,
                    totalMeals: summary.totalMeals,
                    touchedIndex: _touchedPieIndex,
                    onTouchChanged: (idx) =>
                        setState(() => _touchedPieIndex = idx),
                  ),
                  const SizedBox(height: 16),

                  // LineChart: 14-day meal frequency trend
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Weekly Meal Frequency Trend',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Rolling 14-day logging rhythm',
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 185,
                          child: _FrequencyLineChart(
                            points: summary.dailyCountsLast14Days,
                            primaryColor: colorScheme.primary,
                            mutedColor: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Most frequently consumed foods
                  if (summary.topFoods.isNotEmpty) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.cardDecoration(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Most Frequent Foods',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          ...summary.topFoods.map((food) {
                            final maxCount = summary.topFoods.first.count;
                            final ratio = maxCount == 0
                                ? 0.0
                                : (food.count / maxCount).clamp(0.0, 1.0);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        food.primaryCategory.icon,
                                        size: 16,
                                        color: food.primaryCategory.color,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          food.foodName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${food.count}×',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: food.primaryCategory.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 6,
                                      backgroundColor:
                                          ColorUtils.withAlphaFactor(
                                        food.primaryCategory.color,
                                        0.12,
                                      ),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        food.primaryCategory.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Simple insights card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              color: colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text('Habit Insights', style: textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...summary.insights.map(
                          (insight) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    insight,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  final double score;
  final MealAnalyticsSummary summary;

  const _ConsistencyCard({
    required this.score,
    required this.summary,
  });

  String _labelForScore(double value) {
    if (value >= 80) return 'Highly Consistent';
    if (value >= 60) return 'Steady Routine';
    if (value >= 40) return 'Building Habit';
    return 'Just Getting Started';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final clamped = score.clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            colorScheme.primary,
            const Color(0xFF12B886),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CircularProgressIndicator(
                  value: clamped / 100.0,
                  strokeWidth: 7,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                Text(
                  '${clamped.round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Meal Pattern Consistency',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _labelForScore(clamped),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Based on logging frequency, core meal coverage, and timing regularity.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvgTimeChip extends StatelessWidget {
  final MealCategory category;
  final String formattedTime;

  const _AvgTimeChip({
    required this.category,
    required this.formattedTime,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? ColorUtils.withAlphaFactor(category.color, 0.16)
            : category.softColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ColorUtils.withAlphaFactor(category.color, 0.25),
        ),
      ),
      child: Column(
        children: <Widget>[
          Icon(category.icon, size: 20, color: category.color),
          const SizedBox(height: 6),
          Text(
            formattedTime,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: category.color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            category.shortLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _DailyMealsBarChart extends StatelessWidget {
  final List<MapEntry<DateTime, int>> dailyCounts;
  final Color primaryColor;
  final Color mutedColor;

  const _DailyMealsBarChart({
    required this.dailyCounts,
    required this.primaryColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    final maxY = dailyCounts
            .fold<int>(4, (prev, e) => e.value > prev ? e.value : prev)
            .toDouble() +
        1.0;

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) => FlLine(
            color: ColorUtils.withAlphaFactor(mutedColor, 0.16),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppTheme.inkDark,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final day = dailyCounts[groupIndex].key;
              return BarTooltipItem(
                '${DateTimeUtils.formatShortDate(day)}\n${rod.toY.round()} meals',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value % 1 != 0) return const SizedBox.shrink();
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    value.toInt().toString(),
                    style: TextStyle(fontSize: 10.5, color: mutedColor),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= dailyCounts.length) {
                  return const SizedBox.shrink();
                }
                final day = dailyCounts[idx].key;
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    DateTimeUtils.formatShortWeekday(day),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: DateTimeUtils.isSameDay(day, DateTimeUtils.today)
                          ? primaryColor
                          : mutedColor,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(dailyCounts.length, (i) {
          final count = dailyCounts[i].value.toDouble();
          final isToday = DateTimeUtils.isSameDay(
            dailyCounts[i].key,
            DateTimeUtils.today,
          );
          return BarChartGroupData(
            x: i,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: count,
                width: 20,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(7),
                ),
                color: isToday
                    ? primaryColor
                    : ColorUtils.withAlphaFactor(primaryColor, 0.58),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _FrequencyLineChart extends StatelessWidget {
  final List<MapEntry<DateTime, int>> points;
  final Color primaryColor;
  final Color mutedColor;

  const _FrequencyLineChart({
    required this.points,
    required this.primaryColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    final maxY = points
            .fold<int>(4, (prev, e) => e.value > prev ? e.value : prev)
            .toDouble() +
        1.0;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) => FlLine(
            color: ColorUtils.withAlphaFactor(mutedColor, 0.16),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppTheme.inkDark,
            getTooltipItems: (spots) => spots.map((spot) {
              final idx = spot.x.toInt();
              final date = (idx >= 0 && idx < points.length)
                  ? DateTimeUtils.formatShortDate(points[idx].key)
                  : '';
              return LineTooltipItem(
                '$date\n${spot.y.round()} meals',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              );
            }).toList(),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value % 1 != 0) return const SizedBox.shrink();
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    value.toInt().toString(),
                    style: TextStyle(fontSize: 10.5, color: mutedColor),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 3,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    DateTimeUtils.formatShortDate(points[idx].key),
                    style: TextStyle(fontSize: 10, color: mutedColor),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            isCurved: true,
            preventCurveOverShooting: true,
            color: primaryColor,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 3.5,
                color: primaryColor,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: ColorUtils.withAlphaFactor(primaryColor, 0.14),
            ),
            spots: List<FlSpot>.generate(
              points.length,
              (i) => FlSpot(i.toDouble(), points[i].value.toDouble()),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDistributionCard extends StatelessWidget {
  final Map<MealCategory, int> categoryCounts;
  final int totalMeals;
  final int touchedIndex;
  final ValueChanged<int> onTouchChanged;

  const _CategoryDistributionCard({
    required this.categoryCounts,
    required this.totalMeals,
    required this.touchedIndex,
    required this.onTouchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final activeEntries = categoryCounts.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Meal Category Distribution',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 190,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 42,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      onTouchChanged(-1);
                      return;
                    }
                    onTouchChanged(
                      response.touchedSection!.touchedSectionIndex,
                    );
                  },
                ),
                sections: List<PieChartSectionData>.generate(
                  activeEntries.length,
                  (i) {
                    final entry = activeEntries[i];
                    final isTouched = i == touchedIndex;
                    final pct = totalMeals == 0
                        ? 0
                        : ((entry.value / totalMeals) * 100).round();
                    return PieChartSectionData(
                      color: entry.key.color,
                      value: entry.value.toDouble(),
                      radius: isTouched ? 54 : 46,
                      title: pct >= 9 ? '$pct%' : '',
                      titleStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: activeEntries.map((entry) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: entry.key.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${entry.key.shortLabel} (${entry.value})',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
