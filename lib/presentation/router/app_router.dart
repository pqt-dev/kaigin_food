import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../core/session/session_manager.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/auth/verify_otp_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/home/home_screen.dart';
import '../features/kitchen/kitchen_menu_screen.dart';
import '../features/main_home/main_home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/profile/profile_screen.dart';
import 'app_routes.dart';

class AppRouter {
  static final SessionManager _session = getIt<SessionManager>();

  static final router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: _session,
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (context, state) => const VerifyOtpScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainHomeScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.kitchen,
                    builder: (context, state) => KitchenMenuScreen(
                      kitchenId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cart,
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  /// Gate the app on the two persisted flags: onboarding completion and an
  /// active session.
  static String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    final onOnboarding = location == AppRoutes.onboarding;
    final onAuth = location == AppRoutes.login ||
        location == AppRoutes.signup ||
        location == AppRoutes.verifyOtp;

    if (!_session.onboardingSeen) {
      return onOnboarding ? null : AppRoutes.onboarding;
    }

    if (!_session.isLoggedIn) {
      return onAuth ? null : AppRoutes.login;
    }

    // Signed in: keep the user out of the onboarding/auth flow.
    if (onOnboarding || onAuth) return AppRoutes.home;
    return null;
  }
}
