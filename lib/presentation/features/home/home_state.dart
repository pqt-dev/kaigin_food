import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/core/app_error.dart';
import '../../../domain/entities/kitchen.dart';

part 'home_state.freezed.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.initial() = HomeInitial;
  const factory HomeState.loading() = HomeLoading;
  const factory HomeState.data(List<Kitchen> kitchens) = HomeData;
  const factory HomeState.error(AppError error) = HomeError;
}
