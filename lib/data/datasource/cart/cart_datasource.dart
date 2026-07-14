import '../../../domain/core/result.dart';
import '../../models/cart/cart_item_model.dart';

abstract class CartDatasource {
  Future<Result<List<CartItemModel>>> read();

  Future<Result<void>> write(List<CartItemModel> items);
}
