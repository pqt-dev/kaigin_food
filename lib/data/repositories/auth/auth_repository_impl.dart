import 'package:injectable/injectable.dart';

import '../../../domain/core/result.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/repositories/auth/auth_repository.dart';
import '../../datasource/auth/auth_datasource.dart';
import '../../datasource/auth/auth_session_datasource.dart';
import '../../mappers/auth_user_mapper.dart';
import '../../models/auth/auth_user_model.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthDatasource remote;
  final AuthSessionDatasource session;

  AuthRepositoryImpl(this.remote, this.session);

  @override
  Future<Result<AuthUser>> login({
    required String phone,
    required String password,
  }) async {
    final result = await remote.login(phone: phone, password: password);
    return _persistAndMap(result);
  }

  @override
  Future<Result<AuthUser>> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    // Sign-up does not open a session yet — the account is confirmed via OTP.
    final result = await remote.signUp(
      name: name,
      phone: phone,
      email: email,
      password: password,
    );
    return switch (result) {
      Success(:final value) => Success(value.toEntity()),
      Failure(:final error) => Failure(error),
    };
  }

  @override
  Future<Result<AuthUser>> verifyOtp(String code) async {
    final result = await remote.verifyOtp(code);
    return _persistAndMap(result);
  }

  @override
  Future<Result<void>> logout() => session.clear();

  @override
  Future<Result<AuthUser?>> currentUser() async {
    final result = await session.read();
    return switch (result) {
      Success(:final value) => Success(value?.toEntity()),
      Failure(:final error) => Failure(error),
    };
  }

  /// On a successful auth call, persist the session before returning the user.
  Future<Result<AuthUser>> _persistAndMap(Result<AuthUserModel> result) async {
    switch (result) {
      case Success(:final value):
        final saved = await session.write(value);
        return switch (saved) {
          Success() => Success(value.toEntity()),
          Failure(:final error) => Failure(error),
        };
      case Failure(:final error):
        return Failure(error);
    }
  }
}
