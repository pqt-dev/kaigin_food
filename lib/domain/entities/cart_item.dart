import 'package:freezed_annotation/freezed_annotation.dart';

import 'dish.dart';

part 'cart_item.freezed.dart';

/// A [Dish] together with the quantity the customer added to their cart.
@freezed
abstract class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required Dish dish,
    required int quantity,
  }) = _CartItem;

  /// Price for this line (unit price × quantity).
  double get lineTotal => dish.price * quantity;
}

extension CartItemListX on List<CartItem> {
  /// Grand total across every line in the cart.
  double get total => fold(0, (sum, item) => sum + item.lineTotal);

  /// Total number of dishes (summed quantities), used for the cart badge.
  int get itemCount => fold(0, (sum, item) => sum + item.quantity);
}
