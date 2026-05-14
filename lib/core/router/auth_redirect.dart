import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AuthRedirect {
  static String? redirect(BuildContext context, GoRouterState state) {
    try {
      final authBloc = context.read<AuthBloc>();
      final authState = authBloc.state;
      final routeInfo = _RouteInfo.fromState(state);

      if (_isLoadingOrInitial(authState.status)) {
        return _handleLoadingState(routeInfo);
      }

      if (_isError(authState.status) && routeInfo.isOnAuthFlowPage) {
        return null;
      }

      if (_isAuthenticated(authState.status)) {
        return _handleAuthenticatedState(authState, routeInfo);
      }

      if (_isPasswordResetFlow(authState.status) ||
          authState.status == AuthStatus.deleteAccountOtpSent) {
        return null;
      }

      return _handleUnauthenticatedState(routeInfo);
    } catch (e) {
      return null;
    }
  }

  static bool _isLoadingOrInitial(AuthStatus status) {
    return status == AuthStatus.loading || status == AuthStatus.initial;
  }

  static bool _isError(AuthStatus status) {
    return status == AuthStatus.error;
  }

  static bool _isAuthenticated(AuthStatus status) {
    return status == AuthStatus.authenticated;
  }

  static bool _isPasswordResetFlow(AuthStatus status) {
    return status == AuthStatus.passwordResetRequested ||
        status == AuthStatus.passwordResetSuccess;
  }

  static String? _handleLoadingState(_RouteInfo routeInfo) {
    if (routeInfo.isOnAuthFlowPage) {
      return null;
    }
    if (!routeInfo.isOnSplashPage) {
      return '/';
    }
    return null;
  }

  static String? _handleAuthenticatedState(
    AuthState authState,
    _RouteInfo routeInfo,
  ) {
    final isEmailVerified = authState.user?.isEmailVerified ?? false;

    if (!isEmailVerified) {
      if (!routeInfo.isOnVerifyEmailPage &&
          !routeInfo.isOnVerifyEmailRequiredPage) {
        return '/verify-email-required';
      }
      return null;
    }

    if (routeInfo.isOnSplashPage ||
        routeInfo.isOnAuthPage ||
        routeInfo.isOnVerifyEmailRequiredPage) {
      return '/home';
    }
    return null;
  }

  static String? _handleUnauthenticatedState(_RouteInfo routeInfo) {
    if (routeInfo.isOnSplashPage) {
      return '/onboarding';
    }
    if (!routeInfo.isOnAuthPage &&
        !routeInfo.isOnVerifyEmailPage &&
        !routeInfo.isOnVerifyEmailRequiredPage &&
        !routeInfo.isOnForgotPasswordPage &&
        !routeInfo.isOnResetPasswordPage &&
        !routeInfo.isOnLoginVerifyOtpPage) {
      return '/onboarding';
    }
    return null;
  }
}

class _RouteInfo {
  final bool isOnSplashPage;
  final bool isOnOnboardingPage;
  final bool isOnLoginPage;
  final bool isOnRegisterPage;
  final bool isOnVerifyEmailPage;
  final bool isOnVerifyEmailRequiredPage;
  final bool isOnForgotPasswordPage;
  final bool isOnResetPasswordPage;
  final bool isOnLoginVerifyOtpPage;
  final bool isOnAuthPage;
  final bool isOnAuthFlowPage;

  _RouteInfo({
    required this.isOnSplashPage,
    required this.isOnOnboardingPage,
    required this.isOnLoginPage,
    required this.isOnRegisterPage,
    required this.isOnVerifyEmailPage,
    required this.isOnVerifyEmailRequiredPage,
    required this.isOnForgotPasswordPage,
    required this.isOnResetPasswordPage,
    required this.isOnLoginVerifyOtpPage,
    required this.isOnAuthPage,
    required this.isOnAuthFlowPage,
  });

  factory _RouteInfo.fromState(GoRouterState state) {
    final currentPath = state.uri.path;
    final matchedLocation = state.matchedLocation;

    final normalizedPath = _normalizePath(currentPath);
    final normalizedMatched = _normalizePath(matchedLocation);

    final isOnSplashPage = normalizedPath == '/' || normalizedMatched == '/';
    final isOnOnboardingPage =
        normalizedPath == '/onboarding' || normalizedMatched == '/onboarding';
    final isOnLoginPage =
        normalizedPath == '/login' || normalizedMatched == '/login';
    final isOnRegisterPage =
        normalizedPath == '/register' || normalizedMatched == '/register';
    final isOnVerifyEmailPage = normalizedPath == '/verify-email' ||
        normalizedMatched == '/verify-email';
    final isOnVerifyEmailRequiredPage =
        normalizedPath == '/verify-email-required' ||
            normalizedMatched == '/verify-email-required';
    final isOnForgotPasswordPage = normalizedPath == '/forgot-password' ||
        normalizedMatched == '/forgot-password';
    final isOnResetPasswordPage = normalizedPath == '/reset-password' ||
        normalizedMatched == '/reset-password';
    final isOnLoginVerifyOtpPage = normalizedPath == '/login-verify-otp' ||
        normalizedMatched == '/login-verify-otp';

    final isOnAuthPage =
        isOnOnboardingPage || isOnLoginPage || isOnRegisterPage;
    final isOnAuthFlowPage = isOnLoginPage ||
        isOnRegisterPage ||
        isOnVerifyEmailPage ||
        isOnVerifyEmailRequiredPage ||
        isOnForgotPasswordPage ||
        isOnResetPasswordPage ||
        isOnLoginVerifyOtpPage;

    return _RouteInfo(
      isOnSplashPage: isOnSplashPage,
      isOnOnboardingPage: isOnOnboardingPage,
      isOnLoginPage: isOnLoginPage,
      isOnRegisterPage: isOnRegisterPage,
      isOnVerifyEmailPage: isOnVerifyEmailPage,
      isOnVerifyEmailRequiredPage: isOnVerifyEmailRequiredPage,
      isOnForgotPasswordPage: isOnForgotPasswordPage,
      isOnResetPasswordPage: isOnResetPasswordPage,
      isOnLoginVerifyOtpPage: isOnLoginVerifyOtpPage,
      isOnAuthPage: isOnAuthPage,
      isOnAuthFlowPage: isOnAuthFlowPage,
    );
  }

  static String _normalizePath(String path) {
    if (path.endsWith('/') && path.length > 1) {
      return path.substring(0, path.length - 1);
    }
    return path;
  }
}
