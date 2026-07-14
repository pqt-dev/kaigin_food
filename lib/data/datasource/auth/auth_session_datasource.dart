import '../../../domain/core/result.dart';
import '../../models/auth/auth_user_model.dart';

/// Local persistence of the signed-in session.
abstract class AuthSessionDatasource {
  Future<Result<AuthUserModel?>> read();

  Future<Result<void>> write(AuthUserModel user);

  Future<Result<void>> clear();
}
