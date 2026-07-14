import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaiginfood/presentation/theme/app_theme.dart';

import 'generated/codegen_loader.g.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/locale_constants.dart';
import 'core/di/injection.dart';
import 'core/session/session_manager.dart';
import 'domain/core/result.dart';
import 'domain/use_cases/auth/auth_use_case.dart';
import 'domain/use_cases/onboarding/onboarding_use_case.dart';
import 'presentation/router/app_router.dart';
import 'presentation/theme/theme_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Required before runApp: initializes the device locale that
  // EasyLocalization falls back to when no startLocale is set.
  await EasyLocalization.ensureInitialized();
  await configureDependencies();
  await _hydrateSession();
  runApp(
    EasyLocalization(
      supportedLocales: const [
        LocaleConstants.enUS,
        LocaleConstants.viVN,
        LocaleConstants.jaJP,
      ],
      path: AppConstants.assetTranslationPath,
      fallbackLocale: LocaleConstants.enUS,
      assetLoader: const CodegenLoader(),
      // No startLocale: follow the device language, falling back to en-US.
      child: const MyApp(),
    ),
  );
}

/// Loads the persisted onboarding/session flags into the [SessionManager] so
/// the router's first redirect lands on the correct screen.
Future<void> _hydrateSession() async {
  final seenResult = await getIt<OnboardingUseCase>().hasSeenOnboarding();
  final userResult = await getIt<AuthUseCase>().currentUser();

  final seen = switch (seenResult) {
    Success(:final value) => value,
    Failure() => false,
  };
  final loggedIn = switch (userResult) {
    Success(:final value) => value != null,
    Failure() => false,
  };

  getIt<SessionManager>().hydrate(onboardingSeen: seen, isLoggedIn: loggedIn);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(getIt())..loadTheme(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
