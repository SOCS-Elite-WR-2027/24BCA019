import 'package:uuid/uuid.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../utils/date_time_utils.dart';

/// Generates realistic multi-day sample meal records so first-time users can
/// immediately explore the Meal Sequence Viewer, Multi-Day Pattern Viewer,
/// Calendar highlights, and Analytics charts.
class SampleDataService {
  SampleDataService._();

  static const Uuid _uuid = Uuid();

  static List<Meal> generateSampleMeals({DateTime? referenceDate}) {
    final today = DateTimeUtils.dateOnly(referenceDate ?? DateTime.now());
    final now = DateTime.now();

    Meal entry({
      required int daysAgo,
      required String time,
      required String foodName,
      required MealCategory category,
      String description = '',
      String? notes,
    }) {
      return Meal(
        id: _uuid.v4(),
        foodName: foodName,
        category: category,
        date: today.subtract(Duration(days: daysAgo)),
        time: time,
        description: description,
        notes: notes,
        createdAt: now.subtract(Duration(days: daysAgo)),
      );
    }

    return <Meal>[
      // Today (balanced routine)
      entry(
        daysAgo: 0,
        time: '06:45',
        foodName: 'Warm Lemon Water & Almonds',
        category: MealCategory.earlyMorning,
        description: 'Warm water with fresh lemon and 6 soaked almonds.',
      ),
      entry(
        daysAgo: 0,
        time: '07:45',
        foodName: 'Oats & Berry Bowl',
        category: MealCategory.breakfast,
        description: 'Rolled oats with blueberries, chia seeds, and Greek yogurt.',
        notes: 'Felt energized all morning.',
      ),
      entry(
        daysAgo: 0,
        time: '12:45',
        foodName: 'Grilled Paneer Salad Bowl',
        category: MealCategory.lunch,
        description: 'Mixed greens, quinoa, cucumbers, and herb dressing.',
      ),
      entry(
        daysAgo: 0,
        time: '17:15',
        foodName: 'Masala Chai & Roasted Foxnuts',
        category: MealCategory.eveningSnack,
        description: 'Light afternoon tea with lightly salted makhana.',
      ),

      // Yesterday (full 5-step sequence)
      entry(
        daysAgo: 1,
        time: '07:30',
        foodName: 'Oats & Berry Bowl',
        category: MealCategory.breakfast,
        description: 'Overnight oats topped with sliced banana and berries.',
      ),
      entry(
        daysAgo: 1,
        time: '11:00',
        foodName: 'Fresh Apple & Peanut Butter',
        category: MealCategory.midMorningSnack,
        description: 'Crisp apple slices with a spoon of natural peanut butter.',
      ),
      entry(
        daysAgo: 1,
        time: '13:00',
        foodName: 'Dal Tadka & Brown Rice',
        category: MealCategory.lunch,
        description: 'Yellow lentils, steamed brown rice, and cucumber raita.',
      ),
      entry(
        daysAgo: 1,
        time: '17:00',
        foodName: 'Green Tea & Trail Mix',
        category: MealCategory.eveningSnack,
        description: 'Unsweetened green tea with mixed nuts and seeds.',
      ),
      entry(
        daysAgo: 1,
        time: '20:15',
        foodName: 'Vegetable Stir-Fry & Roti',
        category: MealCategory.dinner,
        description: 'Seasonal veggies tossed with tofu and two whole wheat rotis.',
      ),

      // 2 days ago (later breakfast & dinner)
      entry(
        daysAgo: 2,
        time: '08:30',
        foodName: 'Avocado Toast & Boiled Eggs',
        category: MealCategory.breakfast,
        description: 'Sourdough toast topped with smashed avocado and two eggs.',
        notes: 'Woke up later than usual.',
      ),
      entry(
        daysAgo: 2,
        time: '13:30',
        foodName: 'Mediterranean Chickpea Wrap',
        category: MealCategory.lunch,
        description: 'Hummus, roasted veggies, lettuce, and chickpeas.',
      ),
      entry(
        daysAgo: 2,
        time: '21:10',
        foodName: 'Tomato Basil Soup & Bread',
        category: MealCategory.dinner,
        description: 'Creamy roasted tomato soup with toasted garlic bread.',
        notes: 'Dinner ran late after work.',
      ),

      // 3 days ago (missed breakfast — demonstrates missing category insight!)
      entry(
        daysAgo: 3,
        time: '11:15',
        foodName: 'Banana Protein Smoothie',
        category: MealCategory.midMorningSnack,
        description: 'Banana, spinach, oat milk, and flax seeds.',
        notes: 'Skipped breakfast due to early commute.',
      ),
      entry(
        daysAgo: 3,
        time: '13:15',
        foodName: 'Dal Tadka & Brown Rice',
        category: MealCategory.lunch,
        description: 'Comforting homemade dal with rice and pickled onions.',
      ),
      entry(
        daysAgo: 3,
        time: '16:45',
        foodName: 'Masala Chai & Roasted Foxnuts',
        category: MealCategory.eveningSnack,
        description: 'Afternoon tea break snack.',
      ),
      entry(
        daysAgo: 3,
        time: '19:45',
        foodName: 'Grilled Veggie Pasta',
        category: MealCategory.dinner,
        description: 'Whole wheat penne with zucchini, peppers, and pesto.',
      ),

      // 4 days ago (classic early routine)
      entry(
        daysAgo: 4,
        time: '07:00',
        foodName: 'Masala Dosa & Sambar',
        category: MealCategory.breakfast,
        description: 'Crispy dosa served with coconut chutney and warm sambar.',
      ),
      entry(
        daysAgo: 4,
        time: '12:30',
        foodName: 'Quinoa Harvest Bowl',
        category: MealCategory.lunch,
        description: 'Quinoa, roasted sweet potato, black beans, and avocado.',
      ),
      entry(
        daysAgo: 4,
        time: '19:30',
        foodName: 'Lentil Soup & Salad',
        category: MealCategory.dinner,
        description: 'Light spiced lentil soup with a side cucumber salad.',
      ),
      entry(
        daysAgo: 4,
        time: '22:00',
        foodName: 'Chamomile Tea & Dates',
        category: MealCategory.lateNightSnack,
        description: 'Warm herbal tea with two Medjool dates before bed.',
      ),

      // 5 days ago
      entry(
        daysAgo: 5,
        time: '08:00',
        foodName: 'Oats & Berry Bowl',
        category: MealCategory.breakfast,
        description: 'Warm cinnamon oats with fresh strawberries and walnuts.',
      ),
      entry(
        daysAgo: 5,
        time: '11:00',
        foodName: 'Seasonal Fruit Cup',
        category: MealCategory.midMorningSnack,
        description: 'Papaya, pomegranate, and kiwi cubes.',
      ),
      entry(
        daysAgo: 5,
        time: '13:00',
        foodName: 'Grilled Paneer Salad Bowl',
        category: MealCategory.lunch,
        description: 'High-protein lunch salad with mint vinaigrette.',
      ),
      entry(
        daysAgo: 5,
        time: '20:00',
        foodName: 'Vegetable Stir-Fry & Roti',
        category: MealCategory.dinner,
        description: 'Lightly spiced broccoli, carrots, and bell peppers.',
      ),
    ];
  }
}
