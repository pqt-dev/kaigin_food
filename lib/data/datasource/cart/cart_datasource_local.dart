import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../domain/core/app_error.dart';
import '../../../domain/core/result.dart';
import '../../models/cart/cart_item_model.dart';
import 'cart_datasource.dart';

@LazySingleton(as: CartDatasource)
class CartDatasourceLocal implements CartDatasource {
  final SharedPreferences preferences;
  final Logger logger;

  CartDatasourceLocal(this.preferences, this.logger);

  @override
  Future<Result<List<CartItemModel>>> read() async {
    try {
      final raw = preferences.getString(StorageKeys.cartKey);
      if (raw == null || raw.isEmpty) return const Success(<CartItemModel>[]);
      final decoded = jsonDecode(raw) as List<dynamic>;
      final items = decoded
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Success(items);
    } catch (e, stackTrace) {
      logger.e('Failed to read cart', error: e, stackTrace: stackTrace);
      return Failure(ParsingError(cause: e, stackTrace: stackTrace));
    }
  }

  @override
  Future<Result<void>> write(List<CartItemModel> items) async {
    try {
      final raw = jsonEncode(items.map((e) => e.toJson()).toList());
      await preferences.setString(StorageKeys.cartKey, raw);
      return const Success<void>(null);
    } catch (e, stackTrace) {
      logger.e('Failed to persist cart', error: e, stackTrace: stackTrace);
      return Failure(UnexpectedError(cause: e, stackTrace: stackTrace));
    }
  }
}
