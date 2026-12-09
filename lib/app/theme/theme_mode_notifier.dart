import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'theme_mode';

abstract final class AppThemeAnimation {
  static const duration = Duration(milliseconds: 180);
  static const curve = Curves.easeOut;
}

final themeModeProvider =
    AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final prefs = await SharedPreferences.getInstance();
    return _fromStored(prefs.getString(_themeModeKey));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncData(mode);
    unawaited(_persist(mode));
  }

  Future<void> toggle() async {
    final current = state.value ?? ThemeMode.system;
    await setThemeMode(
      resolvesDark(current) ? ThemeMode.light : ThemeMode.dark,
    );
  }

  Future<void> _persist(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, _toStored(mode));
  }

  static ThemeMode _fromStored(String? stored) {
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.system,
    };
  }

  static String _toStored(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
  }

  /// Effective dark/light for [mode], including [ThemeMode.system].
  static bool resolvesDark(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark,
    };
  }

  /// Fully transparent (`0x00000000`) is treated as "unset" on Samsung One UI.
  /// The OS then recomputes clock / signal / battery contrast every frame and
  /// the native icons flicker — on A54 this can also bounce the activity out.
  static const samsungSafeScrim = Color(0x01000000);

  /// Status/navigation bar style. Prefer these const instances so Flutter
  /// does not re-push identical styles (Samsung One UI status-bar flicker).
  static const SystemUiOverlayStyle lightOverlay = SystemUiOverlayStyle(
    statusBarColor: samsungSafeScrim,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: samsungSafeScrim,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static const SystemUiOverlayStyle darkOverlay = SystemUiOverlayStyle(
    statusBarColor: samsungSafeScrim,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: samsungSafeScrim,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  static SystemUiOverlayStyle overlayStyleFor(ThemeMode mode) {
    return resolvesDark(mode) ? darkOverlay : lightOverlay;
  }

  /// Applies [style] only when it differs from the last push.
  static SystemUiOverlayStyle? _lastAppliedOverlay;

  static void applyOverlayStyle(
    SystemUiOverlayStyle style, {
    bool force = false,
  }) {
    if (!force && _lastAppliedOverlay == style) return;
    _lastAppliedOverlay = style;
    SystemChrome.setSystemUIOverlayStyle(style);
  }
}
