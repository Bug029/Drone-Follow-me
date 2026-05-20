import 'package:flutter/foundation.dart';
import '../services/console_service.dart';
import '../services/preferences_service.dart';

class ConsoleProvider extends ChangeNotifier {
  final List<String> _history = [];
  ConsoleService? _consoleService;

  String _ipAddress = '192.168.1.100';
  int _port = 14550;
  bool _isConnected = false;

  List<String> get history => _history;
  String get ipAddress => _ipAddress;
  int get port => _port;
  bool get isConnected => _isConnected;

  ConsoleProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    _ipAddress = await PreferencesService.getConsoleIp();
    _port = await PreferencesService.getConsolePort();
    notifyListeners();
  }

  void setConnectionDetails(String ip, int port) {
    _ipAddress = ip;
    _port = port;
    PreferencesService.setConsoleIp(ip);
    PreferencesService.setConsolePort(port);
    notifyListeners();
  }

  Future<void> connectToServer() async {
    if (_isConnected) return;
    _consoleService = ConsoleService(host: _ipAddress, port: _port);
    _consoleService!.onResponse = (msg) {
      _history.add('← $msg');
      notifyListeners();
    };
    await _consoleService!.connect();
    _isConnected = true;
    notifyListeners();
  }

  void sendCommand(String command) {
    if (!_isConnected) {
      _history.add('⚠️ Non connecté au serveur');
      notifyListeners();
      return;
    }
    _history.add('> $command');
    _consoleService?.sendCommand(command);
    notifyListeners();
  }

  void disconnect() {
    _consoleService?.disconnect();
    _isConnected = false;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}