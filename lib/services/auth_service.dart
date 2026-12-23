import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  static final LocalAuthentication _auth = LocalAuthentication();
  static final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  static const String _keyPassword = 'user_password';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyIsFirstRun = 'is_first_run';
  static const String _keyUserId = 'user_id';

  static Future<bool> isBiometricAvailable() async {
    if (kIsWeb) return false;
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> authenticateWithBiometrics() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Authenticate to access Khedut Hisab',
        persistAcrossBackgrounding: true,
        biometricOnly: true,
      );
    } catch (e) {
      return false;
    }
  }

  static Future<void> setPassword(String password) async {
    await _secureStorage.write(key: _keyPassword, value: password);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsFirstRun, false);
  }

  static Future<bool> checkPassword(String password) async {
    final storedPassword = await _secureStorage.read(key: _keyPassword);
    return storedPassword == password;
  }

  static Future<bool> hasPassword() async {
    final storedPassword = await _secureStorage.read(key: _keyPassword);
    return storedPassword != null;
  }

  static Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, value);
  }

  static Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRememberMe) ?? false;
  }

  static Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsFirstRun) ?? true;
  }

  static Future<void> setUserId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, id);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  static const String _keyPasscode = 'user_passcode';

  static Future<void> setPasscode(String passcode) async {
    await _secureStorage.write(key: _keyPasscode, value: passcode);
  }

  static Future<bool> hasPasscode() async {
    final storedPasscode = await _secureStorage.read(key: _keyPasscode);
    return storedPasscode != null;
  }

  static Future<bool> checkPasscode(String passcode) async {
    final storedPasscode = await _secureStorage.read(key: _keyPasscode);
    return storedPasscode == passcode;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRememberMe);
    // Note: We don't remove the password or passcode, just the session/remember state.
  }
}
