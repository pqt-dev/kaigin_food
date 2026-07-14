import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Reactive, in-memory view of the two flags the router gates on: whether the
/// user has completed onboarding and whether a session is active.
///
/// It is hydrated once at startup from the persisted repositories and updated
/// by the onboarding/auth flows. `GoRouter` listens to it (as a
/// [Listenable]) and re-evaluates its `redirect` whenever it changes, so
/// persistence stays in the data layer while navigation stays reactive.
@lazySingleton
class SessionManager extends ChangeNotifier {
  bool _onboardingSeen = false;
  bool _isLoggedIn = false;

  bool get onboardingSeen => _onboardingSeen;
  bool get isLoggedIn => _isLoggedIn;

  void hydrate({required bool onboardingSeen, required bool isLoggedIn}) {
    _onboardingSeen = onboardingSeen;
    _isLoggedIn = isLoggedIn;
    notifyListeners();
  }

  void completeOnboarding() {
    if (_onboardingSeen) return;
    _onboardingSeen = true;
    notifyListeners();
  }

  void setLoggedIn(bool value) {
    if (_isLoggedIn == value) return;
    _isLoggedIn = value;
    notifyListeners();
  }
}
