import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../theme/app_theme_extension.dart';

/// The familiar veg (green) / non-veg (red) square-dot indicator.
class VegIndicator extends StatelessWidget {
  const VegIndicator({super.key, required this.isVeg, this.size = 16});

  final bool isVeg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color =
        isVeg ? context.color(Palette.vegColor) : context.color(Palette.errorColor);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Center(
        child: Container(
          width: size * 0.5,
          height: size * 0.5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
