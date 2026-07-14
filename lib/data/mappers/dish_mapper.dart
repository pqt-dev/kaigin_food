import '../../domain/entities/dish.dart';
import '../models/dish/dish_model.dart';

extension DishModelX on DishModel {
  Dish toEntity() => Dish(
    id: id,
    kitchenId: kitchenId,
    name: name,
    description: description,
    price: price,
    imageAsset: imageAsset,
    isVeg: isVeg,
    category: category,
  );
}

extension DishEntityX on Dish {
  DishModel toModel() => DishModel(
    id: id,
    kitchenId: kitchenId,
    name: name,
    description: description,
    price: price,
    imageAsset: imageAsset,
    isVeg: isVeg,
    category: category,
  );
}
