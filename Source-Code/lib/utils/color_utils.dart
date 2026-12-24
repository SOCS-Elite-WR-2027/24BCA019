import 'package:flutter/material.dart';

/// Version-safe color helpers compatible across Flutter 3.x releases.
class ColorUtils {
  ColorUtils._();

  /// Returns [color] with the given [opacity] (0.0–1.0) without relying on
  /// deprecated `withOpacity` or newer `withValues`.
  static Color withAlphaFactor(Color color, double opacity) {
    final clamped = opacity.clamp(0.0, 1.0);
    return color.withAlpha((clamped * 255).round());
  }
}
