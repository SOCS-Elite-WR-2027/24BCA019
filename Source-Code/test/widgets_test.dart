import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealflow/models/meal.dart';
import 'package:mealflow/models/meal_category.dart';
import 'package:mealflow/utils/app_theme.dart';
import 'package:mealflow/widgets/empty_state_widget.dart';
import 'package:mealflow/widgets/horizontal_meal_flow.dart';
import 'package:mealflow/widgets/meal_card.dart';
import 'package:mealflow/widgets/meal_sequence_timeline.dart';

void main() {
  final sampleMeals = <Meal>[
    Meal(
      id: '1',
      foodName: 'Oats & Berry Bowl',
      category: MealCategory.breakfast,
      date: DateTime(2026, 12, 24),
      time: '07:00',
      description: 'Rolled oats with berries',
      createdAt: DateTime(2026, 12, 24, 7, 0),
    ),
    Meal(
      id: '2',
      foodName: 'Grilled Paneer Salad',
      category: MealCategory.lunch,
      date: DateTime(2026, 12, 24),
      time: '12:30',
      description: 'Quinoa, greens, and herbs',
      createdAt: DateTime(2026, 12, 24, 12, 30),
    ),
    Meal(
      id: '3',
      foodName: 'Lentil Soup & Roti',
      category: MealCategory.dinner,
      date: DateTime(2026, 12, 24),
      time: '19:30',
      notes: 'Light dinner',
      createdAt: DateTime(2026, 12, 24, 19, 30),
    ),
  ];

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets('HorizontalMealFlow renders times and meal categories in order',
      (tester) async {
    await tester.pumpWidget(
      wrap(HorizontalMealFlow(meals: sampleMeals.reversed.toList())),
    );

    expect(find.text('7:00 AM'), findsOneWidget);
    expect(find.text('12:30 PM'), findsOneWidget);
    expect(find.text('7:30 PM'), findsOneWidget);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNWidgets(2));
  });

  testWidgets('MealSequenceTimeline renders vertical nodes and gaps',
      (tester) async {
    await tester.pumpWidget(wrap(MealSequenceTimeline(meals: sampleMeals)));

    expect(find.text('Oats & Berry Bowl'), findsOneWidget);
    expect(find.text('Grilled Paneer Salad'), findsOneWidget);
    expect(find.text('Lentil Soup & Roti'), findsOneWidget);
    expect(find.text('5h 30m gap'), findsOneWidget);
    expect(find.text('7h gap'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNWidgets(2));
  });

  testWidgets('MealCard displays meal details and responds to taps',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        MealCard(
          meal: sampleMeals.first,
          showDate: true,
          onEdit: () => tapped = true,
        ),
      ),
    );

    expect(find.text('Oats & Berry Bowl'), findsOneWidget);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('7:00 AM'), findsOneWidget);

    await tester.tap(find.text('Oats & Berry Bowl'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('EmptyStateWidget triggers primary action callback',
      (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      wrap(
        EmptyStateWidget(
          icon: Icons.no_meals_outlined,
          title: 'Nothing logged',
          message: 'Record your first meal.',
          primaryActionLabel: 'Add Meal',
          onPrimaryAction: () => pressed = true,
        ),
      ),
    );

    expect(find.text('Nothing logged'), findsOneWidget);
    await tester.tap(find.text('Add Meal'));
    await tester.pump();
    expect(pressed, isTrue);
  });
}
