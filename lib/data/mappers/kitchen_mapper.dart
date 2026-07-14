import '../../domain/entities/kitchen.dart';
import '../models/kitchen/kitchen_model.dart';

extension KitchenModelX on KitchenModel {
  Kitchen toEntity() => Kitchen(
    id: id,
    name: name,
    imageAsset: imageAsset,
    rating: rating,
    ratingCount: ratingCount,
    distanceKm: distanceKm,
    deliveryTimeMinutes: deliveryTimeMinutes,
    isPureVeg: isPureVeg,
    isOpen: isOpen,
    cuisineTags: cuisineTags,
  );
}

extension KitchenEntityX on Kitchen {
  KitchenModel toModel() => KitchenModel(
    id: id,
    name: name,
    imageAsset: imageAsset,
    rating: rating,
    ratingCount: ratingCount,
    distanceKm: distanceKm,
    deliveryTimeMinutes: deliveryTimeMinutes,
    isPureVeg: isPureVeg,
    isOpen: isOpen,
    cuisineTags: cuisineTags,
  );
}
