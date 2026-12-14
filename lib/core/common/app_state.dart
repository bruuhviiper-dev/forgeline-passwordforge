import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _onboardingDone = false;
  bool get onboardingDone => _onboardingDone;

  int _operationsToday = 0;
  int get operationsToday => _operationsToday;
  static const int freeOperationLimit = 3;
  bool get canOperate => _operationsToday < freeOperationLimit;
  int get operationsLeft => (freeOperationLimit - _operationsToday).clamp(0, freeOperationLimit);

  static const _keyTheme      = 'theme_mode';
  static const _keyOnboarding = 'onboarding_done';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(_keyTheme);
    _themeMode = t == 'light'
        ? ThemeMode.light
        : t == 'dark' ? ThemeMode.dark : ThemeMode.system;
    _onboardingDone = prefs.getBool(_keyOnboarding) ?? false;
    await _loadOperationsToday(prefs);
    notifyListeners();
  }

  Future<void> _loadOperationsToday(SharedPreferences prefs) async {
    _operationsToday = prefs.getInt(_todayKey()) ?? 0;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    final key = mode == ThemeMode.light ? 'light' : mode == ThemeMode.dark ? 'dark' : 'system';
    await prefs.setString(_keyTheme, key);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarding, true);
    notifyListeners();
  }

  Future<void> incrementOperations() async {
    _operationsToday++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_todayKey(), _operationsToday);
    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return 'operations_${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
  }
}
