import 'package:flutter/material.dart';
import '../models/meal_category.dart';
import '../utils/color_utils.dart';
import 'meal_image_web.dart'
    if (dart.library.io) 'meal_image_io.dart';

/// Displays an optional meal photo with graceful fallback to a styled food icon.
/// Works seamlessly across Android, iOS, Desktop, and Flutter Web.
class MealImageWidget extends StatelessWidget {
  final String? imagePath;
  final MealCategory category;
  final double size;
  final double borderRadius;
  final double? iconSize;

  const MealImageWidget({
    super.key,
    required this.imagePath,
    required this.category,
    this.size = 48,
    this.borderRadius = 14,
    this.iconSize,
  });

  Widget _buildFallback(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark
            ? ColorUtils.withAlphaFactor(category.color, 0.22)
            : category.softColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        category.icon,
        color: category.color,
        size: iconSize ?? size * 0.5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim() ?? '';
    if (path.isEmpty) {
      return _buildFallback(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: buildPlatformImage(
          path: path,
          fit: BoxFit.cover,
          errorBuilder: () => _buildFallback(context),
        ),
      ),
    );
  }
}
