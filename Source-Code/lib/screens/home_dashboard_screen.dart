import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/meal_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/app_logo.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/horizontal_meal_flow.dart';
import '../widgets/meal_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/weekly_activity_strip.dart';
import 'add_meal_screen.dart';
import 'meal_sequence_screen.dart';

/// Home Dashboard summarizing today's meal progress, sequence preview,
/// weekly activity, and recent meal history.
class HomeDashboardScreen extends StatefulWidget {
  final VoidCallback onNavigateToAddMeal;
  final VoidCallback onNavigateToPatterns;
  final VoidCallback onNavigateToAnalytics;
  final VoidCallback onOpenProfile;

  const HomeDashboardScreen({
    super.key,
    required this.onNavigateToAddMeal,
    required this.onNavigateToPatterns,
    required this.onNavigateToAnalytics,
    required this.onOpenProfile,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditMeal(BuildContext context, Meal meal) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddMealScreen(existingMeal: meal),
      ),
    );
  }

  Future<void> _openDaySequence(BuildContext context, DateTime date) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MealSequenceScreen(initialDate: date),
      ),
    );
  }

  Future<void> _confirmDeleteMeal(BuildContext context, Meal meal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal?'),
        content: Text('Remove "${meal.foodName}" permanently?'),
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
    if (confirm == true && context.mounted) {
      await context.read<MealProvider>().deleteMeal(meal.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mealProvider = context.watch<MealProvider>();
    final settings = context.watch<SettingsProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final now = DateTime.now();
    final todayMeals = mealProvider.todayMeals;
    final filteredMeals = _searchQuery.trim().isEmpty
        ? mealProvider.recentMeals(limit: 5)
        : mealProvider.searchMeals(_searchQuery);
    final weeklyActivity = mealProvider.weeklyActivity;
    final summary = mealProvider.analyticsSummary;
    final goal = settings.dailyMealGoal;
    final progress = goal == 0 ? 0.0 : (todayMeals.length / goal).clamp(0.0, 1.0);
    final initials = settings.userName.isNotEmpty
        ? settings.userName.trim()[0].toUpperCase()
        : 'M';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: <Widget>[
            // Greeting header
            Row(
              children: <Widget>[
                const AppLogo(size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${DateTimeUtils.greetingForHour(now.hour)}, ${settings.userName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(fontSize: 19),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateTimeUtils.formatFullDate(now),
                        style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: widget.onOpenProfile,
                  borderRadius: BorderRadius.circular(24),
                  child: CircleAvatar(
                    radius: 21,
                    backgroundColor:
                        ColorUtils.withAlphaFactor(colorScheme.primary, 0.14),
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Hero Today Summary Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[Color(0xFF087F5B), Color(0xFF0CA678)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ColorUtils.withAlphaFactor(
                      AppTheme.primaryEmerald,
                      0.26,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Today's Meal Summary",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (summary.currentStreakDays > 0) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 13,
                                color: Color(0xFFFFD43B),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${summary.currentStreakDays}d streak',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '${todayMeals.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          'of $goal meals recorded today',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: widget.onNavigateToAddMeal,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryEmerald,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('Quick Add Meal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _openDaySequence(context, DateTimeUtils.today),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.timeline_rounded, size: 18),
                        label: const Text('Timeline'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick KPI row
            Row(
              children: <Widget>[
                Expanded(
                  child: StatCard(
                    label: 'Consistency',
                    value: '${summary.consistencyScore.round()}%',
                    subtitle: '7-day rhythm',
                    icon: Icons.auto_graph_rounded,
                    color: AppTheme.primaryEmerald,
                    onTap: widget.onNavigateToAnalytics,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Total Logged',
                    value: '${summary.totalMeals}',
                    subtitle: '${summary.activeDays} active days',
                    icon: Icons.restaurant_rounded,
                    color: AppTheme.accentAmber,
                    onTap: widget.onNavigateToPatterns,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Today's Meal Sequence preview
            Container(
              padding: const EdgeInsets.all(15),
              decoration: AppTheme.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.alt_route_rounded,
                        size: 19,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Today's Meal Sequence",
                        style: textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () =>
                            _openDaySequence(context, DateTimeUtils.today),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Full View'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  HorizontalMealFlow(
                    meals: todayMeals,
                    compact: true,
                    onMealTap: (meal) => _openEditMeal(context, meal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Weekly activity strip
            WeeklyActivityStrip(
              dailyCounts: weeklyActivity,
              dailyGoal: goal,
              onDayTap: (day) => _openDaySequence(context, day),
            ),
            const SizedBox(height: 20),

            // Recent meal history with live search
            Row(
              children: <Widget>[
                Text('Recent Meal History', style: textTheme.titleLarge),
                const Spacer(),
                if (mealProvider.hasMeals)
                  TextButton(
                    onPressed: widget.onNavigateToPatterns,
                    child: const Text('Compare Days'),
                  ),
              ],
            ),
            if (mealProvider.hasMeals) ...<Widget>[
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search meals, ingredients, or notes...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (!mealProvider.hasMeals)
              EmptyStateWidget(
                icon: Icons.no_meals_outlined,
                title: 'No meals recorded yet',
                message:
                    'Tap Quick Add Meal to record your first entry and watch your daily flow come alive.',
                primaryActionLabel: 'Quick Add Meal',
                onPrimaryAction: widget.onNavigateToAddMeal,
              )
            else if (filteredMeals.isEmpty)
              EmptyStateWidget(
                icon: Icons.search_off_rounded,
                title: 'No matching meals',
                message:
                    'No recorded meals matched "$_searchQuery". Try a different keyword.',
              )
            else
              ...filteredMeals.map(
                (meal) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MealCard(
                    meal: meal,
                    showDate: true,
                    onEdit: () => _openEditMeal(context, meal),
                    onDelete: () => _confirmDeleteMeal(context, meal),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
