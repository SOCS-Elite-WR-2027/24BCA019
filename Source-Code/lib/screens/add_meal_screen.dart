import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../providers/meal_provider.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';
import '../widgets/meal_image_widget.dart';

/// Full-featured screen for adding a new meal or editing/deleting an existing one.
class AddMealScreen extends StatefulWidget {
  final Meal? existingMeal;
  final DateTime? initialDate;
  final MealCategory? initialCategory;
  final VoidCallback? onSaved;
  final bool embeddedInTab;

  const AddMealScreen({
    super.key,
    this.existingMeal,
    this.initialDate,
    this.initialCategory,
    this.onSaved,
    this.embeddedInTab = false,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _foodNameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _notesController;

  late MealCategory _selectedCategory;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String? _imagePath;
  bool _isSaving = false;

  bool get _isEditing => widget.existingMeal != null;

  @override
  void initState() {
    super.initState();
    final meal = widget.existingMeal;
    _foodNameController = TextEditingController(text: meal?.foodName ?? '');
    _descriptionController =
        TextEditingController(text: meal?.description ?? '');
    _notesController = TextEditingController(text: meal?.notes ?? '');

    _selectedCategory =
        meal?.category ?? widget.initialCategory ?? _suggestCategoryForNow();
    _selectedDate = meal?.date ??
        (widget.initialDate != null
            ? DateTimeUtils.dateOnly(widget.initialDate!)
            : DateTimeUtils.today);
    _selectedTime = meal?.timeOfDay ?? TimeOfDay.now();
    _imagePath = meal?.imagePath;
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  MealCategory _suggestCategoryForNow() {
    final hour = TimeOfDay.now().hour;
    if (hour < 7) return MealCategory.earlyMorning;
    if (hour < 10) return MealCategory.breakfast;
    if (hour < 12) return MealCategory.midMorningSnack;
    if (hour < 15) return MealCategory.lunch;
    if (hour < 19) return MealCategory.eveningSnack;
    if (hour < 22) return MealCategory.dinner;
    return MealCategory.lateNightSnack;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTimeUtils.dateOnly(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 82,
      );
      if (file != null && mounted) {
        setState(() {
          _imagePath = file.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not pick image: $e'),
        ),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Add Food Photo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_imagePath != null && _imagePath!.isNotEmpty)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Remove Photo',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _imagePath = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _foodNameController.clear();
    _descriptionController.clear();
    _notesController.clear();
    setState(() {
      _selectedCategory = _suggestCategoryForNow();
      _selectedDate = DateTimeUtils.today;
      _selectedTime = TimeOfDay.now();
      _imagePath = null;
    });
  }

  Future<void> _saveMeal() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final mealProvider = context.read<MealProvider>();
    final timeStr = DateTimeUtils.toTimeStorageString(_selectedTime);

    try {
      if (_isEditing) {
        final trimmedNotes = _notesController.text.trim();
        final updated = widget.existingMeal!.copyWith(
          foodName: _foodNameController.text.trim(),
          category: _selectedCategory,
          date: _selectedDate,
          time: timeStr,
          description: _descriptionController.text.trim(),
          imagePath: _imagePath,
          clearImagePath: _imagePath == null,
          notes: trimmedNotes.isEmpty ? null : trimmedNotes,
          clearNotes: trimmedNotes.isEmpty,
        );
        await mealProvider.updateMeal(updated);
      } else {
        await mealProvider.addMeal(
          foodName: _foodNameController.text.trim(),
          category: _selectedCategory,
          date: _selectedDate,
          time: timeStr,
          description: _descriptionController.text.trim(),
          imagePath: _imagePath,
          notes: _notesController.text.trim(),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Meal updated successfully.'
                : 'Meal saved to your timeline.',
          ),
        ),
      );

      if (widget.embeddedInTab) {
        _resetForm();
        widget.onSaved?.call();
      } else {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save meal: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final meal = widget.existingMeal;
    if (meal == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal?'),
        content: Text(
          'Remove "${meal.foodName}" from ${DateTimeUtils.formatMediumDate(meal.date)}? This action cannot be undone.',
        ),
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
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal deleted.')),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Meal' : 'Log a Meal'),
        actions: <Widget>[
          if (_isEditing)
            IconButton(
              tooltip: 'Delete meal',
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colorScheme.error,
              ),
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              // Optional photo card
              GestureDetector(
                onTap: _showImageSourceSheet,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.cardDecoration(context),
                  child: Row(
                    children: <Widget>[
                      MealImageWidget(
                        imagePath: _imagePath,
                        category: _selectedCategory,
                        size: 74,
                        borderRadius: 16,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _imagePath == null
                                  ? 'Add food photo (optional)'
                                  : 'Photo attached',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _imagePath == null
                                  ? 'Tap to pick from gallery or camera'
                                  : 'Tap to change or remove image',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Food name
              Text('Food Name *', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _foodNameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.validateFoodName,
                decoration: const InputDecoration(
                  hintText: 'e.g., Oats & Berry Bowl, Dal Tadka & Rice',
                  prefixIcon: Icon(Icons.restaurant_menu_rounded),
                ),
              ),
              const SizedBox(height: 18),

              // Meal Category selector (all 7 categories)
              Text('Meal Category *', style: textTheme.labelLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MealCategory.values.map((category) {
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: selected ? Colors.white : category.color,
                    ),
                    label: Text(category.label),
                    selected: selected,
                    selectedColor: category.color,
                    checkmarkColor: Colors.white,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : colorScheme.onSurface,
                    ),
                    backgroundColor: ColorUtils.withAlphaFactor(
                      category.color,
                      0.1,
                    ),
                    side: BorderSide(
                      color: selected
                          ? category.color
                          : ColorUtils.withAlphaFactor(category.color, 0.25),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = category;
                        if (!_isEditing) {
                          _selectedTime = category.suggestedTime;
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Date and Time row
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Date *', style: textTheme.labelLarge),
                        const SizedBox(height: 8),
                        _PickerTile(
                          icon: Icons.calendar_today_rounded,
                          value: DateTimeUtils.formatMediumDate(_selectedDate),
                          onTap: _pickDate,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Time *', style: textTheme.labelLarge),
                        const SizedBox(height: 8),
                        _PickerTile(
                          icon: Icons.schedule_rounded,
                          value: DateTimeUtils.formatTimeOfDay(_selectedTime),
                          onTap: _pickTime,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Description
              Text('Food Description', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                validator: Validators.validateDescription,
                decoration: const InputDecoration(
                  hintText: 'Ingredients, portion details, or preparation style',
                ),
              ),
              const SizedBox(height: 18),

              // Notes (optional)
              Text('Notes (Optional)', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                validator: Validators.validateNotes,
                decoration: const InputDecoration(
                  hintText: 'Mood, hunger level, or habit observations',
                  prefixIcon: Icon(Icons.sticky_note_2_outlined),
                ),
              ),
              const SizedBox(height: 26),

              // Save CTA
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveMeal,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _isEditing ? Icons.check_rounded : Icons.save_rounded,
                          size: 20,
                        ),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (_isEditing ? 'Update Meal' : 'Save Meal'),
                  ),
                ),
              ),
              if (!_isEditing) ...<Widget>[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _isSaving ? null : _resetForm,
                    child: const Text('Clear Form'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: AppTheme.cardDecoration(context, radius: 14, elevated: false),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 18, color: colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
