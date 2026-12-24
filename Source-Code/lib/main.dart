import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/meal_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/main_navigation_screen.dart';
import 'services/local_storage_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = LocalStorageService();
  await storageService.init();

  final settingsProvider = SettingsProvider(storageService);
  settingsProvider.load();

  final mealProvider = MealProvider(storageService);
  final shouldSeed = !settingsProvider.hasSeededSampleData;
  await mealProvider.initialize(shouldSeedSampleData: shouldSeed);
  if (shouldSeed) {
    await settingsProvider.markSampleDataSeeded();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settingsProvider),
        ChangeNotifierProvider<MealProvider>.value(value: mealProvider),
      ],
      child: const MealFlowApp(),
    ),
  );
}

class MealFlowApp extends StatelessWidget {
  const MealFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      title: 'MealFlow',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const MainNavigationScreen(),
    );
  }
}
