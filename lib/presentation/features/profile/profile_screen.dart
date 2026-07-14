import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_text.dart';
import '../../extensions/build_context_x.dart';
import '../../theme/app_theme_extension.dart';
import '../../theme/theme_cubit.dart';
import 'profile_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(getIt(), getIt())..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.light => LocaleKeys.theme_light.tr(),
    ThemeMode.dark => LocaleKeys.theme_dark.tr(),
    ThemeMode.system => LocaleKeys.theme_system.tr(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color(Palette.scaffoldBackground),
      appBar: AppBarView(
        title: LocaleKeys.profile.tr(),
        canBack: false,
        backgroundColor: context.color(Palette.primary),
        titleColor: Colors.white,
      ),
      body: ListView(
        children: [
          BlocBuilder<ProfileCubit, AuthUser?>(
            builder: (context, user) => _ProfileHeader(user: user),
          ),
          const SizedBox(height: 12),
          _SettingTile(
            icon: Icons.language,
            label: LocaleKeys.language.tr(),
            trailing: DropdownButton<Locale>(
              value: context.locale,
              underline: const SizedBox.shrink(),
              onChanged: (locale) {
                if (locale != null) context.setLocale(locale);
              },
              items: context.supportedLocales
                  .map((locale) => DropdownMenuItem(
                        value: locale,
                        child: Text(locale.languageCode.toUpperCase()),
                      ))
                  .toList(),
            ),
          ),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) => _SettingTile(
              icon: Icons.dark_mode_outlined,
              label: LocaleKeys.theme.tr(),
              trailing: DropdownButton<ThemeMode>(
                value: mode,
                underline: const SizedBox.shrink(),
                onChanged: (newMode) {
                  if (newMode != null) {
                    context.read<ThemeCubit>().setTheme(newMode);
                  }
                },
                items: ThemeMode.values
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(_themeLabel(m)),
                        ))
                    .toList(),
              ),
            ),
          ),
          _SettingTile(
            icon: Icons.notifications_none,
            label: LocaleKeys.notifications.tr(),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          _SettingTile(
            icon: Icons.info_outline,
            label: LocaleKeys.about_us.tr(),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _SettingTile(
            icon: Icons.logout,
            label: LocaleKeys.logout.tr(),
            iconColor: context.color(Palette.errorColor),
            onTap: () => context.read<ProfileCubit>().logout(),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.color(Palette.primary),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white,
            child: Icon(Icons.person,
                size: 36, color: context.color(Palette.primary)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: user?.name ?? '—',
                  size: 18,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
                const SizedBox(height: 4),
                AppText(
                  text: user?.phone ?? '',
                  size: 13,
                  color: Colors.white70,
                ),
                AppText(
                  text: user?.email ?? '',
                  size: 13,
                  color: Colors.white70,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: context.color(Palette.cardBackground),
      leading: Icon(icon, color: iconColor ?? context.color(Palette.primary)),
      title: AppText(text: label, size: 15),
      trailing: trailing,
    );
  }
}
