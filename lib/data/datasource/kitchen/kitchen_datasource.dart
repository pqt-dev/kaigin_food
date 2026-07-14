import '../../../domain/core/result.dart';
import '../../models/dish/dish_model.dart';
import '../../models/kitchen/kitchen_model.dart';

/// Source of kitchens and their menus.
///
/// The current implementation is an in-memory mock; swap in a remote
/// implementation backed by [ApiClient] without touching the repository.
abstract class KitchenDatasource {
  Future<Result<List<KitchenModel>>> fetchNearbyKitchens();

  Future<Result<KitchenModel>> fetchKitchen(String id);

  Future<Result<List<DishModel>>> fetchMenu(String kitchenId);
}
