import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/error/app_error_message.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../extensions/build_context_x.dart';
import '../../router/app_routes.dart';
import '../../theme/app_theme_extension.dart';
import 'auth_cubit.dart';
import 'auth_state.dart';
import 'widget/brand_wordmark.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(getIt(), getIt()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    context
        .read<AuthCubit>()
        .login(phone: _phone.text.trim(), password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.primaryBackground),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: BrandWordmark()),
                const SizedBox(height: 32),
                AppText(
                  text: LocaleKeys.welcome_back.tr(),
                  size: 22,
                  weight: FontWeight.w700,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _phone,
                  hintText: LocaleKeys.phone_number.tr(),
                  textInputType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  hintText: LocaleKeys.password.tr(),
                  isPassword: true,
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: AppText(
                      text: LocaleKeys.forgot_password.tr(),
                      size: 13,
                      color: context.color(Palette.secondaryTextColor),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final loading = state is AuthLoading;
                    return AppButton(
                      title: loading
                          ? LocaleKeys.please_wait.tr()
                          : LocaleKeys.login.tr(),
                      width: double.infinity,
                      onPressed: loading ? null : () => _submit(context),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      text: LocaleKeys.new_to_khaka.tr(),
                      size: 13,
                      color: context.color(Palette.secondaryTextColor),
                    ),
                    TextButton(
                      onPressed: () => context.push(AppRoutes.signup),
                      child: AppText(
                        text: LocaleKeys.sign_up_here.tr(),
                        size: 13,
                        weight: FontWeight.w600,
                        color: context.color(Palette.primary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
