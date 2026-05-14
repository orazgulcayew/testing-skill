import 'dart:io';

import 'package:coinalarm/core/services/preferences_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/chart/theming/chart_theme_service.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../exchanges/core/websocket/websocket_module.dart';
import '../exchanges/exchanges_module.dart';
import '../features/alarm/data/repositories/alarm_repository_impl.dart';
import '../features/alarm/presentation/bloc/alarm_bloc.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/data/services/device_info_service.dart';
import '../features/auth/presentation/cubit/session_cubit.dart';
import '../features/auth/data/services/google_sign_in_service.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/chart/data/repositories/chart_repository.dart';
import '../features/chart/indicators/data/repositories/indicator_repository.dart';
import '../features/chart/indicators/data/repositories/indicator_repository_impl.dart';
import '../features/chart/indicators/presentation/bloc/indicator_bloc.dart';
import '../features/chart/presentation/blocs/chart_bloc.dart';
import '../features/home/data/repositories/dashboard_repository.dart';
import '../features/home/data/repositories/dashboard_repository_impl.dart';
import '../features/home/presentation/bloc/dashboard_bloc.dart';
import '../features/legal/data/repositories/legal_repository.dart';
import '../features/legal/data/repositories/legal_repository_impl.dart';
import '../features/notifications/data/repositories/notification_repository.dart';
import '../features/notifications/presentation/blocs/notification_bloc.dart';
import '../features/notifications/presentation/blocs/notification_history_bloc.dart';
import '../features/notifications/presentation/blocs/unread_count_bloc.dart';
import '../features/notifications/services/fcm_service.dart';
import '../features/search/data/repositories/search_repository.dart';
import '../features/search/data/repositories/search_repository_impl.dart';
import '../features/search/presentation/bloc/search_bloc.dart';
import '../features/subscription/data/repositories/subscription_repository.dart';
import '../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../features/subscription/presentation/bloc/subscription_bloc.dart';
import '../features/version/data/repositories/version_repository.dart';
import '../features/version/data/repositories/version_repository_impl.dart';
import '../features/version/services/version_check_service.dart';
import '../features/watchlist/data/repositories/watchlist_repository.dart';
import '../features/watchlist/data/repositories/watchlist_repository_impl.dart';
import '../features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'api/api_client.dart';
import 'data/repositories/preferences_repository.dart';
import 'presentation/blocs/preferences/preferences_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Initialize Hive
  await Hive.initFlutter();

  // Services
  final prefs = await SharedPreferences.getInstance();

  getIt.registerSingleton<SharedPreferences>(prefs);

  final deviceInfoService = await DeviceInfoService.getInstance(prefs: prefs);

  // Device Info Service
  getIt.registerSingleton<DeviceInfoService>(deviceInfoService);

  getIt.registerSingleton<ApiClient>(ApiClient(
    getIt<SharedPreferences>(),
    deviceInfoService,
  ));

  getIt.registerSingleton<GoogleSignInService>(
    GoogleSignInService(getIt<SharedPreferences>()),
  );

  getIt.registerSingleton<PreferencesService>(PreferencesService(getIt()));
  getIt
      .registerSingleton<PreferencesRepository>(PreferencesRepository(getIt()));

  // Chart Theme Service
  getIt.registerSingleton<ChartThemeService>(ChartThemeService());

  // FCM Service
  if (!kIsWeb && !Platform.isWindows && !Platform.isMacOS) {
    getIt.registerSingleton<FcmService>(FcmService());
  }

  // Core blocs
  getIt.registerFactory<PreferencesBloc>(
    () => PreferencesBloc(repository: getIt<PreferencesRepository>()),
  );

  // Settings bloc
  getIt.registerFactory<SettingsBloc>(
    () => SettingsBloc(prefs: getIt<SharedPreferences>()),
  );

  // Register all exchange services
  ExchangesModule.register(getIt);
  // Register all WebSocket services
  WebSocketModule.register(getIt);

  // Repositories
  getIt.registerSingleton<AuthRepository>(
      AuthRepositoryImpl(apiClient: getIt()));

  // Search Feature
  getIt.registerLazySingleton<SearchRepository>(
    () => SearchRepositoryImpl(apiClient: getIt()),
  );

  // Watchlist Feature
  getIt.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Chart Feature
  getIt.registerLazySingleton<ChartRepository>(
    () => const ChartRepositoryImpl(),
  );

  // Alarm Feature
  getIt.registerLazySingleton<AlarmRepository>(
    () => AlarmRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Notification Feature
  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Indicator Feature
  getIt.registerLazySingleton<IndicatorRepository>(
    () => IndicatorRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Subscription Feature
  getIt.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Legal Documents Feature
  getIt.registerLazySingleton<LegalRepository>(
    () => LegalRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Dashboard Feature
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // Version Feature
  getIt.registerLazySingleton<VersionRepository>(
    () => VersionRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerSingleton<VersionCheckService>(
    VersionCheckService(
      versionRepository: getIt<VersionRepository>(),
      prefs: getIt<SharedPreferences>(),
    ),
  );

  // Blocs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      authRepository: getIt<AuthRepository>(),
      googleSignInService: getIt<GoogleSignInService>(),
    ),
  );
  getIt.registerFactory<SessionCubit>(
    () => SessionCubit(
      authRepository: getIt<AuthRepository>(),
      deviceInfoService: getIt<DeviceInfoService>(),
    ),
  );
  getIt.registerFactory<SearchBloc>(
    () => SearchBloc(repository: getIt<SearchRepository>()),
  );
  getIt.registerSingleton<WatchlistBloc>(
    WatchlistBloc(
      repository: getIt<WatchlistRepository>(),
    ),
  );
  getIt.registerFactory<ChartBloc>(
    () => ChartBloc(
      repository: getIt<ChartRepository>(),
      preferencesRepository: getIt<PreferencesRepository>(),
      getIt: getIt,
    ),
  );

  getIt.registerFactory<AlarmBloc>(
    () => AlarmBloc(repository: getIt<AlarmRepository>()),
  );

  getIt.registerFactory<NotificationBloc>(
    () => NotificationBloc(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerFactory<NotificationHistoryBloc>(
    () => NotificationHistoryBloc(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerFactory<UnreadCountBloc>(
    () => UnreadCountBloc(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerSingleton<IndicatorBloc>(
    IndicatorBloc(
      repository: getIt<IndicatorRepository>(),
    ),
  );

  getIt.registerFactory<SubscriptionBloc>(
    () => SubscriptionBloc(repository: getIt<SubscriptionRepository>()),
  );

  getIt.registerFactory<DashboardBloc>(
    () => DashboardBloc(repository: getIt<DashboardRepository>()),
  );
}
