import '../../core/result.dart';
import '../../entities/cart_item.dart';

abstract class CartRepository {
  Future<Result<List<CartItem>>> loadCart();

  Future<Result<void>> saveCart(List<CartItem> items);
}
