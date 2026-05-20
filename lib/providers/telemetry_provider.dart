import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:usb_serial/usb_serial.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/telemetry_service.dart';
import '../services/real_telemetry_service.dart';
import '../services/serial_telemetry_service.dart';
import '../services/sitl_simulator.dart';
import '../services/preferences_service.dart';
import '../services/raspberry_pi_service.dart';   // <-- NOUVEAU

enum ConnectionType { none, mock, realUdp, serial, rpiServer }   // <-- Ajout de rpiServer

class TelemetryProvider extends ChangeNotifier {
  final TelemetryService _mockService = TelemetryService();
  RealTelemetryService? _realService;
  SerialTelemetryService? _serialService;
  SitlSimulator? _sitlSim;
  RaspberryPiService? _rpiService;   // <-- NOUVEAU
  Timer? _rpiTimer;                  // <-- Timer pour le polling HTTP

  bool _connected = false;
  double _altitude = 0.0;
  double _speed = 0.0;
  int _battery = 100;
  String _flightMode = 'STABILIZE';
  bool _armed = false;
  String _status = 'Déconnecté';
  ConnectionType _connectionType = ConnectionType.none;

  double _droneLat = 48.8566;
  double _droneLon = 2.3522;
  double _heading = 0.0;

  String _realHost = '192.168.1.100';
  int _realPort = 14555;
  bool _useRealTelemetry = false;
  bool _useSitl = false;
  bool _useRpiServer = false;   // <-- NOUVEAU

  // ---------- Getters ----------
  bool get connected => _connected;
  double get altitude => _altitude;
  double get speed => _speed;
  int get battery => _battery;
  String get flightMode => _flightMode;
  bool get armed => _armed;
  String get status => _status;
  double get droneLat => _droneLat;
  double get droneLon => _droneLon;
  double get heading => _heading;
  String get realHost => _realHost;
  int get realPort => _realPort;
  bool get useRealTelemetry => _useRealTelemetry;
  bool get useSitl => _useSitl;
  bool get useRpiServer => _useRpiServer;   // <-- NOUVEAU
  ConnectionType get connectionType => _connectionType;

  TelemetryProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    _realHost = await PreferencesService.getRealHost();
    _realPort = await PreferencesService.getRealPort();
    _useRealTelemetry = await PreferencesService.getUseReal();
    notifyListeners();
  }

  void setRealTelemetryConfig({required bool useReal, String? host, int? port}) {
    _useRealTelemetry = useReal;
    if (host != null) _realHost = host;
    if (port != null) _realPort = port;
    PreferencesService.setUseReal(useReal);
    PreferencesService.setRealHost(_realHost);
    PreferencesService.setRealPort(_realPort);
    notifyListeners();
  }

  void setUseSitl(bool value) {
    _useSitl = value;
    if (_useSitl) {
      _startSitl();
    } else {
      _sitlSim?.stop();
    }
    notifyListeners();
  }

  // Activation du mode Raspberry Pi
  void setUseRpiServer(bool value) {
    _useRpiServer = value;
    if (!value) {
      _disconnectRpi();
    }
    notifyListeners();
  }

  // Connexion standard (mock ou réel UDP)
  void connect() {
    if (_useRealTelemetry) {
      _connectReal();
    } else {
      _connectMock();
    }
    if (_useSitl) {
      _startSitl();
    }
  }

  // Nouvelle connexion série USB
  Future<void> connectSerial(UsbDevice device) async {
    _serialService = SerialTelemetryService();
    _serialService!.onData = (data) {
      _updateData(
        altitude: (data['altitude'] as num?)?.toDouble() ?? _altitude,
        speed: (data['speed'] as num?)?.toDouble() ?? _speed,
        battery: (data['battery'] as num?)?.toInt() ?? _battery,
        mode: data['mode'] as String? ?? _flightMode,
        armed: data['armed'] as bool? ?? _armed,
        droneLat: (data['lat'] as num?)?.toDouble() ?? _droneLat,
        droneLon: (data['lon'] as num?)?.toDouble() ?? _droneLon,
        heading: (data['heading'] as num?)?.toDouble() ?? _heading,
        status: 'Connecté (série)',
      );
    };
    _serialService!.onError = (err) {
      _status = 'Erreur série : $err';
      notifyListeners();
    };
    await _serialService!.connect(device);
    _connectionType = ConnectionType.serial;
    _updateData(
      altitude: _altitude,
      speed: _speed,
      battery: _battery,
      mode: _flightMode,
      armed: _armed,
      status: 'Connecté (série)',
    );
  }

  // NOUVELLE CONNEXION RASPBERRY PI (HTTP polling)
  void connectRpi(String host, int port) {
    _rpiService = RaspberryPiService(host: host, port: port);
    _rpiTimer?.cancel();
    _rpiTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!_useRpiServer) return;
      try {
        final data = await _rpiService!.getTelemetry();
        _updateData(
          altitude: (data['altitude'] as num?)?.toDouble() ?? _altitude,
          speed: (data['speed'] as num?)?.toDouble() ?? _speed,
          battery: (data['battery'] as num?)?.toInt() ?? _battery,
          mode: data['mode'] as String? ?? _flightMode,
          armed: data['armed'] as bool? ?? _armed,
          droneLat: (data['lat'] as num?)?.toDouble() ?? _droneLat,
          droneLon: (data['lon'] as num?)?.toDouble() ?? _droneLon,
          heading: (data['heading'] as num?)?.toDouble() ?? _heading,
          status: 'Connecté (RPi server)',
        );
      } catch (_) {}
    });
    _connectionType = ConnectionType.rpiServer;
    _updateData(
      altitude: _altitude,
      speed: _speed,
      battery: _battery,
      mode: _flightMode,
      armed: _armed,
      status: 'Connecté (RPi server)',
    );
  }

  void _disconnectRpi() {
    _rpiTimer?.cancel();
    _rpiTimer = null;
    _rpiService = null;
  }

  void disconnect() {
    if (_connectionType == ConnectionType.serial) {
      _serialService?.disconnect();
    } else if (_connectionType == ConnectionType.rpiServer) {
      _disconnectRpi();
    } else if (_useRealTelemetry) {
      _realService?.disconnect();
    } else {
      _mockService.stopMockTelemetry();
    }
    if (_useSitl) {
      _sitlSim?.stop();
    }
    _connected = false;
    _connectionType = ConnectionType.none;
    _status = 'Déconnecté';
    notifyListeners();
  }

  // --- méthodes privées existantes (inchangées) ---
  void _connectMock() {
    _mockService.startMockTelemetry((data) {
      _updateData(
        altitude: double.tryParse(data['altitude'] as String? ?? '') ?? 0.0,
        speed: double.tryParse(data['speed'] as String? ?? '') ?? 0.0,
        battery: data['battery'] as int? ?? 100,
        mode: data['mode'] as String? ?? 'UNKNOWN',
        armed: data['armed'] as bool? ?? false,
        status: 'Connecté (simulation)',
        droneLat: 48.8566 + (Random().nextDouble() - 0.5) * 0.01,
        droneLon: 2.3522 + (Random().nextDouble() - 0.5) * 0.01,
        heading: Random().nextDouble() * 360,
      );
    });
    _connectionType = ConnectionType.mock;
    _updateData(
      altitude: _altitude,
      speed: _speed,
      battery: _battery,
      mode: _flightMode,
      armed: _armed,
      status: 'Connecté (simulation)',
    );
  }

  void _connectReal() {
    _realService = RealTelemetryService(
      host: _realHost,
      port: _realPort,
      onData: (data) {
        _updateData(
          altitude: (data['altitude'] as num?)?.toDouble() ?? _altitude,
          speed: (data['speed'] as num?)?.toDouble() ?? _speed,
          battery: (data['battery'] as num?)?.toInt() ?? _battery,
          mode: data['mode'] as String? ?? _flightMode,
          armed: data['armed'] as bool? ?? _armed,
          droneLat: (data['lat'] as num?)?.toDouble() ?? _droneLat,
          droneLon: (data['lon'] as num?)?.toDouble() ?? _droneLon,
          heading: (data['heading'] as num?)?.toDouble() ?? _heading,
          status: 'Connecté (réel)',
        );
      },
    );
    _realService!.connect();
    _connectionType = ConnectionType.realUdp;
    _updateData(
      altitude: _altitude,
      speed: _speed,
      battery: _battery,
      mode: _flightMode,
      armed: _armed,
      status: 'Connecté (réel)',
    );
  }

  void _startSitl() {
    _sitlSim = SitlSimulator();
    _sitlSim!.start(_realHost, _realPort, onUpdate: (lat, lon, heading) {
      if (_useSitl) {
        _updateData(
          altitude: 10.0,
          speed: 2.0,
          battery: 90,
          mode: 'GUIDED',
          armed: true,
          droneLat: lat,
          droneLon: lon,
          heading: heading,
          status: 'Connecté (simulation avancée)',
        );
      }
    });
  }

  void _updateData({
    required double altitude,
    required double speed,
    required int battery,
    required String mode,
    required bool armed,
    String? status,
    double? droneLat,
    double? droneLon,
    double? heading,
  }) {
    int oldBattery = _battery;
    _altitude = altitude;
    _speed = speed;
    _battery = battery;
    _flightMode = mode;
    _armed = armed;
    if (status != null) _status = status;
    if (droneLat != null) _droneLat = droneLat;
    if (droneLon != null) _droneLon = droneLon;
    if (heading != null) _heading = heading;
    _connected = true;

    if (oldBattery > 20 && _battery <= 20) {
      _triggerLowBatteryAlert();
    }
    notifyListeners();
  }

  void _triggerLowBatteryAlert() async {
    try {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        Vibration.vibrate(pattern: [500, 500]);
      }
      final player = AudioPlayer();
      await player.play(AssetSource('sounds/low_battery.mp3'));
    } catch (_) {}
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}