import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/core/dish_category.dart';

part 'dish_model.freezed.dart';
part 'dish_model.g.dart';

@freezed
abstract class DishModel with _$DishModel {
  const factory DishModel({
    required String id,
    required String kitchenId,
    required String name,
    required String description,
    required double price,
    required String imageAsset,
    required bool isVeg,
    required DishCategory category,
  }) = _DishModel;

  factory DishModel.fromJson(Map<String, dynamic> json) =>
      _$DishModelFromJson(json);
}
