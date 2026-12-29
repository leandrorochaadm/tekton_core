import 'package:flutter/material.dart';

import '../data/demo_brands.dart';

/// What the person changes at the top of the demo: the brand, light or dark, and reduce motion.
class DemoSettings extends ChangeNotifier {
  DemoBrand _brand = DemoBrand.pine;
  ThemeMode _themeMode = ThemeMode.light;
  bool _reduceMotion = false;

  DemoBrand get brand => _brand;
  ThemeMode get themeMode => _themeMode;

  /// Simulates the system "reduce motion" option, to compare the charts with and without effects.
  bool get reduceMotion => _reduceMotion;

  set brand(DemoBrand value) => _update(() => _brand = value);
  set themeMode(ThemeMode value) => _update(() => _themeMode = value);
  set reduceMotion(bool value) => _update(() => _reduceMotion = value);

  void _update(VoidCallback change) {
    change();
    notifyListeners();
  }
}
