import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/core/presentation/blocs/preferences/preferences_bloc.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

extension NavigationExtension on BuildContext {
  void pushRoute(String location, {Object? extra}) {
    GoRouter.of(this).push(location, extra: extra);
  }

  void pushReplacementRoute(String location, {Object? extra}) {
    GoRouter.of(this).pushReplacement(location, extra: extra);
  }

  void pushAndRemoveUntilRoute(String location, {Object? extra}) {
    while (canPop()) {
      pop();
    }
    pushReplacementRoute(location, extra: extra);
  }

  void popRoute<T>([T? result]) {
    if (canPop()) {
      GoRouter.of(this).pop(result);
    }
  }

  bool canPop() {
    return GoRouter.of(this).canPop();
  }

  /// Navigates to chart page. Uses pushReplacement if already on a chart page,
  /// otherwise uses push to allow back navigation.
  void pushChartRoute(String tradingPairId) {
    final router = GoRouter.of(this);
    final chartLocation = '/chart/$tradingPairId';

    // Get current route location
    // Try multiple methods to get the actual current route (not the base route from StatefulShellRoute)
    String currentLocation;

    try {
      // Method 1: Try to get from router delegate's last match
      // The last route in the configuration should be the actual current route (including pushed routes)
      final config = router.routerDelegate.currentConfiguration;
      if (config.isNotEmpty) {
        final lastMatch = config.last;
        // matchedLocation gives us the actual matched route, which is more accurate
        currentLocation = lastMatch.matchedLocation;
      } else {
        // Fallback to routeInformationProvider if config is empty
        currentLocation = router.routeInformationProvider.value.uri.path;
      }
    } catch (_) {
      // Fallback: use routeInformationProvider if available
      try {
        currentLocation = router.routeInformationProvider.value.uri.path;
      } catch (_) {
        // If we can't determine current route, default to push
        router.push(chartLocation);
        return;
      }
    }

    // Check if current route matches /chart/:tradingPairId pattern
    final isOnChartRoute = currentLocation.startsWith('/chart/');

    if (isOnChartRoute) {
      // Replace current chart route to avoid stacking
      router.pushReplacement(chartLocation);
    } else {
      // Push new route to allow back navigation
      router.push(chartLocation);
    }

    // Save the ticker ID to preferences
    try {
      final preferencesBloc = getIt<PreferencesBloc>();
      preferencesBloc.add(SetLastVisitedTickerId(tradingPairId));
    } catch (e) {
      printError('[Push Chart Route] Error: $e');
    }
  }
}
