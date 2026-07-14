import '../../../domain/core/result.dart';
import '../../models/auth/auth_user_model.dart';

/// Remote authentication calls (mocked in this skeleton).
abstract class AuthDatasource {
  Future<Result<AuthUserModel>> login({
    required String phone,
    required String password,
  });

  Future<Result<AuthUserModel>> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  });

  Future<Result<AuthUserModel>> verifyOtp(String code);
}
