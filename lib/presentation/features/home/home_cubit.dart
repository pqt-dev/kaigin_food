import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/core/result.dart';
import '../../../domain/use_cases/kitchen/kitchen_use_case.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final KitchenUseCase _useCase;

  HomeCubit(this._useCase) : super(const HomeState.initial());

  Future<void> loadKitchens() async {
    emit(const HomeState.loading());
    final result = await _useCase.fetchNearbyKitchens();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(HomeState.data(value));
      case Failure(:final error):
        emit(HomeState.error(error));
    }
  }
}
