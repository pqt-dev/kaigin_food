import '../../core/result.dart';

abstract class OnboardingRepository {
  Future<Result<bool>> hasSeenOnboarding();

  Future<Result<void>> markSeen();
}
