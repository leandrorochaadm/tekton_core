import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the chosen [ThemeMode] is kept between launches.
abstract interface class ThemeModeStore {
  /// The saved mode, or null when nothing was saved yet.
  Future<ThemeMode?> read();

  Future<void> write(ThemeMode mode);
}

/// [ThemeModeStore] on the device storage (shared_preferences: Android, iOS and web).
class SharedPreferencesThemeModeStore implements ThemeModeStore {
  const SharedPreferencesThemeModeStore({this.key = defaultKey});

  static const defaultKey = 'theme_mode';

  final String key;

  @override
  Future<ThemeMode?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return _fromStorage(prefs.getString(key));
  }

  @override
  Future<void> write(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, _toStorage(mode));
  }

  // The stored text is spelled here, never derived from the enum name.
  static String _toStorage(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
      };

  /// Unknown or missing text falls back to null (the controller keeps "automatic").
  static ThemeMode? _fromStorage(String? raw) => switch (raw) {
        'system' => ThemeMode.system,
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => null,
      };
}

/// Holds the app theme mode (light, dark or automatic) and saves each choice.
///
/// Starts on [ThemeMode.system]; call [load] before `runApp` (or right after) to restore the saved
/// choice. Feed [value] to `MaterialApp.themeMode` through a [ValueListenableBuilder]: the
/// MaterialApp animates the color change by itself.
///
/// ```dart
/// final themeMode = ThemeModeController();
/// await themeMode.load();
/// runApp(ValueListenableBuilder(
///   valueListenable: themeMode,
///   builder: (context, mode, _) => MaterialApp(themeMode: mode, ...),
/// ));
/// ```
class ThemeModeController extends ValueNotifier<ThemeMode> {
  ThemeModeController({
    ThemeModeStore store = const SharedPreferencesThemeModeStore(),
  })  : _store = store,
        super(ThemeMode.system);

  final ThemeModeStore _store;

  /// Restores the saved mode. A storage failure is reported and keeps "automatic".
  Future<void> load() async {
    try {
      value = await _store.read() ?? ThemeMode.system;
    } catch (error, stack) {
      _report(error, stack, 'reading the theme mode');
    }
  }

  /// Applies [mode] at once and saves it. A storage failure is reported; the mode stays applied
  /// for this session.
  Future<void> select(ThemeMode mode) async {
    if (mode == value) return;
    value = mode;
    try {
      await _store.write(mode);
    } catch (error, stack) {
      _report(error, stack, 'saving the theme mode');
    }
  }

  static void _report(Object error, StackTrace stack, String context) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'tekton_core',
        context: ErrorDescription(context),
      ),
    );
  }
}
