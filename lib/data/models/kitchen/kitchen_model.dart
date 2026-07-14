import 'package:freezed_annotation/freezed_annotation.dart';

part 'kitchen_model.freezed.dart';
part 'kitchen_model.g.dart';

@freezed
abstract class KitchenModel with _$KitchenModel {
  const factory KitchenModel({
    required String id,
    required String name,
    required String imageAsset,
    required double rating,
    required int ratingCount,
    required double distanceKm,
    required int deliveryTimeMinutes,
    required bool isPureVeg,
    required bool isOpen,
    @Default(<String>[]) List<String> cuisineTags,
  }) = _KitchenModel;

  factory KitchenModel.fromJson(Map<String, dynamic> json) =>
      _$KitchenModelFromJson(json);
}
