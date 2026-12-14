import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tekton_core/tekton_core.dart';

class _FailingStore implements ThemeModeStore {
  @override
  Future<ThemeMode?> read() => Future.error(StateError('read failed'));

  @override
  Future<void> write(ThemeMode mode) =>
      Future.error(StateError('write failed'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeModeController', () {
    test('should start on system and keep it when nothing was saved', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeModeController();
      expect(controller.value, ThemeMode.system);
      await controller.load();
      expect(controller.value, ThemeMode.system);
    });

    test('should restore the saved mode', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
      final controller = ThemeModeController();
      await controller.load();
      expect(controller.value, ThemeMode.dark);
    });

    test('should fall back to system on an unknown saved value', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': 'sepia'});
      final controller = ThemeModeController();
      await controller.load();
      expect(controller.value, ThemeMode.system);
    });

    test('should apply, notify and save each choice', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeModeController();
      var notified = 0;
      controller.addListener(() => notified++);

      await controller.select(ThemeMode.light);
      expect(controller.value, ThemeMode.light);
      expect(notified, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_mode'), 'light');

      await controller.select(ThemeMode.light);
      expect(notified, 1, reason: 'the same mode does not notify again');

      await controller.select(ThemeMode.system);
      expect(prefs.getString('theme_mode'), 'system');
    });

    test('should use a custom key', () async {
      SharedPreferences.setMockInitialValues({'app_theme': 'dark'});
      final controller = ThemeModeController(
        store: const SharedPreferencesThemeModeStore(key: 'app_theme'),
      );
      await controller.load();
      expect(controller.value, ThemeMode.dark);
    });

    test('should report storage failures and keep the mode applied', () async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);

      final controller = ThemeModeController(store: _FailingStore());
      await controller.load();
      expect(controller.value, ThemeMode.system);

      await controller.select(ThemeMode.dark);
      expect(controller.value, ThemeMode.dark);
      expect(reported, hasLength(2));
    });
  });
}
