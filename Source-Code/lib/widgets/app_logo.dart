import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';

/// Geometric brand emblem representing flowing meals through the day.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppTheme.primaryEmerald, Color(0xFF12B886)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorUtils.withAlphaFactor(AppTheme.primaryEmerald, 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Icon(
            Icons.restaurant_rounded,
            color: Colors.white,
            size: size * 0.54,
          ),
          Positioned(
            right: size * 0.14,
            top: size * 0.16,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD43B),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
