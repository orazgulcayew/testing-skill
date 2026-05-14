import 'dart:io';

import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:coinalarm/config/theme/app_theme.dart';
import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/core/presentation/widgets/language_switcher.dart';
import 'package:coinalarm/core/presentation/widgets/window_title_bar.dart';
import 'package:coinalarm/core/router/app_router.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:coinalarm/features/notifications/presentation/blocs/notification_bloc.dart';
import 'package:coinalarm/features/notifications/services/fcm_service.dart';
import 'package:coinalarm/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:coinalarm/features/version/services/version_check_service.dart';
import 'package:coinalarm/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:coinalarm/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:coinalarm/firebase_messaging_background.dart';
import 'package:easy_localization/easy_localization.dart' as easy_localization;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:window_size/window_size.dart';

Future<void> main() async {
  usePathUrlStrategy();

  WidgetsFlutterBinding.ensureInitialized();

  // disable context menu for web browser
  if (kIsWeb) {
    BrowserContextMenu.disableContextMenu();
  }

  await easy_localization.EasyLocalization.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    printWarning('Warning: .env file not found. Using default values.');
  }

  await Hive.initFlutter();

  if (!kIsWeb && !Platform.isWindows && !Platform.isMacOS) {
    try {
      await Firebase.initializeApp();
      printInfo('[Main] Firebase initialized');

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final fcmService = FcmService();
      await fcmService.initialize();
      printInfo('[Main] FCM service initialized');
    } catch (e, stackTrace) {
      printError('[Main] Error initializing Firebase/FCM: $e');
      printError('[Main] Stack trace: $stackTrace');
    }
  }
  try {
    // Pre-cache fonts
    await _loadFonts();
  } catch (e) {
    printError('[Main] Error loading fonts: $e');
  }

  await setupServiceLocator();

  if (!kIsWeb) {
    if (!Platform.isAndroid && !Platform.isIOS) {
      // setWindowMinSize(const Size(1280, 720));
      setWindowMaxSize(Size.infinite);
    }
  }

  Locale systemLocale = PlatformDispatcher.instance.locale;
  final supportedLanguageCodes =
      LanguageSwitcher.languages.map((language) => language['code']!).toSet();
  final isSupportedLocale =
      supportedLanguageCodes.contains(systemLocale.languageCode);
  if (!isSupportedLocale) {
    systemLocale = const Locale('en');
  }

  runApp(
    easy_localization.EasyLocalization(
      supportedLocales: LanguageSwitcher.languages
          .map((language) => Locale(language['code']!))
          .toList(),
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: Locale(systemLocale.languageCode),
      child: const MainApp(),
    ),
  );

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    doWhenWindowReady(() {
      // // // const initialSize = Size(1280, 720);
      // // // appWindow.minSize = const Size(800, 600);
      // // appWindow.size = initialSize;
      // appWindow.alignment = Alignment.center;
      appWindow.title = "Coin Alarm";
      appWindow.show();
    });
  }
}

Future<void> _loadFonts() async {
  await Future.wait([
    GoogleFonts.pendingFonts([
      GoogleFonts.nunitoSans(),
      GoogleFonts.nunitoSans(fontWeight: FontWeight.w600),
      GoogleFonts.nunitoSans(fontWeight: FontWeight.bold),
    ]),
  ]);
}

Future<void> registerFcmToken(BuildContext context) async {
  try {
    final fcmService = getIt<FcmService>();
    final token = await fcmService.getToken();
    if (token != null) {
      final notificationBloc = getIt<NotificationBloc>();
      notificationBloc.add(RegisterFcmToken(token));
    }
  } catch (e) {
    printWarning('[Main] Error registering FCM token: $e');
  }
}

Future<void> unregisterFcmToken(BuildContext context) async {
  try {
    final fcmService = getIt<FcmService>();
    final token = fcmService.currentToken;
    if (token != null) {
      final notificationBloc = getIt<NotificationBloc>();
      notificationBloc.add(UnregisterFcmToken(token));
    }
  } catch (e) {
    printWarning('[Main] Error unregistering FCM token: $e');
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              getIt<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider(create: (context) => getIt<SettingsBloc>()),
        BlocProvider.value(value: getIt<WatchlistBloc>()),
      ],
      child: _SettingsLocaleSync(
        child: MultiBlocListener(
          listeners: [
            BlocListener<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state.status != AuthStatus.loading &&
                    state.status != AuthStatus.initial) {
                  appRouter.refresh();

                  if (state.status == AuthStatus.authenticated) {
                    context.read<WatchlistBloc>().add(
                          const InitializeWatchlists(),
                        );

                    if (!kIsWeb && !Platform.isWindows && !Platform.isMacOS) {
                      registerFcmToken(context);
                    }
                  } else if (state.status == AuthStatus.unauthenticated) {
                    if (!kIsWeb && !Platform.isWindows && !Platform.isMacOS) {
                      unregisterFcmToken(context);
                    }
                  }
                }
              },
            ),
          ],
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, settingsState) {
              final themeMode = settingsState.settings.themeMode;

              return _VersionCheckWrapper(
                child: Builder(
                  builder: (innerContext) {
                    final brightness = themeMode == ThemeMode.dark
                        ? Brightness.dark
                        : themeMode == ThemeMode.light
                            ? Brightness.light
                            : MediaQuery.platformBrightnessOf(innerContext);

                    final isDesktop = !kIsWeb &&
                        (Platform.isWindows ||
                            Platform.isLinux ||
                            Platform.isMacOS);
                    final titleBarHeight = isDesktop ? 36.0 : 0.0;

                    return Directionality(
                      textDirection: TextDirection.ltr,
                      child: Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: titleBarHeight),
                            child: MaterialApp.router(
                              title: 'Coin Alarm',
                              debugShowCheckedModeBanner: false,
                              theme: AppTheme().lightTheme,
                              darkTheme: AppTheme().darkTheme,
                              themeMode: themeMode,
                              localizationsDelegates:
                                  innerContext.localizationDelegates,
                              supportedLocales: innerContext.supportedLocales,
                              locale: innerContext.locale,
                              routerConfig: appRouter,
                            ),
                          ),
                          WindowTitleBar(brightness: brightness),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SettingsLocaleSync extends StatefulWidget {
  const _SettingsLocaleSync({required this.child});

  final Widget child;

  @override
  State<_SettingsLocaleSync> createState() => _SettingsLocaleSyncState();
}

class _SettingsLocaleSyncState extends State<_SettingsLocaleSync> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _alignSettingsLanguage());
  }

  void _alignSettingsLanguage() {
    if (!mounted) return;
    final code = context.locale.languageCode;
    final bloc = context.read<SettingsBloc>();
    if (bloc.state.settings.languageCode != code) {
      bloc.add(LanguageChanged(code));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _VersionCheckWrapper extends StatefulWidget {
  final Widget child;

  const _VersionCheckWrapper({required this.child});

  @override
  State<_VersionCheckWrapper> createState() => _VersionCheckWrapperState();
}

class _VersionCheckWrapperState extends State<_VersionCheckWrapper> {
  bool _hasCheckedVersion = false;

  @override
  void initState() {
    super.initState();
    appRouter.routerDelegate.addListener(_onRouteChanged);
  }

  @override
  void dispose() {
    appRouter.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    if (_hasCheckedVersion) return;

    final currentLocation =
        appRouter.routerDelegate.currentConfiguration.uri.path;

    if (currentLocation != '/' && currentLocation != '/onboarding') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkVersion();
      });
    }
  }

  Future<void> _checkVersion() async {
    if (_hasCheckedVersion) return;
    _hasCheckedVersion = true;

    await Future.delayed(const Duration(milliseconds: 500));

    final navigatorContext = rootNavigatorKey.currentContext;
    if (navigatorContext == null || !navigatorContext.mounted) {
      printWarning('[Main] Navigator context not available for version check');
      return;
    }

    try {
      final versionCheckService = getIt<VersionCheckService>();
      await versionCheckService.checkVersion(navigatorContext);
    } catch (e) {
      printWarning('[Main] Error checking version: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
