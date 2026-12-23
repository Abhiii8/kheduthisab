import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String keyDefaultUnit = 'default_unit';
  static const String keyKgPerMann = 'kg_per_mann';
  static const String keyFiscalYearEnabled = 'fiscal_year_enabled';

  String _defaultUnit = 'mann';
  double _kgPerMann = 20.0;
  bool _isFiscalYearEnabled = true;
  bool _isBiometricEnabled = false;

  String get defaultUnit => _defaultUnit;
  double get kgPerMann => _kgPerMann;
  bool get isFiscalYearEnabled => _isFiscalYearEnabled;
  bool get isBiometricEnabled => _isBiometricEnabled;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _defaultUnit = prefs.getString(keyDefaultUnit) ?? 'mann';
    _kgPerMann = prefs.getDouble(keyKgPerMann) ?? 20.0;
    _isFiscalYearEnabled = prefs.getBool(keyFiscalYearEnabled) ?? true;
    _isBiometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    notifyListeners();
  }

  Future<void> setDefaultUnit(String unit) async {
    _defaultUnit = unit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyDefaultUnit, unit);
    notifyListeners();
  }

  Future<void> setKgPerMann(double value) async {
    _kgPerMann = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(keyKgPerMann, value);
    notifyListeners();
  }

  Future<void> setFiscalYearEnabled(bool value) async {
    _isFiscalYearEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyFiscalYearEnabled, value);
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool value) async {
    _isBiometricEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', value);
    notifyListeners();
  }
}
