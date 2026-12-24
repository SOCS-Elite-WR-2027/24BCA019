/// Form validation helpers for MealFlow entry and profile forms.
class Validators {
  Validators._();

  static String? validateFoodName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the food or meal name.';
    }
    if (trimmed.length < 2) {
      return 'Food name must be at least 2 characters.';
    }
    if (trimmed.length > 80) {
      return 'Keep the food name under 80 characters.';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > 300) {
      return 'Description must be under 300 characters.';
    }
    return null;
  }

  static String? validateNotes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > 400) {
      return 'Notes must be under 400 characters.';
    }
    return null;
  }

  static String? validateUserName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your name.';
    }
    if (trimmed.length > 40) {
      return 'Name must be under 40 characters.';
    }
    return null;
  }
}
