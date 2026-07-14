import '../../domain/entities/cart_item.dart';
import '../models/cart/cart_item_model.dart';
import 'dish_mapper.dart';

extension CartItemModelX on CartItemModel {
  CartItem toEntity() => CartItem(dish: dish.toEntity(), quantity: quantity);
}

extension CartItemEntityX on CartItem {
  CartItemModel toModel() =>
      CartItemModel(dish: dish.toModel(), quantity: quantity);
}
