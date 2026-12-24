import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/meal_provider.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/horizontal_meal_flow.dart';
import '../widgets/meal_sequence_timeline.dart';
import 'add_meal_screen.dart';

enum _SequenceViewMode { vertical, horizontal }

/// Dedicated Meal Sequence Viewer showcasing:
/// 1. Vertical chronological timeline for an individual selected day
/// 2. Horizontal multi-day meal flow comparing sequences side by side
class MealSequenceScreen extends StatefulWidget {
  final DateTime? initialDate;
  final bool showAppBar;

  const MealSequenceScreen({
    super.key,
    this.initialDate,
    this.showAppBar = true,
  });

  @override
  State<MealSequenceScreen> createState() => _MealSequenceScreenState();
}

class _MealSequenceScreenState extends State<MealSequenceScreen> {
  late DateTime _selectedDate;
  _SequenceViewMode _viewMode = _SequenceViewMode.vertical;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate != null
        ? DateTimeUtils.dateOnly(widget.initialDate!)
        : DateTimeUtils.today;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = DateTimeUtils.dateOnly(picked));
    }
  }

  Future<void> _openAddMeal({DateTime? date, Meal? meal}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddMealScreen(
          existingMeal: meal,
          initialDate: date ?? _selectedDate,
        ),
      ),
    );
  }

  Future<void> _confirmDeleteMeal(Meal meal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal?'),
        content: Text('Delete "${meal.foodName}" from your sequence?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<MealProvider>().deleteMeal(meal.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // 7-day rolling strip ending today (plus selectedDate if older)
    final today = DateTimeUtils.today;
    final stripDays = DateTimeUtils.daysInRange(
      today.subtract(const Duration(days: 6)),
      today,
    );
    final dayMeals = provider.mealsForDate(_selectedDate);
    final multiDayList = List<DateTime>.from(stripDays.reversed);

    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: <Widget>[
        // Mode switcher (Vertical vs Horizontal Multi-Day)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: AppTheme.cardDecoration(context, radius: 14, elevated: false),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _ModeTabButton(
                  icon: Icons.view_agenda_outlined,
                  label: 'Daily Timeline',
                  selected: _viewMode == _SequenceViewMode.vertical,
                  onTap: () =>
                      setState(() => _viewMode = _SequenceViewMode.vertical),
                ),
              ),
              Expanded(
                child: _ModeTabButton(
                  icon: Icons.view_stream_outlined,
                  label: 'Multi-Day Flow',
                  selected: _viewMode == _SequenceViewMode.horizontal,
                  onTap: () =>
                      setState(() => _viewMode = _SequenceViewMode.horizontal),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_viewMode == _SequenceViewMode.vertical) ...<Widget>[
          // Date strip + calendar picker button
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  DateTimeUtils.formatFullDate(_selectedDate),
                  style: textTheme.titleMedium,
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_rounded, size: 17),
                label: const Text('Pick'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: stripDays.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final day = stripDays[index];
                final isSelected = DateTimeUtils.isSameDay(day, _selectedDate);
                final count = provider.mealsForDate(day).length;
                return InkWell(
                  onTap: () => setState(() => _selectedDate = day),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 54,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          DateTimeUtils.formatShortWeekday(day),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: count == 0
                                ? Colors.transparent
                                : (isSelected
                                    ? Colors.white
                                    : colorScheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Compact horizontal sequence banner for selected day
          if (dayMeals.isNotEmpty) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.alt_route_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${DateTimeUtils.formatFriendlyDay(_selectedDate)} Flow',
                        style: textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        '${dayMeals.length} ${dayMeals.length == 1 ? 'entry' : 'entries'}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  HorizontalMealFlow(
                    meals: dayMeals,
                    compact: true,
                    onMealTap: (meal) => _openAddMeal(meal: meal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Chronological Timeline', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            MealSequenceTimeline(
              meals: dayMeals,
              onMealTap: (meal) => _openAddMeal(meal: meal),
              onDeleteMeal: _confirmDeleteMeal,
            ),
          ] else
            EmptyStateWidget(
              icon: Icons.timeline_rounded,
              title: 'No sequence for ${DateTimeUtils.formatFriendlyDay(_selectedDate)}',
              message:
                  'Record your first meal on ${DateTimeUtils.formatMediumDate(_selectedDate)} to build its visual timeline.',
              primaryActionLabel: 'Add Meal',
              onPrimaryAction: () => _openAddMeal(date: _selectedDate),
            ),
        ] else ...<Widget>[
          // Multi-day horizontal flow comparison
          Text(
            'Scrollable 7-Day Meal Sequences',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Swipe any row sideways to inspect meal order, categories, and timing gaps.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          ...multiDayList.map((day) {
            final meals = provider.mealsForDate(day);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        DateTimeUtils.formatWeekday(day).toUpperCase(),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateTimeUtils.formatShortDate(day),
                        style: textTheme.labelSmall,
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _selectedDate = day;
                            _viewMode = _SequenceViewMode.vertical;
                          });
                        },
                        child: Text(
                          'Vertical →',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  HorizontalMealFlow(
                    meals: meals,
                    onMealTap: (meal) => _openAddMeal(meal: meal),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Sequence Viewer'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Add meal for this date',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _openAddMeal(date: _selectedDate),
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTabButton({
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
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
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
                size: 17,
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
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
