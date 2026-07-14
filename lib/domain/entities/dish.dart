import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/dish_category.dart';

part 'dish.freezed.dart';

/// A single menu item offered by a [Kitchen].
@freezed
abstract class Dish with _$Dish {
  const factory Dish({
    required String id,
    required String kitchenId,
    required String name,
    required String description,
    required double price,
    required String imageAsset,
    required bool isVeg,
    required DishCategory category,
  }) = _Dish;
}
