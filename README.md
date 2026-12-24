# 24BCA019
Student repository - JOYAL ANANDARAJ A - 24BCA019

---

## MealFlow – Personal Meal Tracking & Visual Meal Sequence Viewer

A complete, offline-first **Flutter** mobile and web application built with **Material Design 3**, **Provider**, **Hive**, **fl_chart**, **image_picker**, and **intl**.

### Core Highlights
- **Home Dashboard** — Personalized greeting, current date, today's meal progress & streak badge, horizontal sequence preview, 7-day activity strip, and live meal search.
- **Add / Edit / Delete Meal** — All 7 meal categories (`Early Morning`, `Breakfast`, `Mid-Morning Snack`, `Lunch`, `Evening Snack`, `Dinner`, `Late-Night Snack`), date/time pickers, optional photo (`image_picker`), notes, and form validation.
- **Meal Sequence Viewer** — Vertical chronological timeline with connecting lines, arrows, and time-gap badges plus scrollable horizontal multi-day flows.
- **Multi-Day Pattern Viewer** — Filters for Today, Yesterday, Last 3/7/30 Days, and Custom Range; flags missed core meals, repeated foods, and notable timing shifts.
- **Calendar Screen** — Monthly calendar highlighting dates with logged meals, month navigation, and selected-day meal history.
- **Analytics Screen** — Interactive `fl_chart` BarChart, PieChart, and LineChart, average Breakfast/Lunch/Dinner times, most frequent foods, consistency meter, and insights.
- **Profile & Settings** — Editable profile, Dark Mode toggle, daily meal goal slider, sample data loader, and clear-all confirmation.
- **Offline Storage** — Permanent Hive database (`mealflow_meals` and `mealflow_settings`) supporting Android, iOS, Desktop, and Web (IndexedDB).

### Quick Start
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web / Chrome
flutter run                             # Android device / emulator
```

### Verification Summary (Flutter 3.50.4 / Dart 3.14.4)
- `flutter analyze`: **No issues found!**
- `flutter test`: **9/9 unit & widget tests passed!**
- `flutter build web`: **Succeeded** (including Wasm dry run; MaterialIcons tree-shaken by 99.3%)
