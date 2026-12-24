# MealFlow – Personal Meal Tracking & Visual Meal Sequence Viewer

Flutter mobile and web application built with **Material Design 3**, **Provider**, **Hive**, **fl_chart**, **image_picker**, and **intl**.

## Features

- **Home Dashboard** — Greeting, date, today's progress & streak badge, quick add, today's horizontal meal flow preview, 7-day activity strip, and searchable recent meal history.
- **Add / Edit / Delete Meal** — All 7 meal categories (`Early Morning`, `Breakfast`, `Mid-Morning Snack`, `Lunch`, `Evening Snack`, `Dinner`, `Late-Night Snack`), date/time pickers, optional food photo (`image_picker`), description, notes, and form validation.
- **Meal Sequence Viewer** — Interactive **vertical chronological timeline** (with connecting lines, arrows, and time-gap badges) and **scrollable horizontal multi-day flow** mode.
- **Multi-Day Pattern Viewer** — Filters for Today, Yesterday, Last 3 Days, Last 7 Days, Last 30 Days, and Custom Range; automatically flags missed core meals, repeated foods, and timing shifts.
- **Calendar Screen** — Monthly grid highlighting logged dates with meal-count dots, prev/next month controls, selected day history, and flow shortcut.
- **Analytics Screen** — Interactive `fl_chart` BarChart (meals/day), PieChart (category distribution), LineChart (14-day trend), average Breakfast/Lunch/Dinner times, frequent foods, consistency meter, and insights.
- **Profile & Settings** — Editable profile, Dark Mode toggle, daily meal goal slider, sample multi-day data loader, and clear-all confirmation.
- **Offline-First Storage** — Permanent Hive database (`mealflow_meals` and `mealflow_settings` boxes) working across Android, iOS, Desktop, and Web (IndexedDB).

## Project Structure

```
Source-Code/
├── lib/
│   ├── main.dart
│   ├── models/       # Meal, MealCategory, UserSettings
│   ├── providers/    # MealProvider, SettingsProvider
│   ├── screens/      # All 7 screens + 5-tab MainNavigationScreen
│   ├── services/     # LocalStorageService (Hive), MealAnalyticsService, SampleDataService
│   ├── utils/        # AppTheme (M3 Light/Dark), DateTimeUtils, Validators, ColorUtils
│   └── widgets/      # Timeline, horizontal flow, pattern cards, meal card, image loader, charts
└── test/
    ├── meal_analytics_test.dart
    └── widgets_test.dart
```

## Run Instructions

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web / Chrome
flutter run                             # Android device or emulator
flutter build web                       # Production web bundle
```
