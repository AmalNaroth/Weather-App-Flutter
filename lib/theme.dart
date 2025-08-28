import 'package:flutter/material.dart';

class CustomTheme with ChangeNotifier {
  // Track dark mode using a simple flag
  bool _isLightTheme = false;

  // Getter & setter
  bool get isLightTheme => _isLightTheme;

  set isLightTheme(bool value) {
    _isLightTheme = value;
    notifyListeners();
  }

  // Get theme based on system (used only if you want auto mode)
  ThemeData themeFromSystem(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.light
        ? ThemeData.light()
        : ThemeData.dark();
  }

  // Get theme based on manual toggle
  ThemeData currentTheme() {
    return _isLightTheme ? ThemeData.light() : ThemeData.dark();
  }
}
