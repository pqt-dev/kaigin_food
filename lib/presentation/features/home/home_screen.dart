import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/error/app_error_message.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_text.dart';
import '../../extensions/build_context_x.dart';
import '../../router/app_routes.dart';
import '../../theme/app_theme_extension.dart';
import 'home_cubit.dart';
import 'home_state.dart';
import 'widget/kitchen_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(getIt())..loadKitchens(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.scaffoldBackground),
      body: Column(
        children: [
          const _HomeHeader(),
          const _CategoryChips(),
          Expanded(
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                return switch (state) {
                  HomeInitial() || HomeLoading() =>
                    const Center(child: AppLoader()),
                  HomeError(:final error) =>
                    _ErrorView(message: error.localizedMessage),
                  HomeData(:final kitchens) => RefreshIndicator(
                    onRefresh: () => context.read<HomeCubit>().loadKitchens(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      itemCount: kitchens.length,
                      itemBuilder: (context, i) {
                        final kitchen = kitchens[i];
                        return KitchenCard(
                          kitchen: kitchen,
                          onTap: () =>
                              context.push(AppRoutes.kitchenInHome(kitchen.id)),
                        );
                      },
                    ),
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final primary = context.color(Palette.primary);
    return Container(
      color: primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          text: LocaleKeys.deliver_to.tr(),
                          size: 11,
                          color: Colors.white70,
                        ),
                        Row(
                          children: [
                            const AppText(
                              text: '128 Nguyễn Trãi, Q.1',
                              size: 15,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Colors.white, size: 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search,
                        color: context.color(Palette.hintTextColor)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: LocaleKeys.search_hint.tr(),
                          hintStyle: TextStyle(
                            color: context.color(Palette.hintTextColor),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatefulWidget {
  const _CategoryChips();

  @override
  State<_CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<_CategoryChips> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final labels = [
      LocaleKeys.category_all.tr(),
      LocaleKeys.category_snacks.tr(),
      LocaleKeys.category_meals.tr(),
      LocaleKeys.category_specials.tr(),
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final selected = i == _selected;
          return GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? context.color(Palette.primary)
                    : context.color(Palette.cardBackground),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.color(Palette.dividerColor)),
              ),
              child: AppText(
                text: labels[i],
                size: 13,
                weight: FontWeight.w600,
                color: selected
                    ? Colors.white
                    : context.color(Palette.secondaryTextColor),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sentiment_dissatisfied,
                size: 48, color: context.color(Palette.hintTextColor)),
            const SizedBox(height: 12),
            AppText(text: message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.read<HomeCubit>().loadKitchens(),
              child: AppText(
                text: LocaleKeys.retry.tr(),
                color: context.color(Palette.primary),
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
