import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/session/session_manager.dart';
import '../../../domain/use_cases/onboarding/onboarding_use_case.dart';

/// Emits `true` once onboarding has been completed (persisted + reflected in
/// the [SessionManager] so the router advances to the auth flow).
class OnboardingCubit extends Cubit<bool> {
  final OnboardingUseCase _useCase;
  final SessionManager _session;

  OnboardingCubit(this._useCase, this._session) : super(false);

  Future<void> complete() async {
    await _useCase.markSeen();
    _session.completeOnboarding();
    if (isClosed) return;
    emit(true);
  }
}
