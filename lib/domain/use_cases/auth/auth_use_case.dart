import 'package:injectable/injectable.dart';

import '../../core/result.dart';
import '../../entities/auth_user.dart';
import '../../repositories/auth/auth_repository.dart';

@lazySingleton
class AuthUseCase {
  final AuthRepository _repository;

  AuthUseCase(this._repository);

  Future<Result<AuthUser>> login({
    required String phone,
    required String password,
  }) => _repository.login(phone: phone, password: password);

  Future<Result<AuthUser>> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) => _repository.signUp(
    name: name,
    phone: phone,
    email: email,
    password: password,
  );

  Future<Result<AuthUser>> verifyOtp(String code) =>
      _repository.verifyOtp(code);

  Future<Result<void>> logout() => _repository.logout();

  Future<Result<AuthUser?>> currentUser() => _repository.currentUser();
}
