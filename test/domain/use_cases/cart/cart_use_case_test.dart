import 'package:flutter_test/flutter_test.dart';
import 'package:kaiginfood/domain/core/app_error.dart';
import 'package:kaiginfood/domain/core/dish_category.dart';
import 'package:kaiginfood/domain/core/result.dart';
import 'package:kaiginfood/domain/entities/cart_item.dart';
import 'package:kaiginfood/domain/entities/dish.dart';
import 'package:kaiginfood/domain/repositories/cart/cart_repository.dart';
import 'package:kaiginfood/domain/use_cases/cart/cart_use_case.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'cart_use_case_test.mocks.dart';

@GenerateNiceMocks([MockSpec<CartRepository>()])
void main() {
  late MockCartRepository repository;
  late CartUseCase useCase;

  Dish dish(String id) => Dish(
    id: id,
    kitchenId: 'k1',
    name: 'Dish $id',
    description: '',
    price: 100,
    imageAsset: '',
    isVeg: true,
    category: DishCategory.meals,
  );

  setUpAll(() {
    provideDummy<Result<void>>(const Success<void>(null));
    provideDummy<Result<List<CartItem>>>(const Success(<CartItem>[]));
  });

  setUp(() {
    repository = MockCartRepository();
    useCase = CartUseCase(repository);
    when(repository.saveCart(any)).thenAnswer((_) async => const Success<void>(null));
  });

  test('addDish adds a new line with quantity 1 and persists', () async {
    final result = await useCase.addDish(const [], dish('1'));

    final items = (result as Success<List<CartItem>>).value;
    expect(items.length, 1);
    expect(items.first.quantity, 1);
    verify(repository.saveCart(any)).called(1);
  });

  test('addDish merges the quantity of an existing dish', () async {
    final current = [CartItem(dish: dish('1'), quantity: 1)];

    final result = await useCase.addDish(current, dish('1'));

    final items = (result as Success<List<CartItem>>).value;
    expect(items.length, 1);
    expect(items.first.quantity, 2);
  });

  test('changeQuantity removes a line when it drops to zero', () async {
    final current = [CartItem(dish: dish('1'), quantity: 1)];

    final result = await useCase.changeQuantity(current, dish('1'), -1);

    expect((result as Success<List<CartItem>>).value, isEmpty);
  });

  test('clear empties the cart', () async {
    final result = await useCase.clear();
    expect((result as Success<List<CartItem>>).value, isEmpty);
  });

  test('propagates a Failure when persistence fails', () async {
    when(repository.saveCart(any))
        .thenAnswer((_) async => const Failure(UnexpectedError()));

    final result = await useCase.addDish(const [], dish('1'));

    expect(result, isA<Failure>());
  });
}
