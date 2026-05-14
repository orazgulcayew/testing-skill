import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/presentation/widgets/language_switcher.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/core/presentation/widgets/theme_switcher.dart';
import 'package:coinalarm/features/auth/presentation/widgets/app_logo.dart';
import 'package:coinalarm/features/auth/presentation/widgets/branded_auth_panel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  // late final AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    // _fadeController = AnimationController(
    //   vsync: this,
    //   duration: const Duration(milliseconds: 800),
    // )..forward();
  }

  @override
  void dispose() {
    // _fadeController.dispose();
    super.dispose();
  }

  Widget _buildContent(BuildContext context, ThemeData theme,
      {bool showLogo = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLogo) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AuthAppLogo(),
              if (!context.isMobile) ...[
                const Spacer(),
                const ThemeSwitcher(),
                const Gap(16),
                const LanguageSwitcher(),
              ],
            ],
          ),
          const Gap(48),
        ],
        if (context.isDesktop) ...[
          // Logo and App Name
          const SvgIconWidget(
            svgPath: 'assets/app_logo/logo.svg',
            size: 42,
          ),
          const Gap(16),
          Center(
            child: Text(
              'onboarding.appName'.tr(),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const Gap(42),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                'onboarding.headline'.tr(),
                textAlign: context.isMobile ? TextAlign.center : null,
                style: !context.isMobile
                    ? theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      )
                    : theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
              ),
            ),
          ],
        ),
        const Gap(16),
        Text(
          'onboarding.description'.tr(),
          textAlign: context.isMobile ? TextAlign.center : null,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.secondaryTextColor(theme.brightness),
            height: 1.6,
          ),
        ),
        const Gap(56),
        FilledButton(
          onPressed: () => context.push('/register'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'onboarding.getStartedButton'.tr(),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const Gap(16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'onboarding.alreadyHaveAccount'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.neutralColor600(theme.brightness),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/login'),
              child: Text('onboarding.signIn'.tr()),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        appBar: context.isMobile
            ? AppBar(
                elevation: 0,
                surfaceTintColor: Colors.transparent,
                automaticallyImplyLeading: false,
                actions: const [
                  ThemeSwitcher(),
                  Gap(8),
                  LanguageSwitcher(),
                  Gap(16)
                ],
              )
            : null,
        body: SafeArea(
          child: ResponsiveLayout(
            mobile: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: _buildContent(context, theme),
                ),
              ),
            ),
            tablet: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: _buildContent(context, theme),
                ),
              ),
            ),
            desktop: Row(
              children: [
                // Left: Content panel
                Expanded(
                  flex: 55,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(48),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: _buildContent(context, theme, showLogo: false),
                      ),
                    ),
                  ),
                ),
                // Right: Branded panel
                Expanded(
                  flex: 45,
                  child: BrandedAuthPanel(
                    compact: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
