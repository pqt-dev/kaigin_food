import '../../core/result.dart';
import '../../entities/auth_user.dart';

abstract class AuthRepository {
  Future<Result<AuthUser>> login({
    required String phone,
    required String password,
  });

  Future<Result<AuthUser>> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  });

  /// Confirms the OTP for the account created during sign-up.
  Future<Result<AuthUser>> verifyOtp(String code);

  Future<Result<void>> logout();

  /// The currently persisted session, or `null` when signed out.
  Future<Result<AuthUser?>> currentUser();
}
