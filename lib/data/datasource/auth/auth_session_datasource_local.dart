import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../domain/core/app_error.dart';
import '../../../domain/core/result.dart';
import '../../models/auth/auth_user_model.dart';
import 'auth_session_datasource.dart';

@LazySingleton(as: AuthSessionDatasource)
class AuthSessionDatasourceLocal implements AuthSessionDatasource {
  final SharedPreferences preferences;
  final Logger logger;

  AuthSessionDatasourceLocal(this.preferences, this.logger);

  @override
  Future<Result<AuthUserModel?>> read() async {
    try {
      final raw = preferences.getString(StorageKeys.authUserKey);
      if (raw == null || raw.isEmpty) return const Success(null);
      final user = AuthUserModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return Success(user);
    } catch (e, stackTrace) {
      logger.e('Failed to read session', error: e, stackTrace: stackTrace);
      return Failure(ParsingError(cause: e, stackTrace: stackTrace));
    }
  }

  @override
  Future<Result<void>> write(AuthUserModel user) async {
    try {
      await preferences.setString(
        StorageKeys.authUserKey,
        jsonEncode(user.toJson()),
      );
      return const Success<void>(null);
    } catch (e, stackTrace) {
      logger.e('Failed to persist session', error: e, stackTrace: stackTrace);
      return Failure(UnexpectedError(cause: e, stackTrace: stackTrace));
    }
  }

  @override
  Future<Result<void>> clear() async {
    try {
      await preferences.remove(StorageKeys.authUserKey);
      return const Success<void>(null);
    } catch (e, stackTrace) {
      logger.e('Failed to clear session', error: e, stackTrace: stackTrace);
      return Failure(UnexpectedError(cause: e, stackTrace: stackTrace));
    }
  }
}
