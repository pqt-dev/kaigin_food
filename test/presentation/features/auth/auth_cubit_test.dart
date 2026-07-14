import 'package:flutter_test/flutter_test.dart';
import 'package:kaiginfood/core/session/session_manager.dart';
import 'package:kaiginfood/domain/core/app_error.dart';
import 'package:kaiginfood/domain/core/result.dart';
import 'package:kaiginfood/domain/entities/auth_user.dart';
import 'package:kaiginfood/domain/use_cases/auth/auth_use_case.dart';
import 'package:kaiginfood/presentation/features/auth/auth_cubit.dart';
import 'package:kaiginfood/presentation/features/auth/auth_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'auth_cubit_test.mocks.dart';

@GenerateNiceMocks([MockSpec<AuthUseCase>()])
void main() {
  late MockAuthUseCase useCase;
  late SessionManager session;
  late AuthCubit cubit;

  const user = AuthUser(id: 'u1', name: 'Foodie', phone: '123', email: 'a@b.c');

  setUpAll(() => provideDummy<Result<AuthUser>>(const Success(user)));

  setUp(() {
    useCase = MockAuthUseCase();
    session = SessionManager();
    cubit = AuthCubit(useCase, session);
  });

  tearDown(() => cubit.close());

  test('login success emits AuthSuccess and opens the session', () async {
    when(useCase.login(phone: anyNamed('phone'), password: anyNamed('password')))
        .thenAnswer((_) async => const Success(user));

    await cubit.login(phone: '123', password: 'secret');

    expect(cubit.state, isA<AuthSuccess>());
    expect(session.isLoggedIn, isTrue);
  });

  test('login failure emits AuthFailure and leaves the session closed', () async {
    when(useCase.login(phone: anyNamed('phone'), password: anyNamed('password')))
        .thenAnswer((_) async => const Failure(AuthError()));

    await cubit.login(phone: '123', password: 'x');

    expect(cubit.state, isA<AuthFailure>());
    expect(session.isLoggedIn, isFalse);
  });

  test('signUp success does not open the session (awaits OTP)', () async {
    when(useCase.signUp(
      name: anyNamed('name'),
      phone: anyNamed('phone'),
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => const Success(user));

    await cubit.signUp(name: 'A', phone: '1', email: 'a@b.c', password: 'secret');

    expect(cubit.state, isA<AuthSuccess>());
    expect(session.isLoggedIn, isFalse);
  });
}
