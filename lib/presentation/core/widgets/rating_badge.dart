import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../theme/app_theme_extension.dart';
import 'app_text.dart';

/// A compact "★ 4.5" rating pill.
class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating, this.compact = false});

  final double rating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = context.color(Palette.vegColor);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            text: rating.toStringAsFixed(1),
            size: compact ? 11 : 12,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
          const SizedBox(width: 2),
          const Icon(Icons.star, size: 12, color: Colors.white),
        ],
      ),
    );
  }
}
