import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/meal_provider.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/day_pattern_card.dart';
import '../widgets/empty_state_widget.dart';
import 'add_meal_screen.dart';
import 'meal_sequence_screen.dart';

enum PatternRangeFilter {
  today,
  yesterday,
  last3Days,
  last7Days,
  last30Days,
  custom,
}

extension PatternRangeFilterX on PatternRangeFilter {
  String get label {
    switch (this) {
      case PatternRangeFilter.today:
        return 'Today';
      case PatternRangeFilter.yesterday:
        return 'Yesterday';
      case PatternRangeFilter.last3Days:
        return 'Last 3 Days';
      case PatternRangeFilter.last7Days:
        return 'Last 7 Days';
      case PatternRangeFilter.last30Days:
        return 'Last 30 Days';
      case PatternRangeFilter.custom:
        return 'Custom Range';
    }
  }
}

/// Multi-Day Pattern Viewer comparing meal sequences, missing categories,
/// repeated foods, and timing changes across selectable date ranges.
class PatternViewerScreen extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const PatternViewerScreen({super.key, this.onOpenProfile});

  @override
  State<PatternViewerScreen> createState() => _PatternViewerScreenState();
}

class _PatternViewerScreenState extends State<PatternViewerScreen> {
  PatternRangeFilter _selectedFilter = PatternRangeFilter.last7Days;
  DateTimeRange? _customRange;
  bool _showSequenceEmbed = false;

  List<DateTime> _resolveDays() {
    final today = DateTimeUtils.today;
    switch (_selectedFilter) {
      case PatternRangeFilter.today:
        return <DateTime>[today];
      case PatternRangeFilter.yesterday:
        return <DateTime>[today.subtract(const Duration(days: 1))];
      case PatternRangeFilter.last3Days:
        return DateTimeUtils.daysInRange(
          today.subtract(const Duration(days: 2)),
          today,
        );
      case PatternRangeFilter.last7Days:
        return DateTimeUtils.daysInRange(
          today.subtract(const Duration(days: 6)),
          today,
        );
      case PatternRangeFilter.last30Days:
        return DateTimeUtils.daysInRange(
          today.subtract(const Duration(days: 29)),
          today,
        );
      case PatternRangeFilter.custom:
        if (_customRange != null) {
          return DateTimeUtils.daysInRange(
            _customRange!.start,
            _customRange!.end,
          );
        }
        return DateTimeUtils.daysInRange(
          today.subtract(const Duration(days: 6)),
          today,
        );
    }
  }

  Future<void> _selectCustomRange() async {
    final today = DateTimeUtils.today;
    final initial = _customRange ??
        DateTimeRange(
          start: today.subtract(const Duration(days: 6)),
          end: today,
        );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: today.add(const Duration(days: 30)),
      initialDateRange: initial,
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _selectedFilter = PatternRangeFilter.custom;
      });
    }
  }

  Future<void> _openTimelineForDate(DateTime date) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MealSequenceScreen(initialDate: date),
      ),
    );
  }

  Future<void> _openAddMeal({Meal? meal, DateTime? date}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddMealScreen(existingMeal: meal, initialDate: date),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final days = _resolveDays();
    final analyses = provider.patternAnalysesForDays(days, newestFirst: true);
    final totalMealsInRange =
        analyses.fold<int>(0, (sum, item) => sum + item.meals.length);
    final activeDays = analyses.where((item) => item.hasMeals).length;
    final daysWithMissing =
        analyses.where((item) => item.hasMeals && item.hasMissingCore).length;
    final daysWithShift =
        analyses.where((item) => item.hasMeals && item.hasNotableShift).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Patterns'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Open Sequence Viewer',
            icon: const Icon(Icons.timeline_rounded),
            onPressed: () => _openTimelineForDate(DateTimeUtils.today),
          ),
          if (widget.onOpenProfile != null)
            IconButton(
              tooltip: 'Profile & Settings',
              icon: const Icon(Icons.person_outline_rounded),
              onPressed: widget.onOpenProfile,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Top segmented switch: Multi-Day Patterns vs Sequence Timeline
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: AppTheme.cardDecoration(
                  context,
                  radius: 14,
                  elevated: false,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _TopSwitchTile(
                        icon: Icons.compare_arrows_rounded,
                        label: 'Multi-Day Compare',
                        selected: !_showSequenceEmbed,
                        onTap: () => setState(() => _showSequenceEmbed = false),
                      ),
                    ),
                    Expanded(
                      child: _TopSwitchTile(
                        icon: Icons.timeline_rounded,
                        label: 'Sequence Viewer',
                        selected: _showSequenceEmbed,
                        onTap: () => setState(() => _showSequenceEmbed = true),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_showSequenceEmbed)
              const Expanded(
                child: MealSequenceScreen(showAppBar: false),
              )
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: <Widget>[
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: PatternRangeFilter.values.map((filter) {
                          final selected = filter == _selectedFilter;
                          final label = filter == PatternRangeFilter.custom &&
                                  _customRange != null
                              ? '${DateTimeUtils.formatShortDate(_customRange!.start)} – ${DateTimeUtils.formatShortDate(_customRange!.end)}'
                              : filter.label;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              selectedColor: colorScheme.primary,
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : colorScheme.onSurface,
                              ),
                              onSelected: (_) {
                                if (filter == PatternRangeFilter.custom) {
                                  _selectCustomRange();
                                } else {
                                  setState(() => _selectedFilter = filter);
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Summary snapshot banner
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            colorScheme.primary,
                            ColorUtils.withAlphaFactor(
                              colorScheme.primary,
                              0.82,
                            ),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Routine Snapshot · ${_selectedFilter.label}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              _SnapshotMetric(
                                value: '$totalMealsInRange',
                                label: 'Meals',
                              ),
                              _SnapshotMetric(
                                value: '$activeDays/${days.length}',
                                label: 'Active days',
                              ),
                              _SnapshotMetric(
                                value: '$daysWithMissing',
                                label: 'Missed core',
                              ),
                              _SnapshotMetric(
                                value: '$daysWithShift',
                                label: 'Time shifts',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (!provider.hasMeals)
                      EmptyStateWidget(
                        icon: Icons.pattern_rounded,
                        title: 'No meal patterns yet',
                        message:
                            'Log meals across a few days to compare meal orders, detect missed meals, and see timing shifts.',
                        primaryActionLabel: 'Add First Meal',
                        onPrimaryAction: () => _openAddMeal(),
                      )
                    else ...<Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            'Daily Comparison Cards',
                            style: textTheme.titleMedium,
                          ),
                          const Spacer(),
                          Text(
                            'Tap timeline icon for detail',
                            style: textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...analyses.map(
                        (analysis) => DayPatternCard(
                          analysis: analysis,
                          onOpenDayTimeline: () =>
                              _openTimelineForDate(analysis.date),
                          onMealTap: (meal) => _openAddMeal(meal: meal),
                          onAddMealForDay: () =>
                              _openAddMeal(date: analysis.date),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopSwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopSwitchTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? ColorUtils.withAlphaFactor(colorScheme.primary, 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SnapshotMetric extends StatelessWidget {
  final String value;
  final String label;

  const _SnapshotMetric({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
