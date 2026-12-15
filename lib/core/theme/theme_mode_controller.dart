import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app theme: the phone's setting (default), light or dark.
/// Changing it repaints the app at once and is stored on the device.
// Only on this device: the account has no theme field (DP-087).
class ThemeModeController extends ChangeNotifier {
  ThemeModeController({ThemeMode initial = ThemeMode.system}) : _mode = initial;

  static const _key = 'ui-theme';

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  /// Reads the stored choice; anything missing or unknown follows the phone.
  Future<void> load() async {
    try {
      final stored = (await SharedPreferences.getInstance()).getString(_key);
      _apply(_fromName(stored) ?? ThemeMode.system);
    } catch (_) {
      // Without storage the app keeps the current theme for this run.
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _apply(mode);
    try {
      await (await SharedPreferences.getInstance()).setString(_key, mode.name);
    } catch (_) {
      // The theme stays applied for this run even if it can't be stored.
    }
  }

  static ThemeMode? _fromName(String? name) =>
      ThemeMode.values.where((mode) => mode.name == name).firstOrNull;

  void _apply(ThemeMode mode) {
    _mode = mode;
    notifyListeners();
  }
}

/// Exposes the [ThemeModeController] to the widget tree.
class ThemeModeScope extends InheritedNotifier<ThemeModeController> {
  const ThemeModeScope({
    super.key,
    required ThemeModeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeModeController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ThemeModeScope>()?.notifier;
}
