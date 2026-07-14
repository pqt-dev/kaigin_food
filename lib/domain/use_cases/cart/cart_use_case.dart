import 'package:injectable/injectable.dart';

import '../../core/result.dart';
import '../../entities/cart_item.dart';
import '../../entities/dish.dart';
import '../../repositories/cart/cart_repository.dart';

/// Owns the cart's mutation rules (quantity merging, removal, clearing) and
/// persists every change through [CartRepository].
///
/// Each mutation takes the current line items, computes the next state, and —
/// on a successful save — returns the updated list so the bloc can emit it.
@lazySingleton
class CartUseCase {
  final CartRepository _repository;

  CartUseCase(this._repository);

  Future<Result<List<CartItem>>> loadItems() => _repository.loadCart();

  /// Adds one unit of [dish], merging with an existing line if present.
  Future<Result<List<CartItem>>> addDish(
    List<CartItem> current,
    Dish dish,
  ) => _persist(_changeQuantity(current, dish, 1));

  /// Applies [delta] to the quantity of [dish]; a line dropping to zero (or
  /// below) is removed entirely.
  Future<Result<List<CartItem>>> changeQuantity(
    List<CartItem> current,
    Dish dish,
    int delta,
  ) => _persist(_changeQuantity(current, dish, delta));

  Future<Result<List<CartItem>>> removeDish(
    List<CartItem> current,
    Dish dish,
  ) => _persist(current.where((item) => item.dish.id != dish.id).toList());

  Future<Result<List<CartItem>>> clear() => _persist(const []);

  List<CartItem> _changeQuantity(List<CartItem> current, Dish dish, int delta) {
    final items = List<CartItem>.of(current);
    final index = items.indexWhere((item) => item.dish.id == dish.id);
    if (index == -1) {
      if (delta <= 0) return items;
      return [...items, CartItem(dish: dish, quantity: delta)];
    }
    final nextQuantity = items[index].quantity + delta;
    if (nextQuantity <= 0) {
      items.removeAt(index);
      return items;
    }
    items[index] = items[index].copyWith(quantity: nextQuantity);
    return items;
  }

  Future<Result<List<CartItem>>> _persist(List<CartItem> items) async {
    final result = await _repository.saveCart(items);
    return switch (result) {
      Success() => Success(items),
      Failure(:final error) => Failure(error),
    };
  }
}
