import 'package:coinalarm/core/presentation/widgets/splash_screen.dart';
import 'package:coinalarm/core/router/auth_redirect.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/auth/presentation/pages/email_verification_required_page.dart';
import 'package:coinalarm/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:coinalarm/features/auth/presentation/pages/login_otp_verification_page.dart';
import 'package:coinalarm/features/auth/presentation/pages/login_page.dart';
import 'package:coinalarm/features/auth/presentation/pages/register_page.dart';
import 'package:coinalarm/features/chart/presentation/pages/chart_page.dart';
import 'package:coinalarm/features/home/presentation/pages/home_page.dart';
import 'package:coinalarm/features/legal/presentation/pages/legal_document_page.dart';
import 'package:coinalarm/features/main_navigation/presentation/pages/main_navigation.dart';
import 'package:coinalarm/features/notifications/presentation/pages/notification_history_page.dart';
import 'package:coinalarm/features/onboarding/onboarding_page.dart';
import 'package:coinalarm/features/search/presentation/pages/search_page.dart';
import 'package:coinalarm/features/search/presentation/widgets/trading_pair_item.dart';
import 'package:coinalarm/features/settings/presentation/pages/change_password_page.dart';
import 'package:coinalarm/features/settings/presentation/pages/profile_page.dart';
import 'package:coinalarm/features/settings/presentation/pages/sessions_page.dart';
import 'package:coinalarm/features/settings/presentation/pages/settings_page.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:coinalarm/features/subscription/presentation/pages/payment_cancel_page.dart';
import 'package:coinalarm/features/subscription/presentation/pages/payment_history_page.dart';
import 'package:coinalarm/features/subscription/presentation/pages/payment_success_page.dart';
import 'package:coinalarm/features/subscription/presentation/pages/payment_waiting_page.dart';
import 'package:coinalarm/features/subscription/presentation/pages/subscription_page.dart';
import 'package:coinalarm/features/watchlist/presentation/pages/watchlist_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: true,
  initialLocation: '/',
  redirect: AuthRedirect.redirect,
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/verify-email-required',
      name: 'verify-email-required',
      builder: (context, state) => const EmailVerificationRequiredPage(),
    ),
    GoRoute(
      path: '/login-verify-otp',
      name: 'login-verify-otp',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final email = extra?['email'] as String? ?? '';
        return LoginOtpVerificationPage(email: email);
      },
    ),
    GoRoute(
      path: '/forgot-password',
      name: 'forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigation(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomePage(),
            ),
            GoRoute(
              path: '/notifications',
              name: 'notifications',
              builder: (context, state) => const NotificationHistoryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              name: 'search',
              builder: (context, state) {
                final watchlistId = state.uri.queryParameters['watchlistId'];
                final type = state.uri.queryParameters['type'];
                return SearchPage(
                    watchlistId: watchlistId,
                    type: TradingPairItemType.fromString(type ?? 'search'));
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/watchlist',
              name: 'watchlist',
              builder: (context, state) => const WatchlistPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const SettingsPage(),
            ),
            GoRoute(
              path: '/profile-details',
              name: 'profile-details',
              builder: (context, state) => const ProfilePage(),
            ),
            GoRoute(
              path: '/profile/sessions',
              name: 'sessions',
              builder: (context, state) => const SessionsPage(),
            ),
            GoRoute(
              path: '/profile/change-password',
              name: 'change-password',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>?;
                final email = extra?['email'] as String? ?? '';
                return ChangePasswordPage(email: email);
              },
            ),
            GoRoute(
              path: '/subscription',
              name: 'subscription',
              builder: (context, state) => const SubscriptionPage(),
            ),
            GoRoute(
              path: '/subscription/payments',
              name: 'subscription-payments',
              builder: (context, state) => const PaymentHistoryPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/chart/:tradingPairId',
      name: 'chart',
      builder: (context, state) {
        final tradingPairId = state.pathParameters['tradingPairId'];

        if (tradingPairId == null) {
          return Scaffold(
            body: Center(
              child: Text('core.router.tradingPairIdNotFound'.tr()),
            ),
          );
        }

        return ChartPage(tradingPairId: tradingPairId);
      },
    ),
    GoRoute(
      path: '/add-to-watchlist/:watchlistId',
      name: 'add-to-watchlist',
      builder: (context, state) {
        final watchlistId = state.pathParameters['watchlistId'];
        return SearchPage(
          watchlistId: watchlistId,
          type: TradingPairItemType.addToWatchlist,
        );
      },
    ),
    GoRoute(
      path: '/subscription/waiting',
      name: 'subscription-waiting',
      builder: (context, state) {
        final chargeId = state.uri.queryParameters['chargeId'] ?? '';
        return BlocProvider.value(
          value: getIt<SubscriptionBloc>(),
          child: PaymentWaitingPage(chargeId: chargeId),
        );
      },
    ),
    GoRoute(
      path: '/subscription/success',
      name: 'subscription-success',
      builder: (context, state) {
        final subscription = state.extra as dynamic;
        return PaymentSuccessPage(subscription: subscription);
      },
    ),
    GoRoute(
      path: '/subscription/cancel',
      name: 'subscription-cancel',
      builder: (context, state) => const PaymentCancelPage(),
    ),
    GoRoute(
      path: '/legal/terms-of-use',
      name: 'terms-of-use',
      builder: (context, state) =>
          const LegalDocumentPage(slug: 'terms-of-use'),
    ),
    GoRoute(
      path: '/legal/privacy-policy',
      name: 'privacy-policy',
      builder: (context, state) =>
          const LegalDocumentPage(slug: 'privacy-policy'),
    ),
    GoRoute(
      path: '/legal/disclaimer',
      name: 'disclaimer',
      builder: (context, state) => const LegalDocumentPage(slug: 'disclaimer'),
    ),
  ],
);
