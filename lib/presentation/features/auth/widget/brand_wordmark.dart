import 'package:flutter/material.dart';

import '../../../extensions/build_context_x.dart';
import '../../../theme/app_theme_extension.dart';
import '../../../core/widgets/app_text.dart';

/// The "Kaigin Food" wordmark used across the auth screens.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.waving_hand_rounded,
          color: context.color(Palette.primary),
          size: size,
        ),
        const SizedBox(width: 8),
        AppText(
          text: 'Kaigin Food',
          size: size * 0.7,
          weight: FontWeight.w800,
          color: context.color(Palette.primary),
        ),
      ],
    );
  }
}
