import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../domain/entities/kitchen.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../core/widgets/app_text.dart';
import '../../../core/widgets/rating_badge.dart';
import '../../../core/widgets/veg_indicator.dart';
import '../../../extensions/build_context_x.dart';
import '../../../theme/app_theme_extension.dart';

class KitchenCard extends StatelessWidget {
  const KitchenCard({super.key, required this.kitchen, required this.onTap});

  final Kitchen kitchen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: context.color(Palette.cardBackground),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: context.color(Palette.primaryTextColor).withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Banner(kitchen: kitchen),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          text: kitchen.name,
                          size: 16,
                          weight: FontWeight.w700,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      RatingBadge(rating: kitchen.rating),
                    ],
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    text: kitchen.cuisineTags.join(' • '),
                    size: 13,
                    color: context.color(Palette.secondaryTextColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 15, color: context.color(Palette.hintTextColor)),
                      const SizedBox(width: 2),
                      AppText(
                        text: '${kitchen.distanceKm} ${LocaleKeys.km_away.tr()}',
                        size: 12,
                        color: context.color(Palette.secondaryTextColor),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.access_time,
                          size: 15, color: context.color(Palette.hintTextColor)),
                      const SizedBox(width: 2),
                      AppText(
                        text:
                            '${kitchen.deliveryTimeMinutes} ${LocaleKeys.minutes.tr()}',
                        size: 12,
                        color: context.color(Palette.secondaryTextColor),
                      ),
                      const Spacer(),
                      if (kitchen.isPureVeg) const VegIndicator(isVeg: true),
                    ],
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

class _Banner extends StatelessWidget {
  const _Banner({required this.kitchen});

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          kitchen.imageAsset,
          height: 140,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
        if (!kitchen.isOpen)
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              alignment: Alignment.center,
              child: AppText(
                text: LocaleKeys.closed.tr(),
                color: Colors.white,
                weight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
