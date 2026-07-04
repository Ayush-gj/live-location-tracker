import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}

class AppThemeProvider extends InheritedNotifier<ThemeProvider> {
  const AppThemeProvider({
    super.key,
    required ThemeProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ThemeProvider of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppThemeProvider>()!.notifier!;
  }
}