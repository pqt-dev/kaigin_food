import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/core/result.dart';
import '../../../domain/entities/cart_item.dart';
import '../../../domain/use_cases/cart/cart_use_case.dart';
import '../../core/bloc/event_transformers.dart';
import 'cart_event.dart';
import 'cart_state.dart';

/// App-scoped cart state. Mutations run through [sequential] so rapid taps on
/// the quantity steppers can't read stale state and drop an update.
class CartBloc extends Bloc<CartEvent, CartState> {
  final CartUseCase _useCase;

  CartBloc(this._useCase) : super(const CartState()) {
    on<LoadCart>(_onLoad);
    on<AddDishToCart>(_onAdd, transformer: sequential());
    on<ChangeCartQuantity>(_onChangeQuantity, transformer: sequential());
    on<RemoveFromCart>(_onRemove, transformer: sequential());
    on<ClearCart>(_onClear, transformer: sequential());
  }

  Future<void> _onLoad(LoadCart event, Emitter<CartState> emit) async {
    emit(state.copyWith(status: CartStatus.loading));
    _emitResult(await _useCase.loadItems(), emit);
  }

  Future<void> _onAdd(AddDishToCart event, Emitter<CartState> emit) async {
    _emitResult(await _useCase.addDish(state.items, event.dish), emit);
  }

  Future<void> _onChangeQuantity(
    ChangeCartQuantity event,
    Emitter<CartState> emit,
  ) async {
    _emitResult(
      await _useCase.changeQuantity(state.items, event.dish, event.delta),
      emit,
    );
  }

  Future<void> _onRemove(RemoveFromCart event, Emitter<CartState> emit) async {
    _emitResult(await _useCase.removeDish(state.items, event.dish), emit);
  }

  Future<void> _onClear(ClearCart event, Emitter<CartState> emit) async {
    _emitResult(await _useCase.clear(), emit);
  }

  void _emitResult(Result<List<CartItem>> result, Emitter<CartState> emit) {
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(items: value, status: CartStatus.ready, error: null));
      case Failure(:final error):
        emit(state.copyWith(status: CartStatus.error, error: error));
    }
  }
}
