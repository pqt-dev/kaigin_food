import 'package:injectable/injectable.dart';

import '../../../domain/core/app_error.dart';
import '../../../domain/core/result.dart';
import '../../models/auth/auth_user_model.dart';
import 'auth_datasource.dart';

/// Fake auth backend. Accepts any phone with a 4+ character password, and a
/// fixed OTP of `1234`.
@LazySingleton(as: AuthDatasource)
class AuthDatasourceMock implements AuthDatasource {
  static const _latency = Duration(milliseconds: 700);
  static const validOtp = '1234';

  /// The account created by the most recent [signUp], awaiting OTP confirmation.
  AuthUserModel? _pendingUser;

  @override
  Future<Result<AuthUserModel>> login({
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    if (password.length < 4) {
      return const Failure(AuthError(message: 'Invalid phone or password'));
    }
    return Success(
      AuthUserModel(
        id: 'u_$phone',
        name: 'Nguyễn Minh Anh',
        phone: phone,
        email: 'minhanh@kaiginfood.app',
      ),
    );
  }

  @override
  Future<Result<AuthUserModel>> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final user = AuthUserModel(
      id: 'u_$phone',
      name: name,
      phone: phone,
      email: email,
    );
    _pendingUser = user;
    return Success(user);
  }

  @override
  Future<Result<AuthUserModel>> verifyOtp(String code) async {
    await Future<void>.delayed(_latency);
    if (code != validOtp) {
      return const Failure(AuthError(message: 'Incorrect verification code'));
    }
    final user = _pendingUser;
    if (user == null) {
      return const Failure(UnexpectedError(message: 'No sign-up in progress'));
    }
    _pendingUser = null;
    return Success(user);
  }
}
