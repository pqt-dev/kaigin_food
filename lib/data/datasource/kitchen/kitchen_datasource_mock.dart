import 'package:injectable/injectable.dart';

import '../../../core/constants/mock_assets.dart';
import '../../../domain/core/dish_category.dart';
import '../../../domain/core/app_error.dart';
import '../../../domain/core/result.dart';
import '../../models/dish/dish_model.dart';
import '../../models/kitchen/kitchen_model.dart';
import 'kitchen_datasource.dart';

/// In-memory sample data standing in for a real backend.
@LazySingleton(as: KitchenDatasource)
class KitchenDatasourceMock implements KitchenDatasource {
  static const _latency = Duration(milliseconds: 600);

  @override
  Future<Result<List<KitchenModel>>> fetchNearbyKitchens() async {
    await Future<void>.delayed(_latency);
    return Success(_kitchens);
  }

  @override
  Future<Result<KitchenModel>> fetchKitchen(String id) async {
    await Future<void>.delayed(_latency);
    final match = _kitchens.where((k) => k.id == id).toList();
    if (match.isEmpty) {
      return const Failure(UnexpectedError(message: 'Kitchen not found'));
    }
    return Success(match.first);
  }

  @override
  Future<Result<List<DishModel>>> fetchMenu(String kitchenId) async {
    await Future<void>.delayed(_latency);
    return Success(_menus[kitchenId] ?? const []);
  }

  static const _kitchens = <KitchenModel>[
    KitchenModel(
      id: 'k1',
      name: 'Bếp Cô Ba',
      imageAsset: MockAssets.kitchenSpread,
      rating: 4.6,
      ratingCount: 320,
      distanceKm: 1.8,
      deliveryTimeMinutes: 30,
      isPureVeg: false,
      isOpen: true,
      cuisineTags: ['Cơm nhà', 'Món Nam'],
    ),
    KitchenModel(
      id: 'k2',
      name: 'Cơm Tấm Dì Bảy',
      imageAsset: MockAssets.mealsThali,
      rating: 4.4,
      ratingCount: 512,
      distanceKm: 2.5,
      deliveryTimeMinutes: 35,
      isPureVeg: false,
      isOpen: true,
      cuisineTags: ['Cơm tấm', 'Món Nam'],
    ),
    KitchenModel(
      id: 'k3',
      name: 'Bếp Chay An Nhiên',
      imageAsset: MockAssets.dishSalad,
      rating: 4.8,
      ratingCount: 210,
      distanceKm: 1.1,
      deliveryTimeMinutes: 25,
      isPureVeg: true,
      isOpen: true,
      cuisineTags: ['Món chay', 'Thuần chay'],
    ),
    KitchenModel(
      id: 'k4',
      name: 'Quán Bún Cô Tấm',
      imageAsset: MockAssets.dishSnacks,
      rating: 4.3,
      ratingCount: 178,
      distanceKm: 2.0,
      deliveryTimeMinutes: 30,
      isPureVeg: false,
      isOpen: true,
      cuisineTags: ['Bún', 'Phở'],
    ),
    KitchenModel(
      id: 'k5',
      name: 'Bếp Nhà Hà Nội',
      imageAsset: MockAssets.dishCurry,
      rating: 4.1,
      ratingCount: 96,
      distanceKm: 3.6,
      deliveryTimeMinutes: 45,
      isPureVeg: false,
      isOpen: false,
      cuisineTags: ['Món Bắc', 'Đặc sản'],
    ),
  ];

  static final Map<String, List<DishModel>> _menus = {
    for (final k in _kitchens) k.id: _menuFor(k.id),
  };

  static List<DishModel> _menuFor(String kitchenId) => [
    DishModel(
      id: '${kitchenId}_d1',
      kitchenId: kitchenId,
      name: 'Gỏi cuốn tôm thịt',
      description: 'Bánh tráng cuốn tôm, thịt, bún và rau thơm, chấm mắm nêm.',
      price: 30000,
      imageAsset: MockAssets.dishSnacks,
      isVeg: false,
      category: DishCategory.snacks,
    ),
    DishModel(
      id: '${kitchenId}_d2',
      kitchenId: kitchenId,
      name: 'Chả giò rế',
      description: 'Chả giò cuốn bánh rế, chiên giòn, nhân thịt và mộc nhĩ.',
      price: 35000,
      imageAsset: MockAssets.dishSnacks,
      isVeg: false,
      category: DishCategory.snacks,
    ),
    DishModel(
      id: '${kitchenId}_d3',
      kitchenId: kitchenId,
      name: 'Cơm tấm sườn bì chả',
      description: 'Cơm tấm với sườn nướng, bì, chả trứng và mỡ hành.',
      price: 45000,
      imageAsset: MockAssets.mealsThali,
      isVeg: false,
      category: DishCategory.meals,
    ),
    DishModel(
      id: '${kitchenId}_d4',
      kitchenId: kitchenId,
      name: 'Phở bò tái nạm',
      description: 'Phở bò nước dùng ninh xương, tái nạm mềm, kèm rau thơm.',
      price: 50000,
      imageAsset: MockAssets.dishCurry,
      isVeg: false,
      category: DishCategory.meals,
    ),
    DishModel(
      id: '${kitchenId}_d5',
      kitchenId: kitchenId,
      name: 'Đậu hũ sốt cà chua',
      description: 'Đậu hũ non sốt cà chua, món chay thanh đạm ăn với cơm.',
      price: 35000,
      imageAsset: MockAssets.dishCurry,
      isVeg: true,
      category: DishCategory.meals,
    ),
    DishModel(
      id: '${kitchenId}_d6',
      kitchenId: kitchenId,
      name: 'Chè ba màu',
      description: 'Chè đậu đỏ, đậu xanh, nước cốt dừa và thạch mát lạnh.',
      price: 20000,
      imageAsset: MockAssets.dishSalad,
      isVeg: true,
      category: DishCategory.specials,
    ),
    DishModel(
      id: '${kitchenId}_d7',
      kitchenId: kitchenId,
      name: 'Cà phê sữa đá',
      description: 'Cà phê phin đậm đà pha sữa đặc, thêm đá.',
      price: 25000,
      imageAsset: MockAssets.dishSalad,
      isVeg: true,
      category: DishCategory.specials,
    ),
  ];
}
