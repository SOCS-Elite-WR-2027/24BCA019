import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/meal_provider.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/meal_card.dart';
import 'add_meal_screen.dart';
import 'meal_sequence_screen.dart';

/// Monthly Calendar screen highlighting dates containing meal records and
/// showing chronologically sorted history for any selected date.
class CalendarScreen extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const CalendarScreen({super.key, this.onOpenProfile});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final today = DateTimeUtils.today;
    _visibleMonth = DateTime(today.year, today.month, 1);
    _selectedDate = today;
  }

  void _previousMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1);
    });
  }

  void _jumpToToday() {
    final today = DateTimeUtils.today;
    setState(() {
      _visibleMonth = DateTime(today.year, today.month, 1);
      _selectedDate = today;
    });
  }

  Future<void> _openAddMeal({Meal? meal}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddMealScreen(
          existingMeal: meal,
          initialDate: _selectedDate,
        ),
      ),
    );
  }

  Future<void> _openTimeline() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MealSequenceScreen(initialDate: _selectedDate),
      ),
    );
  }

  Future<void> _confirmDeleteMeal(Meal meal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal?'),
        content: Text('Delete "${meal.foodName}" permanently?'),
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
    if (confirmed == true && mounted) {
      await context.read<MealProvider>().deleteMeal(meal.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final countsByDate = provider.mealCountsByDate;
    final selectedMeals = provider.mealsForDate(_selectedDate);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    // Monday-first grid offset (0 = Mon ... 6 = Sun)
    final leadingBlanks = (_visibleMonth.weekday - 1) % 7;
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    int mealsThisMonth = 0;
    int activeDaysThisMonth = 0;
    for (int d = 1; d <= daysInMonth; d++) {
      final key = DateTimeUtils.toDateKey(
        DateTime(_visibleMonth.year, _visibleMonth.month, d),
      );
      final c = countsByDate[key] ?? 0;
      if (c > 0) {
        mealsThisMonth += c;
        activeDaysThisMonth++;
      }
    }

    const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Calendar'),
        actions: <Widget>[
          TextButton(
            onPressed: _jumpToToday,
            child: const Text('Today'),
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            // Monthly calendar card
            Container(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              decoration: AppTheme.cardDecoration(context),
              child: Column(
                children: <Widget>[
                  // Month navigation header
                  Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: 'Previous month',
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: _previousMonth,
                      ),
                      Expanded(
                        child: Column(
                          children: <Widget>[
                            Text(
                              DateTimeUtils.formatMonthYear(_visibleMonth),
                              style: textTheme.titleLarge,
                            ),
                            Text(
                              '$mealsThisMonth meals across $activeDaysThisMonth days',
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: _nextMonth,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Weekday labels
                  Row(
                    children: weekdays
                        .map(
                          (day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),

                  // Month grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: rowCount * 7,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 4,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (context, index) {
                      final dayNumber = index - leadingBlanks + 1;
                      if (dayNumber < 1 || dayNumber > daysInMonth) {
                        return const SizedBox.shrink();
                      }

                      final date = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month,
                        dayNumber,
                      );
                      final key = DateTimeUtils.toDateKey(date);
                      final mealCount = countsByDate[key] ?? 0;
                      final hasMeals = mealCount > 0;
                      final isSelected =
                          DateTimeUtils.isSameDay(date, _selectedDate);
                      final isToday =
                          DateTimeUtils.isSameDay(date, DateTimeUtils.today);

                      return InkWell(
                        onTap: () => setState(() => _selectedDate = date),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primary
                                : hasMeals
                                    ? ColorUtils.withAlphaFactor(
                                        colorScheme.primary,
                                        0.10,
                                      )
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: isToday && !isSelected
                                ? Border.all(
                                    color: colorScheme.primary,
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSelected || isToday || hasMeals
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 3),
                              if (hasMeals)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List<Widget>.generate(
                                    mealCount.clamp(1, 3),
                                    (_) => Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1.2,
                                      ),
                                      width: 4.5,
                                      height: 4.5,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? Colors.white
                                            : colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(height: 4.5),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Selected day header & actions
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        DateTimeUtils.formatFriendlyDay(_selectedDate),
                        style: textTheme.titleLarge,
                      ),
                      Text(
                        '${DateTimeUtils.formatFullDate(_selectedDate)} · ${selectedMeals.length} ${selectedMeals.length == 1 ? 'meal' : 'meals'}',
                        style: textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                if (selectedMeals.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: _openTimeline,
                    icon: const Icon(Icons.timeline_rounded, size: 17),
                    label: const Text('Flow'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Add meal for selected date',
                  onPressed: () => _openAddMeal(),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (selectedMeals.isEmpty)
              EmptyStateWidget(
                icon: Icons.event_note_rounded,
                title: 'No meals logged on this date',
                message:
                    'Tap below to record a meal for ${DateTimeUtils.formatMediumDate(_selectedDate)}.',
                primaryActionLabel: 'Add Meal',
                onPrimaryAction: () => _openAddMeal(),
              )
            else
              ...selectedMeals.map(
                (meal) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MealCard(
                    meal: meal,
                    onEdit: () => _openAddMeal(meal: meal),
                    onDelete: () => _confirmDeleteMeal(meal),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
