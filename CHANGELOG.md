# Changelog

All notable development milestones for **MealFlow – Personal Meal Tracking & Visual Meal Sequence Viewer** (`24BCA019`).

---

## [1.0.0] - 2026-12-24

### Added
- Complete Flutter project structure under `Source-Code/` with Android and Web platform runners.
- Material Design 3 light theme (`#087F5B` Emerald Green, `#F8F8F2` Soft Cream, rounded white cards) and dark emerald theme.
- Offline-first Hive local database (`LocalStorageService`) storing JSON-serialized `Meal` and `UserSettings` records across restarts on Android, iOS, Desktop, and Web.
- Pure Dart analytics & pattern engine (`MealAnalyticsService`) computing consistency score, logging streak, average Breakfast/Lunch/Dinner times, frequent foods, missing core categories, repeated meals, and timing shifts.
- 6-day realistic sample dataset (`SampleDataService`) seeded once on first launch and reloadable from Settings.
- Reactive state management with `Provider` (`MealProvider`, `SettingsProvider`).
- Reusable visual widgets including `MealSequenceTimeline` (vertical connectors & arrows), `HorizontalMealFlow` (scrollable multi-day arrow strips), `DayPatternCard`, `WeeklyActivityStrip`, `MealCard`, `StatCard`, `EmptyStateWidget`, `AppLogo`, and cross-platform `MealImageWidget`.
- All 7 screens and 5-tab `NavigationBar` (`Home`, `Add Meal`, `Patterns`, `Calendar`, `Analytics`, plus `MealSequenceScreen` and `ProfileSettingsScreen`).
- Interactive `fl_chart` visualizations (`BarChart`, `PieChart`, `LineChart`).
- Live meal search bar and consecutive-day logging streak badge on the Home Dashboard.
- Unit tests (`test/meal_analytics_test.dart`) and widget tests (`test/widgets_test.dart`).

### Fixed
- Resolved a 2.0 px horizontal `RenderFlex` overflow in `HorizontalMealFlow` discovered by widget tests by wrapping the time label in `Flexible` and widening node constraints.
- Added `clearNotes` flag to `Meal.copyWith` so clearing notes when editing persists cleanly.
- Updated `MultiProvider` provider list typing for clean Dart 3 type inference.
- Simplified `MealImageWidget` conditional imports to support both JS and Wasm web targets.

### Verified
- `flutter analyze`: 0 issues found (Flutter 3.50.4 / Dart 3.14.4).
- `flutter test`: 9/9 unit and widget tests passed.
- `flutter build web`: Release bundle built cleanly; Wasm dry run succeeded.
