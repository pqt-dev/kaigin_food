import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/session/session_manager.dart';
import '../../../domain/core/result.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/use_cases/auth/auth_use_case.dart';

/// Holds the signed-in user for the profile tab. `null` while loading or when
/// signed out.
class ProfileCubit extends Cubit<AuthUser?> {
  final AuthUseCase _useCase;
  final SessionManager _session;

  ProfileCubit(this._useCase, this._session) : super(null);

  Future<void> load() async {
    final result = await _useCase.currentUser();
    if (isClosed) return;
    if (result case Success(:final value)) {
      emit(value);
    }
  }

  Future<void> logout() async {
    await _useCase.logout();
    // The router observes the session and redirects to the auth flow.
    _session.setLoggedIn(false);
  }
}
