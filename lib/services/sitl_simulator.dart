import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

class SitlSimulator {
  RawDatagramSocket? _socket;
  Timer? _timer;
  double _droneLat = 48.8566;
  double _droneLon = 2.3522;
  double _heading = 0.0;

  Function(double lat, double lon, double heading)? onUpdate;

  Future<void> start(String targetHost, int targetPort, {Function(double, double, double)? onUpdate}) async {
    this.onUpdate = onUpdate;
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    final random = Random();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _droneLat += (random.nextDouble() - 0.5) * 0.0001;
      _droneLon += (random.nextDouble() - 0.5) * 0.0001;
      _heading += (random.nextDouble() - 0.5) * 10;
      final data = json.encode({
        'altitude': 10.0 + random.nextDouble() * 5,
        'speed': 2.0 + random.nextDouble() * 3,
        'battery': 100 - random.nextInt(5),
        'mode': 'GUIDED',
        'armed': true,
        'lat': _droneLat,
        'lon': _droneLon,
        'heading': _heading,
      });
      _socket?.send(data.codeUnits, InternetAddress(targetHost), targetPort);
      onUpdate?.call(_droneLat, _droneLon, _heading);
    });
  }

  void stop() {
    _timer?.cancel();
    _socket?.close();
  }
}