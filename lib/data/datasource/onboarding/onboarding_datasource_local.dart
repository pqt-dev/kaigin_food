import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../domain/core/app_error.dart';
import '../../../domain/core/result.dart';
import 'onboarding_datasource.dart';

@LazySingleton(as: OnboardingDatasource)
class OnboardingDatasourceLocal implements OnboardingDatasource {
  final SharedPreferences preferences;
  final Logger logger;

  OnboardingDatasourceLocal(this.preferences, this.logger);

  @override
  Future<Result<bool>> hasSeenOnboarding() async {
    return Success(preferences.getBool(StorageKeys.onboardingSeenKey) ?? false);
  }

  @override
  Future<Result<void>> markSeen() async {
    try {
      await preferences.setBool(StorageKeys.onboardingSeenKey, true);
      return const Success<void>(null);
    } catch (e, stackTrace) {
      logger.e('Failed to persist onboarding flag',
          error: e, stackTrace: stackTrace);
      return Failure(UnexpectedError(cause: e, stackTrace: stackTrace));
    }
  }
}
