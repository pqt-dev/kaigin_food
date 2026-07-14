import 'package:injectable/injectable.dart';

import '../../../domain/core/result.dart';
import '../../../domain/entities/dish.dart';
import '../../../domain/entities/kitchen.dart';
import '../../../domain/repositories/kitchen/kitchen_repository.dart';
import '../../datasource/kitchen/kitchen_datasource.dart';
import '../../mappers/dish_mapper.dart';
import '../../mappers/kitchen_mapper.dart';

@LazySingleton(as: KitchenRepository)
class KitchenRepositoryImpl implements KitchenRepository {
  final KitchenDatasource datasource;

  KitchenRepositoryImpl(this.datasource);

  @override
  Future<Result<List<Kitchen>>> fetchNearbyKitchens() async {
    final result = await datasource.fetchNearbyKitchens();
    return switch (result) {
      Success(:final value) =>
        Success(value.map((e) => e.toEntity()).toList()),
      Failure(:final error) => Failure(error),
    };
  }

  @override
  Future<Result<Kitchen>> fetchKitchen(String id) async {
    final result = await datasource.fetchKitchen(id);
    return switch (result) {
      Success(:final value) => Success(value.toEntity()),
      Failure(:final error) => Failure(error),
    };
  }

  @override
  Future<Result<List<Dish>>> fetchMenu(String kitchenId) async {
    final result = await datasource.fetchMenu(kitchenId);
    return switch (result) {
      Success(:final value) =>
        Success(value.map((e) => e.toEntity()).toList()),
      Failure(:final error) => Failure(error),
    };
  }
}
