class AppRoutes {
  // Full-screen flows (outside the bottom-nav shell).
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const verifyOtp = '/verify-otp';

  // Bottom-nav branches.
  static const home = '/home';
  static const orders = '/orders';
  static const cart = '/cart';
  static const profile = '/profile';

  // Nested under the home branch.
  static const kitchen = 'kitchen/:id';
  static String kitchenInHome(String id) => '/home/kitchen/$id';
}
