import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/core/fulfilment_type.dart';
import '../../../domain/entities/cart_item.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/dialogs/app_dialog.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/veg_indicator.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/money_x.dart';
import '../../theme/app_theme_extension.dart';
import 'cart_bloc.dart';
import 'cart_event.dart';
import 'cart_state.dart';

const _deliveryFee = 15000.0;

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  FulfilmentType _fulfilment = FulfilmentType.delivery;

  double _feeFor(CartState state) =>
      _fulfilment == FulfilmentType.delivery && state.itemCount > 0
          ? _deliveryFee
          : 0;

  Future<void> _checkout(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: LocaleKeys.order_placed_title.tr(),
        message: LocaleKeys.order_placed_message.tr(),
        confirmText: LocaleKeys.ok.tr(),
        onConfirm: () => Navigator.of(dialogContext).pop(),
      ),
    );
    if (!context.mounted) return;
    context.read<CartBloc>().add(const ClearCart());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.scaffoldBackground),
      appBar: AppBarView(
        title: LocaleKeys.your_cart.tr(),
        canBack: false,
        backgroundColor: context.color(Palette.primary),
        titleColor: Colors.white,
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.items.isEmpty) return const _EmptyCart();
          final fee = _feeFor(state);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...state.items.map((item) => _CartItemTile(item: item)),
                    const SizedBox(height: 16),
                    _FulfilmentToggle(
                      value: _fulfilment,
                      onChanged: (v) => setState(() => _fulfilment = v),
                    ),
                    const SizedBox(height: 16),
                    _BillSummary(subtotal: state.total, fee: fee),
                  ],
                ),
              ),
              _CheckoutBar(
                total: state.total + fee,
                onCheckout: () => _checkout(context),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CartBloc>();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.color(Palette.cardBackground),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          VegIndicator(isVeg: item.dish.isVeg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: item.dish.name,
                  size: 14,
                  weight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                AppText(
                  text: item.lineTotal.asVnd,
                  size: 13,
                  color: context.color(Palette.secondaryTextColor),
                ),
              ],
            ),
          ),
          _QtyStepper(
            quantity: item.quantity,
            onRemove: () => bloc.add(ChangeCartQuantity(item.dish, -1)),
            onAdd: () => bloc.add(ChangeCartQuantity(item.dish, 1)),
          ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.quantity,
    required this.onRemove,
    required this.onAdd,
  });

  final int quantity;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.color(Palette.primary)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: Icon(Icons.remove, size: 16, color: context.color(Palette.primary)),
          ),
          AppText(
            text: '$quantity',
            weight: FontWeight.w700,
            color: context.color(Palette.primary),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onAdd,
            icon: Icon(Icons.add, size: 16, color: context.color(Palette.primary)),
          ),
        ],
      ),
    );
  }
}

class _FulfilmentToggle extends StatelessWidget {
  const _FulfilmentToggle({required this.value, required this.onChanged});

  final FulfilmentType value;
  final ValueChanged<FulfilmentType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FulfilmentOption(
          label: LocaleKeys.delivery.tr(),
          selected: value == FulfilmentType.delivery,
          onTap: () => onChanged(FulfilmentType.delivery),
        ),
        const SizedBox(width: 12),
        _FulfilmentOption(
          label: LocaleKeys.self_pickup.tr(),
          selected: value == FulfilmentType.selfPickup,
          onTap: () => onChanged(FulfilmentType.selfPickup),
        ),
      ],
    );
  }
}

class _FulfilmentOption extends StatelessWidget {
  const _FulfilmentOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? context.color(Palette.primary)
                : context.color(Palette.cardBackground),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.color(Palette.primary)),
          ),
          child: AppText(
            text: label,
            weight: FontWeight.w600,
            color: selected ? Colors.white : context.color(Palette.primary),
          ),
        ),
      ),
    );
  }
}

class _BillSummary extends StatelessWidget {
  const _BillSummary({required this.subtotal, required this.fee});

  final double subtotal;
  final double fee;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.color(Palette.cardBackground),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _row(context, LocaleKeys.subtotal.tr(), subtotal.asVnd),
          const SizedBox(height: 8),
          _row(context, LocaleKeys.delivery_fee.tr(), fee.asVnd),
          Divider(color: context.color(Palette.dividerColor), height: 24),
          _row(
            context,
            LocaleKeys.total.tr(),
            (subtotal + fee).asVnd,
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value,
      {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          text: label,
          weight: bold ? FontWeight.w700 : FontWeight.w400,
          color: bold
              ? context.color(Palette.primaryTextColor)
              : context.color(Palette.secondaryTextColor),
        ),
        AppText(
          text: value,
          weight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ],
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.total, required this.onCheckout});

  final double total;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: LocaleKeys.total.tr(),
                  size: 12,
                  color: context.color(Palette.secondaryTextColor),
                ),
                AppText(text: total.asVnd, size: 18, weight: FontWeight.w700),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppButton(
                title: LocaleKeys.checkout.tr(),
                onPressed: onCheckout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 64, color: context.color(Palette.hintTextColor)),
          const SizedBox(height: 16),
          AppText(
            text: LocaleKeys.cart_empty.tr(),
            color: context.color(Palette.secondaryTextColor),
          ),
        ],
      ),
    );
  }
}
