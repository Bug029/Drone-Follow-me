import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../services/gps_service.dart';
import '../services/http_service.dart';             // conservé pour la compatibilité, mais inutilisé ici
import '../services/preferences_service.dart';
import '../services/raspberry_pi_service.dart';   // <-- pour communiquer avec le serveur Flask

class FollowMeProvider extends ChangeNotifier {
  bool _enabled = false;
  String? _latitude;
  String? _longitude;
  String? _error;
  String _fileName = 'flutter_group1.txt';
  int _sendIntervalSeconds = 1;
  Timer? _timer;
  final GpsService _gpsService = GpsService();
  final HttpService _httpService = HttpService();   // gardé pour d'éventuelles extensions

  bool get enabled => _enabled;
  String? get latitude => _latitude;
  String? get longitude => _longitude;
  String? get error => _error;
  String get fileName => _fileName;
  int get sendIntervalSeconds => _sendIntervalSeconds;

  FollowMeProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    _fileName = await PreferencesService.getFileName();
    _sendIntervalSeconds = await PreferencesService.getInterval();
    notifyListeners();
  }

  void setFileName(String name) {
    _fileName = name;
    PreferencesService.setFileName(name);
    notifyListeners();
  }

  void setSendInterval(int seconds) {
    if (seconds < 1) seconds = 1;
    _sendIntervalSeconds = seconds;
    PreferencesService.setInterval(seconds);
    if (_enabled) {
      _stopTimer();
      _startTimer();
    }
    notifyListeners();
  }

  Future<void> toggleFollowMe(bool value) async {
    _enabled = value;
    if (_enabled) {
      final hasPermission = await _gpsService.requestPermission();
      if (!hasPermission) {
        _error = 'Permission GPS refusée';
        _enabled = false;
        notifyListeners();
        return;
      }
      _startTimer();
      // Service de fond (mobile uniquement)
      final service = FlutterBackgroundService();
      final isRunning = await service.isRunning();
      if (!isRunning) {
        await service.startService();
      }
    } else {
      _stopTimer();
      final service = FlutterBackgroundService();
      service.invoke('stop');
    }
    notifyListeners();
  }

  // Envoi d'une commande d'atterrissage à la position actuelle
  Future<void> sendLandCommand() async {
    final pos = await _gpsService.getPosition();
    if (pos != null) {
      _latitude = pos.latitude.toString();
      _longitude = pos.longitude.toString();
    }
    if (_latitude != null && _longitude != null) {
      try {
        // Envoie l'ordre d'atterrissage au serveur Flask
        final rpiService = RaspberryPiService(host: '127.0.0.1', port: 5000);
        await rpiService.sendLocation(
          double.parse(_latitude!),
          double.parse(_longitude!),
          'Land',
        );
        _error = null;
      } catch (e) {
        _error = 'Erreur envoi Land : $e';
      }
    } else {
      _error = 'Impossible d’obtenir la position pour l’atterrissage';
    }
    notifyListeners();
  }

  // Envoi périodique de la position (mode "Go")
  Future<void> _updateAndSend() async {
    try {
      final pos = await _gpsService.getPosition();
      if (pos != null) {
        _latitude = pos.latitude.toString();
        _longitude = pos.longitude.toString();
        _error = null;
        // Envoi au serveur Flask local (au lieu du serveur PHP)
        final rpiService = RaspberryPiService(host: '127.0.0.1', port: 5000);
        await rpiService.sendLocation(pos.latitude, pos.longitude, 'Go');
      } else {
        _error = 'Position GPS non disponible';
      }
    } catch (e) {
      _error = 'Erreur GPS : $e';
    }
    notifyListeners();
  }

  void _startTimer() {
    _updateAndSend();   // premier envoi immédiat
    _timer = Timer.periodic(Duration(seconds: _sendIntervalSeconds), (_) {
      _updateAndSend();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}