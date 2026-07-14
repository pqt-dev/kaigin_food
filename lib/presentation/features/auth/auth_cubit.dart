import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/session/session_manager.dart';
import '../../../domain/core/result.dart';
import '../../../domain/use_cases/auth/auth_use_case.dart';
import 'auth_state.dart';

/// Drives the login / sign-up / OTP flows.
///
/// A successful [login] or [verifyOtp] opens the session (via
/// [SessionManager]), which the router observes to leave the auth flow.
/// [signUp] deliberately does not open a session — the account is confirmed
/// on the following OTP screen.
class AuthCubit extends Cubit<AuthState> {
  final AuthUseCase _useCase;
  final SessionManager _session;

  AuthCubit(this._useCase, this._session) : super(const AuthState.initial());

  Future<void> login({required String phone, required String password}) async {
    emit(const AuthState.loading());
    final result = await _useCase.login(phone: phone, password: password);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        _session.setLoggedIn(true);
        emit(AuthState.success(value));
      case Failure(:final error):
        emit(AuthState.failure(error));
    }
  }

  Future<void> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    emit(const AuthState.loading());
    final result = await _useCase.signUp(
      name: name,
      phone: phone,
      email: email,
      password: password,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(AuthState.success(value));
      case Failure(:final error):
        emit(AuthState.failure(error));
    }
  }

  Future<void> verifyOtp(String code) async {
    emit(const AuthState.loading());
    final result = await _useCase.verifyOtp(code);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        _session.setLoggedIn(true);
        emit(AuthState.success(value));
      case Failure(:final error):
        emit(AuthState.failure(error));
    }
  }
}
