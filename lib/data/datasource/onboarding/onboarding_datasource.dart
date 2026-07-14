import '../../../domain/core/result.dart';

abstract class OnboardingDatasource {
  Future<Result<bool>> hasSeenOnboarding();

  Future<Result<void>> markSeen();
}
