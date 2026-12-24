import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meal_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/validators.dart';
import '../widgets/app_logo.dart';

/// User Profile, theme customization, daily goal, and local data management.
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final nameController = TextEditingController(text: settings.userName);
    final bioController = TextEditingController(text: settings.userBio);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: nameController,
                validator: Validators.validateUserName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: bioController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Personal Goal / Bio',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      await settings.updateProfile(
        userName: nameController.text,
        userBio: bioController.text,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    }

    nameController.dispose();
    bioController.dispose();
  }

  Future<void> _confirmClearAllData(BuildContext context) async {
    final mealProvider = context.read<MealProvider>();
    final count = mealProvider.allMeals.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Meal Records?'),
        content: Text(
          count == 0
              ? 'There are currently no meal records stored.'
              : 'This will permanently delete all $count recorded meal${count == 1 ? '' : 's'} from your device. This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          if (count > 0)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear All'),
            ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await mealProvider.clearAllMeals();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All meal records have been cleared.')),
      );
    }
  }

  Future<void> _loadSampleData(BuildContext context) async {
    final mealProvider = context.read<MealProvider>();
    await mealProvider.loadSampleData(replaceExisting: false);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sample multi-day meal data loaded.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final mealProvider = context.watch<MealProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final initials = settings.userName.isNotEmpty
        ? settings.userName.trim()[0].toUpperCase()
        : 'M';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            // Profile card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: AppTheme.cardDecoration(context),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 30,
                    backgroundColor:
                        ColorUtils.withAlphaFactor(colorScheme.primary, 0.14),
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(settings.userName, style: textTheme.titleLarge),
                        const SizedBox(height: 3),
                        Text(
                          settings.userBio.isNotEmpty
                              ? settings.userBio
                              : 'Personal meal habit tracker',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit profile',
                    onPressed: () => _showEditProfileDialog(context),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text('Preferences', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              decoration: AppTheme.cardDecoration(context),
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    secondary: Icon(
                      settings.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Use dark emerald surfaces at night'),
                    value: settings.isDarkMode,
                    onChanged: (value) => settings.setDarkMode(value),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.track_changes_rounded,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text(
                                'Daily Meal Target',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${settings.dailyMealGoal} meals/day',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          min: 1,
                          max: 7,
                          divisions: 6,
                          value: settings.dailyMealGoal.toDouble(),
                          label: '${settings.dailyMealGoal}',
                          onChanged: (value) =>
                              settings.setDailyMealGoal(value.round()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text('Data Management', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              decoration: AppTheme.cardDecoration(context),
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: Icon(
                      Icons.storage_rounded,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Local Storage Summary'),
                    subtitle: Text(
                      '${mealProvider.allMeals.length} meal records across ${mealProvider.datesWithMeals.length} days (Hive offline DB)',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.auto_awesome_rounded,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Load Sample Multi-Day Meals'),
                    subtitle: const Text(
                      'Add 6 days of sample entries to explore patterns & charts',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _loadSampleData(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever_rounded,
                      color: colorScheme.error,
                    ),
                    title: Text(
                      'Clear All Meal Records',
                      style: TextStyle(color: colorScheme.error),
                    ),
                    subtitle: const Text(
                      'Permanently erase all saved meal entries',
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.error,
                    ),
                    onTap: () => _confirmClearAllData(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // About footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.cardDecoration(context),
              child: Row(
                children: <Widget>[
                  const AppLogo(size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'MealFlow v1.0.0',
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          'Personal Meal Tracking & Pattern Viewer · Offline-First',
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
