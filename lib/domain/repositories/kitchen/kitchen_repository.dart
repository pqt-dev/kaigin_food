import '../../core/result.dart';
import '../../entities/dish.dart';
import '../../entities/kitchen.dart';

abstract class KitchenRepository {
  Future<Result<List<Kitchen>>> fetchNearbyKitchens();

  Future<Result<Kitchen>> fetchKitchen(String id);

  Future<Result<List<Dish>>> fetchMenu(String kitchenId);
}
