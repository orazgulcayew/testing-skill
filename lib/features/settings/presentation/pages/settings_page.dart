import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/presentation/widgets/language_switcher.dart';
import 'package:coinalarm/core/presentation/widgets/logout_dialog.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/core/presentation/widgets/theme_switcher.dart';
import 'package:coinalarm/core/router/app_router.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_registry.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:coinalarm/features/main_navigation/presentation/widgets/user_avatar_widget.dart';
import 'package:coinalarm/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:coinalarm/features/settings/presentation/widgets/settings_section.dart';
import 'package:coinalarm/features/settings/presentation/widgets/settings_tile.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// import 'package:package_info_plus/package_info_plus.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _appVersion;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = '${packageInfo.version}+(${packageInfo.buildNumber})';
      });
    } catch (e) {
      // Fallback in case of error
      setState(() {
        _appVersion = '1.0.0';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('settings.page.title'.tr()),
      ),
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(context),
        tablet: _buildTabletLayout(context),
        desktop: _buildDesktopLayout(context),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Account Section
          SettingsSection(
            title: 'settings.sections.account'.tr(),
            children: [
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state.user != null) {
                    return SettingsTile(
                      leading: UserAvatarWidget(
                        user: state.user!,
                        size: 36,
                      ),
                      title: state.user!.displayName,
                      subtitle: state.user!.email,
                      trailing: SvgIconWidget(
                        svgPath: CoinAlarmIcons.chevronRight,
                        color: AppColors.iconColor(brightness),
                      ),
                      onTap: () => context.push('/profile-details'),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state.user != null) {
                    return SettingsTile(
                      leading: SvgIconWidget(
                          svgPath: CoinAlarmIcons.crown,
                          color: AppColors.primaryTextColor(brightness)),
                      title: state.user!.subscription?.plan?.name ?? 'Free',
                      subtitle: _getSubscriptionSubtitle(
                          state.user!.subscription,
                          state.user!.subscription?.status ??
                              SubscriptionStatus.expired),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                  state.user!.subscription?.status ??
                                      SubscriptionStatus.expired),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Gap(8),
                          SvgIconWidget(
                            svgPath: CoinAlarmIcons.chevronRight,
                            color: AppColors.iconColor(brightness),
                          ),
                        ],
                      ),
                      onTap: () {
                        appRouter.push('/subscription');
                      },
                    );
                  }

                  return SettingsTile(
                    leading: SvgIconWidget(
                        svgPath: CoinAlarmIcons.crown,
                        color: AppColors.primaryTextColor(brightness)),
                    title: 'Subscription',
                    subtitle: 'Manage your subscription',
                    trailing: SvgIconWidget(
                        svgPath: CoinAlarmIcons.chevronRight,
                        color: AppColors.iconColor(brightness)),
                    onTap: () {
                      appRouter.push('/subscription');
                    },
                  );
                },
              ),
              SettingsTile(
                leading: const SvgIconWidget(
                  svgPath: CoinAlarmIcons.logout,
                  color: AppColors.error,
                ),
                title: 'settings.account.logout'.tr(),
                showDivider: false,
                subtitle: 'settings.account.logoutSubtitle'.tr(),
                onTap: () {
                  _showLogoutDialog(context);
                },
              ),
            ],
          ),

          const Gap(24),
          // Appearance Section
          SettingsSection(
            title: 'settings.sections.appearance'.tr(),
            children: [
              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  final themeMode = state.settings.themeMode;
                  return SettingsTile(
                    leading: SvgIconWidget(
                      svgPath: CoinAlarmIcons.theme,
                      color: AppColors.primaryTextColor(brightness),
                    ),
                    title: 'settings.appearance.theme'.tr(),
                    subtitle: _getThemeModeLabel(themeMode),
                    trailing: const ThemeSwitcher(),
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final languageCode = context.locale.languageCode;
                  final currentLanguage = LanguageSwitcher.languages.firstWhere(
                    (lang) => lang['code'] == languageCode,
                    orElse: () => LanguageSwitcher.languages[0],
                  );
                  return SettingsTile(
                    leading: SvgIconWidget(
                        svgPath: CoinAlarmIcons.globe,
                        color: AppColors.primaryTextColor(brightness)),
                    title: 'Language',
                    subtitle: currentLanguage['name'],
                    trailing: const LanguageSwitcher(),
                    showDivider: false,
                    onTap: () {
                      LanguageSwitcher.showLanguageSelector(context);
                    },
                  );
                },
              ),
            ],
          ),

          const Gap(24),

          // Notifications Section
          // SettingsSection(
          //   title: 'settings.sections.notifications'.tr(),
          //   children: [
          //     BlocBuilder<SettingsBloc, SettingsState>(
          //       builder: (context, state) {
          //         return SettingsTile(
          //           leading: SvgIconWidget(
          //             svgPath: CoinAlarmIcons.bell,
          //             color: AppColors.primaryTextColor(brightness),
          //           ),
          //           title: 'Sound Notifications',
          //           subtitle: 'Play sound when alerts trigger',
          //           trailing: Switch(
          //             value: state.settings.soundNotificationsEnabled,
          //             onChanged: (value) {
          //               context.read<SettingsBloc>().add(
          //                     SoundNotificationsToggled(value),
          //                   );
          //             },
          //           ),
          //         );
          //       },
          //     ),
          //     BlocBuilder<SettingsBloc, SettingsState>(
          //       builder: (context, state) {
          //         return SettingsTile(
          //           leading: SvgIconWidget(
          //               svgPath: CoinAlarmIcons.bell,
          //               color: AppColors.primaryTextColor(brightness)),
          //           title: 'Push Notifications',
          //           subtitle: 'Receive push notifications for alerts',
          //           trailing: Switch(
          //             value: state.settings.pushNotificationsEnabled,
          //             onChanged: (value) {
          //               context.read<SettingsBloc>().add(
          //                     PushNotificationsToggled(value),
          //                   );
          //             },
          //           ),
          //         );
          //       },
          //     ),
          //     BlocBuilder<SettingsBloc, SettingsState>(
          //       builder: (context, state) {
          //         return SettingsTile(
          //           leading: SvgIconWidget(
          //               svgPath: CoinAlarmIcons.bellRing,
          //               color: AppColors.primaryTextColor(brightness)),
          //           title: 'settings.notifications.vibration'.tr(),
          //           subtitle: 'settings.notifications.vibrationSubtitle'.tr(),
          //           showDivider: false,
          //           trailing: Switch(
          //             value: state.settings.vibrationEnabled,
          //             onChanged: (value) {
          //               context.read<SettingsBloc>().add(
          //                     VibrationToggled(value),
          //                   );
          //             },
          //           ),
          //         );
          //       },
          //     ),
          //   ],
          // ),

          // const Gap(24),

          // // Trading Section
          // SettingsSection(
          //   title: 'settings.sections.trading'.tr(),
          //   children: [
          //     SettingsTile(
          //       leading: SvgIconWidget(
          //           svgPath: CoinAlarmIcons.bank,
          //           color: AppColors.primaryTextColor(brightness)),
          //       title: 'settings.trading.defaultExchange'.tr(),
          //       subtitle: 'settings.trading.defaultExchangeSubtitle'.tr(),
          //       trailing: _buildExchangeSelector(context),
          //       onTap: () {
          //         _showExchangeSelector(context);
          //       },
          //     ),
          //     SettingsTile(
          //       leading: SvgIconWidget(
          //           svgPath: CoinAlarmIcons.marketType,
          //           color: AppColors.primaryTextColor(brightness)),
          //       title: 'settings.trading.defaultMarketCategory'.tr(),
          //       subtitle: 'settings.trading.defaultMarketCategorySubtitle'.tr(),
          //       trailing: SvgIconWidget(
          //           svgPath: CoinAlarmIcons.chevronRight,
          //           color: AppColors.iconColor(brightness)),
          //       showDivider: false,
          //       onTap: () {},
          //     ),
          //   ],
          // ),

          // const Gap(24),

          // Chart Section
          // SettingsSection(
          //   title: 'Chart',
          //   children: [
          //     SettingsTile(
          //       leading: const Icon(BoxIcons.bx_grid_alt),
          //       title: 'Chart Preferences',
          //       subtitle: 'Customize chart appearance',
          //       trailing:
          //           const SvgIconWidget(svgPath: CoinAlarmIcons.chevronRight),
          //       onTap: () {
          //         // TODO: Implement chart preferences page
          //         ScaffoldMessenger.of(context).showSnackBar(
          //           const SnackBar(
          //             content: Text('Chart preferences - TODO'),
          //           ),
          //         );
          //       },
          //     ),
          //     SettingsTile(
          //       leading: const SvgIconWidget(svgPath: CoinAlarmIcons.clock),
          //       title: 'Default Time Interval',
          //       subtitle: 'Set default chart interval',
          //       trailing:
          //           const SvgIconWidget(svgPath: CoinAlarmIcons.chevronRight),
          //       showDivider: false,
          //       onTap: () {
          //         // TODO: Implement time interval selector
          //         ScaffoldMessenger.of(context).showSnackBar(
          //           const SnackBar(
          //             content: Text('Time interval selector - TODO'),
          //           ),
          //         );
          //       },
          //     ),
          //   ],
          // ),

          // const Gap(24),

          // About Section
          SettingsSection(
            title: 'settings.sections.about'.tr(),
            children: [
              SettingsTile(
                leading: SvgIconWidget(
                    svgPath: CoinAlarmIcons.infoCircle,
                    color: AppColors.primaryTextColor(brightness)),
                title: 'settings.about.appVersion'.tr(),
                subtitle: _appVersion ?? 'settings.about.loading'.tr(),
              ),
              SettingsTile(
                leading: SvgIconWidget(
                    svgPath: CoinAlarmIcons.terms,
                    color: AppColors.primaryTextColor(brightness)),
                title: 'settings.about.termsOfService'.tr(),
                subtitle: 'settings.about.termsOfServiceSubtitle'.tr(),
                trailing: SvgIconWidget(
                    svgPath: CoinAlarmIcons.chevronRight,
                    color: AppColors.iconColor(brightness)),
                onTap: () {
                  context.push('/legal/terms-of-use');
                },
              ),
              SettingsTile(
                leading: SvgIconWidget(
                    svgPath: CoinAlarmIcons.privacy,
                    color: AppColors.primaryTextColor(brightness)),
                title: 'settings.about.privacyPolicy'.tr(),
                subtitle: 'settings.about.privacyPolicySubtitle'.tr(),
                trailing: SvgIconWidget(
                    svgPath: CoinAlarmIcons.chevronRight,
                    color: AppColors.iconColor(brightness)),
                onTap: () {
                  context.push('/legal/privacy-policy');
                },
              ),
              SettingsTile(
                leading: SvgIconWidget(
                    svgPath: CoinAlarmIcons.infoCircle,
                    color: AppColors.primaryTextColor(brightness)),
                title: 'settings.about.disclaimer'.tr(),
                subtitle: 'settings.about.disclaimerSubtitle'.tr(),
                trailing: SvgIconWidget(
                    svgPath: CoinAlarmIcons.chevronRight,
                    color: AppColors.iconColor(brightness)),
                onTap: () {
                  context.push('/legal/disclaimer');
                },
              ),
              SettingsTile(
                leading: SvgIconWidget(
                    svgPath: CoinAlarmIcons.helpCircle,
                    color: AppColors.primaryTextColor(brightness)),
                title: 'settings.about.helpSupport'.tr(),
                subtitle: 'settings.about.helpSupportSubtitle'.tr(),
                trailing: SvgIconWidget(
                    svgPath: CoinAlarmIcons.chevronRight,
                    color: AppColors.iconColor(brightness)),
                showDivider: false,
                onTap: () {
                  launchUrl(Uri.parse('https://coinalarm.app/faq'));
                },
              ),
            ],
          ),

          const Gap(32),
        ],
      ),
    );
  }

  Widget _buildExchangeSelector(BuildContext context) {
    // TODO: Load from preferences
    const selectedExchange = Exchange.binance;
    final exchangeInfo = ExchangeRegistry.getExchangeInfo(selectedExchange);
    final brightness = Theme.of(context).brightness;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          exchangeInfo.displayName,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.secondaryTextColor(brightness),
              ),
        ),
        const Gap(8),
        SvgIconWidget(
          svgPath: CoinAlarmIcons.chevronRight,
          color: AppColors.iconColor(brightness),
          size: 20,
        ),
      ],
    );
  }

  void _showExchangeSelector(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceColor(brightness),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutralColor600(brightness).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'settings.trading.selectExchange'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              itemCount: ExchangeRegistry.supportedExchanges.length,
              itemBuilder: (context, index) {
                final exchange = ExchangeRegistry.supportedExchanges[index];
                final exchangeInfo = ExchangeRegistry.getExchangeInfo(exchange);
                // TODO: Check if this is the selected exchange
                final isSelected = exchange == Exchange.binance;

                return ListTile(
                  leading: SvgIconWidget(
                      svgPath: CoinAlarmIcons.bank,
                      color: AppColors.primaryTextColor(brightness)),
                  title: Text(exchangeInfo.displayName),
                  trailing: isSelected
                      ? SvgIconWidget(
                          svgPath: CoinAlarmIcons.check,
                          color: AppColors.primaryColorInverse(brightness),
                        )
                      : null,
                  onTap: () {},
                );
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    LogoutDialog.show(context);
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'settings.appearance.themeLight'.tr();
      case ThemeMode.dark:
        return 'settings.appearance.themeDark'.tr();
      case ThemeMode.system:
        return 'settings.appearance.themeSystem'.tr();
    }
  }

  String _getSubscriptionSubtitle(
      Subscription? subscription, SubscriptionStatus status) {
    if (subscription == null) {
      return 'settings.subscription.noActive'.tr();
    }

    switch (status) {
      case SubscriptionStatus.active:
        return 'settings.subscription.activeUntil'.tr(
          namedArgs: {'date': _formatDate(subscription.endDate)},
        );
      case SubscriptionStatus.gracePeriod:
        final date = subscription.gracePeriodEnd != null
            ? _formatDate(subscription.gracePeriodEnd!)
            : _formatDate(subscription.endDate);
        return 'settings.subscription.gracePeriodUntil'.tr(
          namedArgs: {'date': date},
        );
      case SubscriptionStatus.suspended:
        return 'settings.subscription.suspended'.tr();
      case SubscriptionStatus.expired:
        return 'settings.subscription.expired'.tr();
      case SubscriptionStatus.cancelled:
        return 'settings.subscription.cancelled'.tr();
    }
  }

  String _formatDate(DateTime date) {
    return AppDateFormatting.formatDateDayMonthYear(
      date,
      locale: context.locale.toString(),
    );
  }

  Color _getStatusColor(SubscriptionStatus status) {
    switch (status) {
      case SubscriptionStatus.active:
        return Colors.green;
      case SubscriptionStatus.gracePeriod:
        return Colors.orange;
      case SubscriptionStatus.suspended:
        return Colors.red;
      case SubscriptionStatus.expired:
        return Colors.grey;
      case SubscriptionStatus.cancelled:
        return Colors.grey;
    }
  }
}
