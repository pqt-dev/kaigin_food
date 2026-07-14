import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/dish.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../core/widgets/app_text.dart';
import '../../../core/widgets/veg_indicator.dart';
import '../../../extensions/build_context_x.dart';
import '../../../extensions/money_x.dart';
import '../../../theme/app_theme_extension.dart';
import '../../cart/cart_bloc.dart';
import '../../cart/cart_event.dart';
import '../../cart/cart_state.dart';

class DishTile extends StatelessWidget {
  const DishTile({super.key, required this.dish});

  final Dish dish;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VegIndicator(isVeg: dish.isVeg),
                const SizedBox(height: 6),
                AppText(
                  text: dish.name,
                  size: 15,
                  weight: FontWeight.w600,
                ),
                const SizedBox(height: 4),
                AppText(text: dish.price.asVnd, size: 14),
                const SizedBox(height: 6),
                AppText(
                  text: dish.description,
                  size: 12,
                  color: context.color(Palette.secondaryTextColor),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _DishImageWithAction(dish: dish),
        ],
      ),
    );
  }
}

class _DishImageWithAction extends StatelessWidget {
  const _DishImageWithAction({required this.dish});

  final Dish dish;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              dish.imageAsset,
              width: 110,
              height: 90,
              fit: BoxFit.cover,
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -16),
            child: BlocSelector<CartBloc, CartState, int>(
              selector: (state) => state.quantityOf(dish.id),
              builder: (context, quantity) =>
                  _CartControl(dish: dish, quantity: quantity),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartControl extends StatelessWidget {
  const _CartControl({required this.dish, required this.quantity});

  final Dish dish;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CartBloc>();
    final decoration = BoxDecoration(
      color: context.color(Palette.cardBackground),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: context.color(Palette.primary)),
      boxShadow: [
        BoxShadow(
          color: context.color(Palette.primaryTextColor).withValues(alpha: 0.08),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );

    if (quantity == 0) {
      return GestureDetector(
        onTap: () => bloc.add(AddDishToCart(dish)),
        child: Container(
          width: 90,
          height: 34,
          alignment: Alignment.center,
          decoration: decoration,
          child: AppText(
            text: LocaleKeys.add.tr(),
            weight: FontWeight.w700,
            color: context.color(Palette.primary),
          ),
        ),
      );
    }

    return Container(
      width: 90,
      height: 34,
      decoration: decoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StepButton(
            icon: Icons.remove,
            onTap: () => bloc.add(ChangeCartQuantity(dish, -1)),
          ),
          AppText(
            text: '$quantity',
            weight: FontWeight.w700,
            color: context.color(Palette.primary),
          ),
          _StepButton(
            icon: Icons.add,
            onTap: () => bloc.add(ChangeCartQuantity(dish, 1)),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 28,
        height: 34,
        child: Icon(icon, size: 18, color: context.color(Palette.primary)),
      ),
    );
  }
}
