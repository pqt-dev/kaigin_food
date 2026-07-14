import 'package:injectable/injectable.dart';

import '../../core/result.dart';
import '../../repositories/onboarding/onboarding_repository.dart';

@lazySingleton
class OnboardingUseCase {
  final OnboardingRepository _repository;

  OnboardingUseCase(this._repository);

  Future<Result<bool>> hasSeenOnboarding() => _repository.hasSeenOnboarding();

  Future<Result<void>> markSeen() => _repository.markSeen();
}
