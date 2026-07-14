import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/error/app_error_message.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text.dart';
import '../../extensions/build_context_x.dart';
import '../../theme/app_theme_extension.dart';
import 'auth_cubit.dart';
import 'auth_state.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(getIt(), getIt()),
      child: const _VerifyOtpView(),
    );
  }
}

class _VerifyOtpView extends StatefulWidget {
  const _VerifyOtpView();

  @override
  State<_VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<_VerifyOtpView> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().verifyOtp(_code.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    // On success the SessionManager marks the user as logged in, and the
    // router redirect carries them to the home shell — no manual navigation.
    return Scaffold(
      backgroundColor: context.color(Palette.primaryBackground),
      appBar: AppBarView(
        title: LocaleKeys.verify_otp.tr(),
        backgroundColor: context.color(Palette.primaryBackground),
      ),
      body: SafeArea(
        child: BlocListener<AuthCubit, AuthState>(
          listenWhen: (_, s) => s is AuthFailure,
          listener: (context, state) {
            if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.error.localizedMessage)),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(
                  text: LocaleKeys.verify_otp_subtitle.tr(),
                  color: context.color(Palette.secondaryTextColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 32,
                    letterSpacing: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: '••••',
                  ),
                ),
                const SizedBox(height: 8),
                AppText(
                  text: LocaleKeys.otp_hint.tr(),
                  size: 12,
                  color: context.color(Palette.hintTextColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final loading = state is AuthLoading;
                    return AppButton(
                      title: loading
                          ? LocaleKeys.please_wait.tr()
                          : LocaleKeys.verify.tr(),
                      width: double.infinity,
                      onPressed: loading ? null : () => _submit(context),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {},
                    child: AppText(
                      text: LocaleKeys.resend_otp.tr(),
                      size: 13,
                      color: context.color(Palette.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
