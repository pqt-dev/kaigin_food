import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/core/app_error.dart';
import '../../../domain/entities/auth_user.dart';

part 'auth_state.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthInitial;
  const factory AuthState.loading() = AuthLoading;
  const factory AuthState.success(AuthUser user) = AuthSuccess;
  const factory AuthState.failure(AppError error) = AuthFailure;
}
