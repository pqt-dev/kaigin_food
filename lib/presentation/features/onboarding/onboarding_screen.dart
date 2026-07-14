import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text.dart';
import '../../extensions/build_context_x.dart';
import '../../theme/app_theme_extension.dart';
import 'onboarding_cubit.dart';

class _OnboardingPage {
  const _OnboardingPage(this.icon, this.titleKey, this.bodyKey);

  final IconData icon;
  final String titleKey;
  final String bodyKey;
}

const _pages = <_OnboardingPage>[
  _OnboardingPage(
    Icons.volunteer_activism_outlined,
    LocaleKeys.onboarding_title_1,
    LocaleKeys.onboarding_body_1,
  ),
  _OnboardingPage(
    Icons.restaurant_outlined,
    LocaleKeys.onboarding_title_2,
    LocaleKeys.onboarding_body_2,
  ),
  _OnboardingPage(
    Icons.delivery_dining_outlined,
    LocaleKeys.onboarding_title_3,
    LocaleKeys.onboarding_body_3,
  ),
];

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(getIt(), getIt()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      context.read<OnboardingCubit>().complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.primaryBackground),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _OnboardingPageView(page: _pages[i]),
              ),
            ),
            _Dots(count: _pages.length, index: _index),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AppButton(
                title: LocaleKeys.get_started.tr(),
                width: double.infinity,
                onPressed: _next,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.read<OnboardingCubit>().complete(),
              child: AppText(
                text: LocaleKeys.already_signed_up.tr(),
                color: context.color(Palette.secondaryTextColor),
                size: 13,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: context.color(Palette.primary).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              page.icon,
              size: 84,
              color: context.color(Palette.primary),
            ),
          ),
          const SizedBox(height: 40),
          AppText(
            text: page.titleKey.tr(),
            size: 22,
            weight: FontWeight.w700,
            color: context.color(Palette.primary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          AppText(
            text: page.bodyKey.tr(),
            size: 15,
            height: 1.5,
            color: context.color(Palette.secondaryTextColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? context.color(Palette.primary)
                : context.color(Palette.dividerColor),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
