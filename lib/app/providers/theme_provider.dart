import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setTheme(bool isDark) {
    _isDarkMode = isDark;
    notifyListeners();
  }

  static ThemeProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ThemeProviderInherited>()?.provider;
  }
}

class _ThemeProviderInherited extends InheritedWidget {
  final ThemeProvider provider;

  const _ThemeProviderInherited({
    Key? key,
    required this.provider,
    required Widget child,
  }) : super(key: key, child: child);

  @override
  bool updateShouldNotify(_ThemeProviderInherited oldWidget) {
    return provider != oldWidget.provider;
  }
}

class ThemeProviderWidget extends StatelessWidget {
  final Widget child;
  final ThemeProvider provider;

  const ThemeProviderWidget({
    Key? key,
    required this.child,
    required this.provider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _ThemeProviderInherited(
      provider: provider,
      child: child,
    );
  }
}