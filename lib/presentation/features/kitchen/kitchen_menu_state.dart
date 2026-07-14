import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/core/app_error.dart';
import '../../../domain/entities/dish.dart';
import '../../../domain/entities/kitchen.dart';

part 'kitchen_menu_state.freezed.dart';

@freezed
sealed class KitchenMenuState with _$KitchenMenuState {
  const factory KitchenMenuState.initial() = KitchenMenuInitial;
  const factory KitchenMenuState.loading() = KitchenMenuLoading;
  const factory KitchenMenuState.data(Kitchen kitchen, List<Dish> dishes) =
      KitchenMenuData;
  const factory KitchenMenuState.error(AppError error) = KitchenMenuError;
}
