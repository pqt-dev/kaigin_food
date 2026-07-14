import '../../../domain/entities/dish.dart';

sealed class CartEvent {
  const CartEvent();
}

class LoadCart extends CartEvent {
  const LoadCart();
}

class AddDishToCart extends CartEvent {
  const AddDishToCart(this.dish);

  final Dish dish;
}

class ChangeCartQuantity extends CartEvent {
  const ChangeCartQuantity(this.dish, this.delta);

  final Dish dish;
  final int delta;
}

class RemoveFromCart extends CartEvent {
  const RemoveFromCart(this.dish);

  final Dish dish;
}

class ClearCart extends CartEvent {
  const ClearCart();
}
