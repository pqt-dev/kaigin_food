import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/core/result.dart';
import '../../../domain/use_cases/kitchen/kitchen_use_case.dart';
import 'kitchen_menu_state.dart';

class KitchenMenuCubit extends Cubit<KitchenMenuState> {
  final KitchenUseCase _useCase;

  KitchenMenuCubit(this._useCase) : super(const KitchenMenuState.initial());

  Future<void> load(String kitchenId) async {
    emit(const KitchenMenuState.loading());

    final kitchenResult = await _useCase.fetchKitchen(kitchenId);
    if (isClosed) return;
    if (kitchenResult case Failure(:final error)) {
      emit(KitchenMenuState.error(error));
      return;
    }

    final menuResult = await _useCase.fetchMenu(kitchenId);
    if (isClosed) return;
    switch ((kitchenResult, menuResult)) {
      case (Success(value: final kitchen), Success(value: final dishes)):
        emit(KitchenMenuState.data(kitchen, dishes));
      case (_, Failure(:final error)):
        emit(KitchenMenuState.error(error));
      case (Failure(:final error), _):
        emit(KitchenMenuState.error(error));
    }
  }
}
