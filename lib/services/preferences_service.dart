import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _fileNameKey = 'fileName';
  static const _intervalKey = 'interval';
  static const _realHostKey = 'realHost';
  static const _realPortKey = 'realPort';
  static const _useRealKey = 'useReal';
  static const _consoleIpKey = 'consoleIp';
  static const _consolePortKey = 'consolePort';

  // --- FileName ---
  static Future<String> getFileName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fileNameKey) ?? 'flutter_group1.txt';
  }

  static Future<void> setFileName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fileNameKey, value);
  }

  // --- Interval ---
  static Future<int> getInterval() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_intervalKey) ?? 1;
  }

  static Future<void> setInterval(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_intervalKey, value);
  }

  // --- Telemetry ---
  static Future<String> getRealHost() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_realHostKey) ?? '192.168.1.100';
  }

  static Future<void> setRealHost(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_realHostKey, value);
  }

  static Future<int> getRealPort() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_realPortKey) ?? 14555;
  }

  static Future<void> setRealPort(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_realPortKey, value);
  }

  static Future<bool> getUseReal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_useRealKey) ?? false;
  }

  static Future<void> setUseReal(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useRealKey, value);
  }

  // --- Console ---
  static Future<String> getConsoleIp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_consoleIpKey) ?? '192.168.1.100';
  }

  static Future<void> setConsoleIp(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_consoleIpKey, value);
  }

  static Future<int> getConsolePort() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_consolePortKey) ?? 14550;
  }

  static Future<void> setConsolePort(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_consolePortKey, value);
  }
}