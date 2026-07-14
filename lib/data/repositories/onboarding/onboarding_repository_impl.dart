import 'package:injectable/injectable.dart';

import '../../../domain/core/result.dart';
import '../../../domain/repositories/onboarding/onboarding_repository.dart';
import '../../datasource/onboarding/onboarding_datasource.dart';

@LazySingleton(as: OnboardingRepository)
class OnboardingRepositoryImpl implements OnboardingRepository {
  final OnboardingDatasource datasource;

  OnboardingRepositoryImpl(this.datasource);

  @override
  Future<Result<bool>> hasSeenOnboarding() => datasource.hasSeenOnboarding();

  @override
  Future<Result<void>> markSeen() => datasource.markSeen();
}
