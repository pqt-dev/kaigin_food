import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/core/app_error.dart';
import '../../../domain/entities/cart_item.dart';

part 'cart_state.freezed.dart';

enum CartStatus { initial, loading, ready, error }

@freezed
abstract class CartState with _$CartState {
  const CartState._();

  const factory CartState({
    @Default(<CartItem>[]) List<CartItem> items,
    @Default(CartStatus.initial) CartStatus status,
    AppError? error,
  }) = _CartState;

  double get total => items.total;

  int get itemCount => items.itemCount;

  /// Current quantity of the dish with [dishId] in the cart (0 if absent).
  int quantityOf(String dishId) {
    for (final item in items) {
      if (item.dish.id == dishId) return item.quantity;
    }
    return 0;
  }
}
