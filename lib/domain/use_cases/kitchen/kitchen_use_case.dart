import 'package:injectable/injectable.dart';

import '../../core/result.dart';
import '../../entities/dish.dart';
import '../../entities/kitchen.dart';
import '../../repositories/kitchen/kitchen_repository.dart';

@lazySingleton
class KitchenUseCase {
  final KitchenRepository _repository;

  KitchenUseCase(this._repository);

  Future<Result<List<Kitchen>>> fetchNearbyKitchens() =>
      _repository.fetchNearbyKitchens();

  Future<Result<Kitchen>> fetchKitchen(String id) =>
      _repository.fetchKitchen(id);

  Future<Result<List<Dish>>> fetchMenu(String kitchenId) =>
      _repository.fetchMenu(kitchenId);
}
