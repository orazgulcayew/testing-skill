import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/logout_dialog.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:coinalarm/features/main_navigation/presentation/widgets/user_avatar_widget.dart';
import 'package:coinalarm/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:coinalarm/features/settings/presentation/widgets/edit_profile_sheet.dart';
import 'package:coinalarm/features/settings/presentation/widgets/settings_section.dart';
import 'package:coinalarm/features/settings/presentation/widgets/settings_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

bool _isLocalUser(dynamic user) =>
    user.provider == null ||
    (user.provider as String).isEmpty ||
    (user.provider as String).toLowerCase() != 'google';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('settings.profile.title'.tr()),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.deleteAccountOtpSent &&
              state.user != null) {
            DeleteAccountOtpDialog.show(context, state.user!.email);
          }
        },
        child: ResponsiveLayout(
          mobile: _buildMobileLayout(context),
          tablet: _buildTabletLayout(context),
          desktop: _buildDesktopLayout(context),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return _buildContent(context);
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(context, user, brightness),
              const Gap(24),
              SettingsSection(
                title: 'settings.profile.sectionAccount'.tr(),
                children: [
                  SettingsTile(
                    leading: SvgIconWidget(
                      svgPath: CoinAlarmIcons.edit,
                      color: AppColors.primaryTextColor(brightness),
                    ),
                    title: 'settings.profile.editProfile'.tr(),
                    subtitle: 'settings.profile.editProfileSubtitle'.tr(),
                    trailing: SvgIconWidget(
                      svgPath: CoinAlarmIcons.chevronRight,
                      color: AppColors.iconColor(brightness),
                    ),
                    onTap: () => EditProfileSheet.show(context, user),
                  ),
                  if (_isLocalUser(user)) ...[
                    SettingsTile(
                      leading: SvgIconWidget(
                        svgPath: CoinAlarmIcons.lock,
                        color: AppColors.primaryTextColor(brightness),
                      ),
                      title: 'settings.profile.changePassword'.tr(),
                      subtitle: 'settings.profile.changePasswordSubtitle'.tr(),
                      trailing: SvgIconWidget(
                        svgPath: CoinAlarmIcons.chevronRight,
                        color: AppColors.iconColor(brightness),
                      ),
                      onTap: () => context.push(
                            '/profile/change-password',
                            extra: {'email': user.email},
                          ),
                    ),
                  ],
                  SettingsTile(
                    leading: SvgIconWidget(
                      svgPath: CoinAlarmIcons.devices,
                      color: AppColors.primaryTextColor(brightness),
                    ),
                    title: 'settings.profile.sessions'.tr(),
                    subtitle: 'settings.profile.sessionsSubtitle'.tr(),
                    trailing: SvgIconWidget(
                      svgPath: CoinAlarmIcons.chevronRight,
                      color: AppColors.iconColor(brightness),
                    ),
                    onTap: () => context.push('/profile/sessions'),
                  ),
                  SettingsTile(
                    leading: const SvgIconWidget(
                      svgPath: CoinAlarmIcons.logout,
                      color: AppColors.error,
                    ),
                    title: 'settings.account.logout'.tr(),
                    subtitle: 'settings.account.logoutSubtitle'.tr(),
                    trailing: SvgIconWidget(
                      svgPath: CoinAlarmIcons.chevronRight,
                      color: AppColors.iconColor(brightness),
                    ),
                    onTap: () => LogoutDialog.show(context),
                  ),
                  SettingsTile(
                    leading: const SvgIconWidget(
                      svgPath: CoinAlarmIcons.delete,
                      color: AppColors.error,
                    ),
                    title: 'settings.profile.deleteAccount'.tr(),
                    subtitle: 'settings.profile.deleteAccountSubtitle'.tr(),
                    showDivider: false,
                    isDestructive: true,
                    trailing: SvgIconWidget(
                      svgPath: CoinAlarmIcons.chevronRight,
                      color: AppColors.iconColor(brightness),
                    ),
                    onTap: () => DeleteAccountDialog.show(context),
                  ),
                ],
              ),
              const Gap(32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    dynamic user,
    Brightness brightness,
  ) {
    return Container(
      padding: context.responsivePadding(
          mobile: const EdgeInsets.all(12),
          tablet: const EdgeInsets.all(20),
          desktop: const EdgeInsets.all(24)),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor(brightness),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.dividerColor(brightness),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          UserAvatarWidget(user: user, size: 72),
          const Gap(20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTextColor(brightness),
                      ),
                ),
                const Gap(4),
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryTextColor(brightness),
                      ),
                ),
                if (user.provider != null && user.provider!.isNotEmpty) ...[
                  const Gap(8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.neutralColor200(brightness),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      user.provider!.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondaryTextColor(brightness),
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
