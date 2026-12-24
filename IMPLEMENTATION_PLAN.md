# MealFlow – Implementation Plan

**App Name:** MealFlow – Personal Meal Tracking & Visual Meal Sequence Viewer  
**Student Repository:** `24BCA019` (JOYAL ANANDARAJ A)  
**Working Folder:** `Source-Code/` (Flutter project root)  
**Package ID:** `com.mealflow.mealflow`

---

## 1. Goal & Outcome

MealFlow helps users record their daily meals offline and visually understand their **meal order, eating habits, timing shifts, and multi-day sequences** through clean timelines, comparisons, a monthly calendar, and interactive analytics charts.

When opened, users immediately see a polished Material Design 3 dashboard seeded on first run with 6 days of realistic meals (clearable permanently anytime), a horizontal meal flow preview, a 7-day activity strip, and instant access to every tracking, sequence, calendar, analytics, and settings screen.

---

## 2. Screens & Bottom Navigation

**Bottom Navigation (5 tabs):**
1. **Home** — `HomeDashboardScreen` (greeting, date, today's summary & progress bar, quick add, today's flow preview, weekly activity strip, recent meal history)
2. **Add Meal** — `AddMealScreen` (add/edit/delete form, 7 meal categories, date/time pickers, `image_picker`, description, notes, validation)
3. **Patterns** — `PatternViewerScreen` (multi-day comparison filters + embedded toggle to `MealSequenceScreen` vertical/horizontal viewer)
4. **Calendar** — `CalendarScreen` (monthly grid with meal-count dots, prev/next month controls, selected day history & timeline shortcut)
5. **Analytics** — `AnalyticsScreen` (`fl_chart` BarChart, PieChart, LineChart, average Breakfast/Lunch/Dinner times, frequent foods, consistency meter, insights)

**Additional Screens:**
- **Meal Sequence Viewer** — `MealSequenceScreen` (vertical chronological timeline with connecting lines/arrows/gap badges + scrollable 7-day horizontal flow)
- **Profile & Settings** — `ProfileSettingsScreen` (display name/bio, dark mode toggle, daily meal goal slider, sample data loader, clear-all confirmation)

---

## 3. Data Model & Offline Persistence

- **`Meal` model (`lib/models/meal.dart`):** `id`, `foodName`, `category`, `date`, `time` (`HH:mm`), `description`, `imagePath`, `notes`, `createdAt`.
- **`MealCategory` enum (`lib/models/meal_category.dart`):** `Early Morning`, `Breakfast`, `Mid-Morning Snack`, `Lunch`, `Evening Snack`, `Dinner`, `Late-Night Snack`.
- **`UserSettings` model (`lib/models/user_settings.dart`):** `userName`, `userBio`, `dailyMealGoal`, `darkMode`, `hasSeededSampleData`.
- **Storage (`lib/services/local_storage_service.dart`):** Hive (`hive` + `hive_flutter`) storing JSON strings in `mealflow_meals` and `mealflow_settings` boxes — zero code generation, works identically on Android, iOS, Desktop, and Web (IndexedDB).

---

## 4. Theme & Project Layout

- **Material Design 3** light theme (`#087F5B` Emerald Green primary, `#F8F8F2` Soft Cream background, white rounded cards with soft shadows) and matching dark emerald theme.
- Folder layout under `Source-Code/lib/`:
  - `models/` — `meal.dart`, `meal_category.dart`, `user_settings.dart`
  - `services/` — `local_storage_service.dart`, `meal_analytics_service.dart`, `sample_data_service.dart`
  - `providers/` — `meal_provider.dart`, `settings_provider.dart`
  - `utils/` — `app_theme.dart`, `color_utils.dart`, `date_time_utils.dart`, `validators.dart`
  - `widgets/` — `app_logo.dart`, `day_pattern_card.dart`, `empty_state_widget.dart`, `horizontal_meal_flow.dart`, `meal_card.dart`, `meal_image_io.dart`, `meal_image_web.dart`, `meal_image_widget.dart`, `meal_sequence_timeline.dart`, `stat_card.dart`, `weekly_activity_strip.dart`
  - `screens/` — all 7 screens + `main_navigation_screen.dart`

---

## 5. Verification Plan

- `flutter pub get` — resolve all dependencies cleanly.
- `flutter analyze` — verify 0 errors.
- `flutter test` — run unit and widget tests (`test/meal_analytics_test.dart`, `test/widgets_test.dart`).
- `flutter build web` — verify full release compilation for web/Chrome.
