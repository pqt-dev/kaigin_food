import 'package:flutter_test/flutter_test.dart';
import 'package:kaiginfood/domain/core/app_error.dart';
import 'package:kaiginfood/domain/core/result.dart';
import 'package:kaiginfood/domain/entities/dish.dart';
import 'package:kaiginfood/domain/entities/kitchen.dart';
import 'package:kaiginfood/domain/use_cases/kitchen/kitchen_use_case.dart';
import 'package:kaiginfood/presentation/features/home/home_cubit.dart';
import 'package:kaiginfood/presentation/features/home/home_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'home_cubit_test.mocks.dart';

@GenerateNiceMocks([MockSpec<KitchenUseCase>()])
void main() {
  late MockKitchenUseCase useCase;
  late HomeCubit cubit;

  const kitchen = Kitchen(
    id: 'k1',
    name: 'Test Kitchen',
    imageAsset: '',
    rating: 4.5,
    ratingCount: 10,
    distanceKm: 1.0,
    deliveryTimeMinutes: 20,
    isPureVeg: true,
    isOpen: true,
  );

  setUpAll(() {
    provideDummy<Result<List<Kitchen>>>(const Success(<Kitchen>[]));
    provideDummy<Result<Kitchen>>(const Success(kitchen));
    provideDummy<Result<List<Dish>>>(const Success(<Dish>[]));
  });

  setUp(() {
    useCase = MockKitchenUseCase();
    cubit = HomeCubit(useCase);
  });

  tearDown(() => cubit.close());

  test('loadKitchens emits HomeData on success', () async {
    when(useCase.fetchNearbyKitchens())
        .thenAnswer((_) async => const Success([kitchen]));

    await cubit.loadKitchens();

    expect(cubit.state, isA<HomeData>());
    expect((cubit.state as HomeData).kitchens, [kitchen]);
  });

  test('loadKitchens emits HomeError on failure', () async {
    when(useCase.fetchNearbyKitchens())
        .thenAnswer((_) async => const Failure(NetworkError()));

    await cubit.loadKitchens();

    expect(cubit.state, isA<HomeError>());
  });
}
