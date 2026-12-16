import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('follows the phone when nothing is stored', () async {
    final controller = ThemeModeController();
    await controller.load();
    expect(controller.mode, ThemeMode.system);
  });

  test('restores the stored choice', () async {
    SharedPreferences.setMockInitialValues({'ui-theme': 'dark'});
    final controller = ThemeModeController();
    await controller.load();
    expect(controller.mode, ThemeMode.dark);
  });

  test('an unknown stored value follows the phone', () async {
    SharedPreferences.setMockInitialValues({'ui-theme': 'sepia'});
    final controller = ThemeModeController(initial: ThemeMode.light);
    await controller.load();
    expect(controller.mode, ThemeMode.system);
  });

  test(
    'a new choice is applied at once and kept for the next launch',
    () async {
      final controller = ThemeModeController();
      var notified = 0;
      controller.addListener(() => notified++);

      await controller.setMode(ThemeMode.dark);

      expect(controller.mode, ThemeMode.dark);
      expect(notified, 1);
      final next = ThemeModeController();
      await next.load();
      expect(next.mode, ThemeMode.dark);
    },
  );

  test('choosing the current mode again does nothing', () async {
    final controller = ThemeModeController(initial: ThemeMode.light);
    var notified = 0;
    controller.addListener(() => notified++);
    await controller.setMode(ThemeMode.light);
    expect(notified, 0);
  });
}
