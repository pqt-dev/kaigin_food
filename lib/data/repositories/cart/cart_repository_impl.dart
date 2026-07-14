import 'package:injectable/injectable.dart';

import '../../../domain/core/result.dart';
import '../../../domain/entities/cart_item.dart';
import '../../../domain/repositories/cart/cart_repository.dart';
import '../../datasource/cart/cart_datasource.dart';
import '../../mappers/cart_mapper.dart';

@LazySingleton(as: CartRepository)
class CartRepositoryImpl implements CartRepository {
  final CartDatasource datasource;

  CartRepositoryImpl(this.datasource);

  @override
  Future<Result<List<CartItem>>> loadCart() async {
    final result = await datasource.read();
    return switch (result) {
      Success(:final value) =>
        Success(value.map((e) => e.toEntity()).toList()),
      Failure(:final error) => Failure(error),
    };
  }

  @override
  Future<Result<void>> saveCart(List<CartItem> items) {
    return datasource.write(items.map((e) => e.toModel()).toList());
  }
}
