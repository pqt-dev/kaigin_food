import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../domain/core/dish_category.dart';
import '../../../domain/entities/dish.dart';
import '../../../domain/entities/kitchen.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/error/app_error_message.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/rating_badge.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/money_x.dart';
import '../../router/app_routes.dart';
import '../../theme/app_theme_extension.dart';
import '../cart/cart_bloc.dart';
import '../cart/cart_state.dart';
import 'kitchen_menu_cubit.dart';
import 'kitchen_menu_state.dart';
import 'widget/dish_tile.dart';

class KitchenMenuScreen extends StatelessWidget {
  const KitchenMenuScreen({super.key, required this.kitchenId});

  final String kitchenId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => KitchenMenuCubit(getIt())..load(kitchenId),
      child: const _KitchenMenuView(),
    );
  }
}

class _KitchenMenuView extends StatelessWidget {
  const _KitchenMenuView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.scaffoldBackground),
      body: BlocBuilder<KitchenMenuCubit, KitchenMenuState>(
        builder: (context, state) {
          return switch (state) {
            KitchenMenuInitial() || KitchenMenuLoading() => const Center(
              child: AppLoader(),
            ),
            KitchenMenuError(:final error) => Center(
              child: AppText(text: error.localizedMessage),
            ),
            KitchenMenuData(:final kitchen, :final dishes) => _MenuContent(
              kitchen: kitchen,
              dishes: dishes,
            ),
          };
        },
      ),
      bottomNavigationBar: const _ViewCartBar(),
    );
  }
}

class _MenuContent extends StatelessWidget {
  const _MenuContent({required this.kitchen, required this.dishes});

  final Kitchen kitchen;
  final List<Dish> dishes;

  static const _tabs = <DishCategory?>[
    null,
    DishCategory.snacks,
    DishCategory.meals,
    DishCategory.specials,
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: context.color(Palette.primary),
            foregroundColor: Colors.white,
            title: AppText(
              text: kitchen.name,
              size: 16,
              weight: FontWeight.w600,
              color: Colors.white,
            ),
            centerTitle: true,
          ),
          SliverToBoxAdapter(child: _KitchenHeader(kitchen: kitchen)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                isScrollable: true,
                labelColor: context.color(Palette.primary),
                unselectedLabelColor: context.color(Palette.secondaryTextColor),
                indicatorColor: context.color(Palette.primary),
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: LocaleKeys.category_all.tr()),
                  Tab(text: LocaleKeys.category_snacks.tr()),
                  Tab(text: LocaleKeys.category_meals.tr()),
                  Tab(text: LocaleKeys.category_specials.tr()),
                ],
              ),
              context.color(Palette.scaffoldBackground),
            ),
          ),
        ],
        body: TabBarView(
          children: _tabs.map((category) {
            final filtered = category == null
                ? dishes
                : dishes.where((d) => d.category == category).toList();
            return _DishList(dishes: filtered);
          }).toList(),
        ),
      ),
    );
  }
}

class _DishList extends StatelessWidget {
  const _DishList({required this.dishes});

  final List<Dish> dishes;

  @override
  Widget build(BuildContext context) {
    if (dishes.isEmpty) {
      return Center(
        child: AppText(
          text: LocaleKeys.no_dishes.tr(),
          color: context.color(Palette.secondaryTextColor),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: dishes.length,
      separatorBuilder: (_, _) =>
          Divider(color: context.color(Palette.dividerColor), height: 1),
      itemBuilder: (context, i) => DishTile(dish: dishes[i]),
    );
  }
}

class _KitchenHeader extends StatelessWidget {
  const _KitchenHeader({required this.kitchen});

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.color(Palette.primary),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.color(Palette.cardBackground),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                kitchen.imageAsset,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: kitchen.name,
                    size: 17,
                    weight: FontWeight.w700,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    text: kitchen.cuisineTags.join(' • '),
                    size: 12,
                    color: context.color(Palette.secondaryTextColor),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingBadge(rating: kitchen.rating),
                      const SizedBox(width: 8),
                      AppText(
                        text:
                            '${kitchen.deliveryTimeMinutes} ${LocaleKeys.minutes.tr()} • ${kitchen.distanceKm} ${LocaleKeys.km_away.tr()}',
                        size: 11,
                        color: context.color(Palette.secondaryTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewCartBar extends StatelessWidget {
  const _ViewCartBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state.itemCount == 0) return const SizedBox.shrink();
        return SafeArea(
          child: GestureDetector(
            onTap: () => context.go(AppRoutes.cart),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: context.color(Palette.primary),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    text:
                        '${state.itemCount} ${LocaleKeys.items.tr()} • ${state.total.asVnd}',
                    color: Colors.white,
                    weight: FontWeight.w700,
                  ),
                  Row(
                    children: [
                      AppText(
                        text: LocaleKeys.view_cart.tr(),
                        color: Colors.white,
                        weight: FontWeight.w700,
                      ),
                      const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar, this.background);

  final TabBar tabBar;
  final Color background;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: background, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar || oldDelegate.background != background;
}
