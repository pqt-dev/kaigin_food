import 'package:freezed_annotation/freezed_annotation.dart';

part 'kitchen.freezed.dart';

/// A home kitchen the customer can order from.
@freezed
abstract class Kitchen with _$Kitchen {
  const factory Kitchen({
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
  }) = _Kitchen;
}
