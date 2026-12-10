import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router/app_router.dart';
import 'app/theme/app_dark_page_backdrop.dart';
import 'app/theme/theme_mode_notifier.dart';
import 'app/theme/theme_switch_host.dart';
import 'app/theme/theme_provider.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/navigation/payment_return_link.dart';
import 'core/storage/fresh_install.dart';
import 'core/images/network_image_cache.dart';
import 'core/localization/app_locale_code_provider.dart';
import 'core/localization/locale_utils.dart';
import 'core/widgets/keyboard_dismiss_on_tap.dart';
import 'features/auth/presentation/providers/auth_session_cleanup_provider.dart';
import 'features/auth/presentation/providers/auth_session_restore_provider.dart';
import 'features/config/presentation/providers/remote_config_provider.dart';
import 'features/home/presentation/providers/home_warmup_provider.dart';
import 'features/onboarding/presentation/providers/onboarding_provider.dart';
import 'features/push/presentation/providers/push_notifications_provider.dart';


Future<void> _ensureDefaultLocaleRu() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('locale')?.trim() ?? '';
  if (saved.isEmpty) {
    await prefs.setString('locale', LocaleUtils.defaultLocale.languageCode);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await resetSecureStorageOnFreshInstall();
  await _ensureDefaultLocaleRu();
  await Future.wait([
    EasyLocalization.ensureInitialized(),
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]),
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
    NetworkImageCache.configure(),
    FirebaseBootstrap.initialize(),
  ]);
  runApp(
    EasyLocalization(
      supportedLocales: LocaleUtils.supportedLocales,
      path: 'assets/translations',
      startLocale: LocaleUtils.defaultLocale,
      fallbackLocale: LocaleUtils.defaultLocale,
      saveLocale: true,
      useFallbackTranslations: true,
      useOnlyLangCode: true,
      child: const ProviderScope(
        child: MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Overlay sits above [_CarproApp] so session/config/router rebuilds do
    // not re-apply SystemUiOverlayStyle (Samsung status-bar flicker).
    return const _SystemUiOverlayScope(
      child: _CarproApp(),
    );
  }
}

class _SystemUiOverlayScope extends ConsumerStatefulWidget {
  const _SystemUiOverlayScope({required this.child});

  final Widget child;

  @override
  ConsumerState<_SystemUiOverlayScope> createState() =>
      _SystemUiOverlayScopeState();
}

class _SystemUiOverlayScopeState extends ConsumerState<_SystemUiOverlayScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Defer until after first frame so we don't fight the splash theme.
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncOverlay());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // Samsung One UI can emit brightness callbacks when status-bar icons
    // change. Only follow the device when the user chose ThemeMode.system.
    if (ref.read(themeModeProvider).value != ThemeMode.system) return;
    _syncOverlay();
  }

  void _syncOverlay() {
    if (!mounted) return;
    final themeMode = ref.read(themeModeProvider).value;
    if (themeMode == null) return;
    ThemeModeNotifier.applyOverlayStyle(
      ThemeModeNotifier.overlayStyleFor(themeMode),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<ThemeMode>>(themeModeProvider, (previous, next) {
      _syncOverlay();
    });
    // No AnnotatedRegion — re-painting it re-pushes overlay style and
    // flickers Samsung status icons (clock / wifi / battery).
    return widget.child;
  }
}

class _CarproApp extends ConsumerWidget {
  const _CarproApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authRestore = ref.watch(authSessionRestoreProvider);
    final onboardingBootstrap = ref.watch(onboardingBootstrapProvider);
    ref.watch(onboardingAuthSyncProvider);
    ref.watch(authSessionCleanupProvider);
    ref.watch(authSessionSyncProvider);
    ref.watch(homeWarmupProvider);

    // Keep Dio Accept-Language + mappers in sync with EasyLocalization.
    final localeCode = context.locale.languageCode;
    final storedLocale = ref.watch(appLocaleCodeProvider);
    if (storedLocale != localeCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ref.read(appLocaleCodeProvider) != localeCode) {
          ref.read(appLocaleCodeProvider.notifier).state = localeCode;
        }
      });
    }

    final lightTheme = ref.watch(lightThemeProvider);
    final darkTheme = ref.watch(darkThemeProvider);
    final themeMode = ref
        .watch(themeModeProvider)
        .value ?? ThemeMode.system;

    final translationsReady = trExists('onboarding.next');

    final isBootstrapping = !translationsReady ||
        (authRestore.isLoading && !authRestore.hasError) ||
        (onboardingBootstrap.isLoading && !onboardingBootstrap.hasError);

    if (isBootstrapping) {
      return MaterialApp(
        title: 'TACHKA',
        themeMode: themeMode,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeAnimationDuration: AppThemeAnimation.duration,
        themeAnimationCurve: AppThemeAnimation.curve,
        debugShowCheckedModeBanner: false,
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: [
          ...context.localizationDelegates,
          // Localized country names in the phone country picker.
          ...PhoneFieldLocalization.delegates,
        ],
        builder: _appBuilder,
        home: const _AuthBootstrapScreen(),
      );
    }

    ref.watch(remoteConfigProvider);
    ref.watch(pushNotificationsBootstrapProvider);

    return MaterialApp.router(
      title: 'TACHKA',
      themeMode: themeMode,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeAnimationDuration: AppThemeAnimation.duration,
      themeAnimationCurve: AppThemeAnimation.curve,
      routerConfig: ref.watch(appRouterProvider),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        ...context.localizationDelegates,
        // Localized country names in the phone country picker.
        ...PhoneFieldLocalization.delegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) {
        return PaymentReturnListener(
          child: _appBuilder(context, child),
        );
      },
    );
  }

  static Widget _appBuilder(BuildContext context, Widget? child) {
    return ThemeSwitchHost(
      child: MediaQuery.withNoTextScaling(
        child: KeyboardDismissOnTap(
          child: _AnimatedThemeBackdrop(
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _AnimatedThemeBackdrop extends ConsumerWidget {
  const _AnimatedThemeBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use resolved theme (handles ThemeMode.system), not the raw enum.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Fade the dark watermark with the theme so the switch is not a hard cut.
    // Light scaffolds stay opaque, so a fading backdrop does not show through.
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: isDark ? 1 : 0,
            duration: AppThemeAnimation.duration,
            curve: AppThemeAnimation.curve,
            child: const AppDarkPageBackdrop(),
          ),
        ),
        child,
      ],
    );
  }
}

class _AuthBootstrapScreen extends StatelessWidget {
  const _AuthBootstrapScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
