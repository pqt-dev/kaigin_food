import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/error/app_error_message.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../extensions/build_context_x.dart';
import '../../router/app_routes.dart';
import '../../theme/app_theme_extension.dart';
import 'auth_cubit.dart';
import 'auth_state.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(getIt(), getIt()),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().signUp(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocaleKeys.field_required.tr();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.primaryBackground),
      appBar: AppBarView(
        title: LocaleKeys.create_account.tr(),
        backgroundColor: context.color(Palette.primaryBackground),
      ),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listenWhen: (_, s) => s is AuthFailure || s is AuthSuccess,
          listener: (context, state) {
            if (state is AuthSuccess) {
              context.push(AppRoutes.verifyOtp);
            } else if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.error.localizedMessage)),
              );
            }
          },
          builder: (context, state) {
            final loading = state is AuthLoading;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppText(
                      text: LocaleKeys.create_account_subtitle.tr(),
                      color: context.color(Palette.secondaryTextColor),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _name,
                      hintText: LocaleKeys.name.tr(),
                      prefixIcon: const Icon(Icons.person_outline),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phone,
                      hintText: LocaleKeys.phone_number.tr(),
                      textInputType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      prefixIcon: const Icon(Icons.phone_outlined),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _email,
                      hintText: LocaleKeys.email_address.tr(),
                      textInputType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _password,
                      hintText: LocaleKeys.password.tr(),
                      isPassword: true,
                      prefixIcon: const Icon(Icons.lock_outline),
                      validator: (v) => (v == null || v.length < 4)
                          ? LocaleKeys.password_too_short.tr()
                          : null,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      title: loading
                          ? LocaleKeys.please_wait.tr()
                          : LocaleKeys.sign_up.tr(),
                      width: double.infinity,
                      onPressed: loading ? null : () => _submit(context),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
