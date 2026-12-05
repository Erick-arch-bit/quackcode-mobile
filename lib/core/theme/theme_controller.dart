import 'package:flutter/material.dart';
import '../storage/secure_storage.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  final SecureStorage _storage;

  ThemeController({SecureStorage? storage})
      : _storage = storage ?? SecureStorage();

  ThemeMode get mode => _mode;

  Future<void> load() async {
    final saved = await _storage.getTheme();
    _mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    await _storage.saveTheme(switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    notifyListeners();
  }
}

final themeController = ThemeController();
