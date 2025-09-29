import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _themeKey = 'theme_mode';
  
  final _themeMode = ThemeMode.system.obs;
  
  ThemeMode get themeMode => _themeMode.value;
  
  bool get isDarkMode => _themeMode.value == ThemeMode.dark;
  
  @override
  void onInit() {
    super.onInit();
    _loadThemeMode();
  }
  
  void toggleTheme() {
    if (_themeMode.value == ThemeMode.light) {
      _themeMode.value = ThemeMode.dark;
    } else if (_themeMode.value == ThemeMode.dark) {
      _themeMode.value = ThemeMode.system;
    } else {
      _themeMode.value = ThemeMode.light;
    }
    _saveThemeMode();
  }
  
  void setThemeMode(ThemeMode mode) {
    _themeMode.value = mode;
    _saveThemeMode();
  }
  
  void setLightTheme() {
    _themeMode.value = ThemeMode.light;
    _saveThemeMode();
  }
  
  void setDarkTheme() {
    _themeMode.value = ThemeMode.dark;
    _saveThemeMode();
  }
  
  void setSystemTheme() {
    _themeMode.value = ThemeMode.system;
    _saveThemeMode();
  }
  
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_themeKey) ?? 0;
      _themeMode.value = ThemeMode.values[themeIndex];
    } catch (e) {
      print('Error loading theme mode: $e');
      _themeMode.value = ThemeMode.system;
    }
  }
  
  Future<void> _saveThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, _themeMode.value.index);
    } catch (e) {
      print('Error saving theme mode: $e');
    }
  }
}
