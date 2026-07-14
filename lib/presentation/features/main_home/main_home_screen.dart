import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../generated/locale_keys.g.dart';
import '../../extensions/build_context_x.dart';
import '../../theme/app_theme_extension.dart';
import '../cart/cart_bloc.dart';
import '../cart/cart_event.dart';
import '../cart/cart_state.dart';

class MainHomeScreen extends StatelessWidget {
  const MainHomeScreen({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CartBloc(getIt())..add(const LoadCart()),
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: _BottomNav(navigationShell: navigationShell),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: [
        BottomNavigationBarItem(
          label: LocaleKeys.near_me.tr(context: context),
          icon: const Padding(
            padding: EdgeInsets.all(2.0),
            child: Icon(Icons.near_me_outlined),
          ),
          activeIcon: const Padding(
            padding: EdgeInsets.all(2.0),
            child: Icon(Icons.near_me),
          ),
        ),
        BottomNavigationBarItem(
          label: LocaleKeys.orders.tr(context: context),
          icon: const Padding(
            padding: EdgeInsets.all(2.0),
            child: Icon(Icons.receipt_long_outlined),
          ),
          activeIcon: const Padding(
            padding: EdgeInsets.all(2.0),
            child: Icon(Icons.receipt_long),
          ),
        ),
        BottomNavigationBarItem(
          label: LocaleKeys.cart.tr(context: context),
          icon: const _CartIcon(icon: Icons.shopping_cart_outlined),
          activeIcon: const _CartIcon(icon: Icons.shopping_cart),
        ),
        BottomNavigationBarItem(
          label: LocaleKeys.profile.tr(context: context),
          icon: const Padding(
            padding: EdgeInsets.all(2.0),
            child: Icon(Icons.person_outline),
          ),
          activeIcon: const Padding(
            padding: EdgeInsets.all(2.0),
            child: Icon(Icons.person),
          ),
        ),
      ],
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: context.color(Palette.primary),
      currentIndex: navigationShell.currentIndex,
      unselectedFontSize: 12,
      selectedFontSize: 12,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
      onTap: (int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
    );
  }
}

class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CartBloc, CartState, int>(
      selector: (state) => state.itemCount,
      builder: (context, count) {
        return Padding(
          padding: const EdgeInsets.all(2.0),
          child: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            backgroundColor: context.color(Palette.errorColor),
            child: Icon(icon),
          ),
        );
      },
    );
  }
}
