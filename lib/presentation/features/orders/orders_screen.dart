import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../generated/locale_keys.g.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_text.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/money_x.dart';
import '../../theme/app_theme_extension.dart';

class _MockOrder {
  const _MockOrder(this.kitchen, this.statusKey, this.total, this.items);

  final String kitchen;
  final String statusKey;
  final double total;
  final String items;
}

const _orders = <_MockOrder>[
  _MockOrder('Bếp Cô Ba', LocaleKeys.order_status_packed, 95000,
      'Cơm tấm sườn bì chả, Gỏi cuốn tôm thịt'),
  _MockOrder('Cơm Tấm Dì Bảy', LocaleKeys.order_status_ready, 45000,
      'Cơm tấm sườn bì chả'),
  _MockOrder('Quán Bún Cô Tấm', LocaleKeys.order_status_delivered, 50000,
      'Phở bò tái nạm'),
];

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.scaffoldBackground),
      appBar: AppBarView(
        title: LocaleKeys.your_orders.tr(),
        canBack: false,
        backgroundColor: context.color(Palette.primary),
        titleColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        itemBuilder: (context, i) => _OrderCard(order: _orders[i]),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final _MockOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.color(Palette.cardBackground),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: AppText(
                  text: order.kitchen,
                  size: 15,
                  weight: FontWeight.w700,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _StatusChip(labelKey: order.statusKey),
            ],
          ),
          const SizedBox(height: 6),
          AppText(
            text: order.items,
            size: 12,
            color: context.color(Palette.secondaryTextColor),
          ),
          const SizedBox(height: 8),
          AppText(
            text: '${LocaleKeys.total.tr()}: ${order.total.asVnd}',
            size: 13,
            weight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.labelKey});

  final String labelKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.color(Palette.primary).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        text: labelKey.tr(),
        size: 11,
        weight: FontWeight.w600,
        color: context.color(Palette.primaryDark),
      ),
    );
  }
}
