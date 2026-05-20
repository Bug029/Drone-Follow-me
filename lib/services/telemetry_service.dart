import 'dart:async';
import 'dart:math';

class TelemetryService {
  Timer? _mockTimer;

  void startMockTelemetry(Function(Map<String, dynamic>) onData) {
    final random = Random();
    _mockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final data = {
        'altitude': (10.0 + random.nextDouble() * 20).toStringAsFixed(1),
        'speed': (5.0 + random.nextDouble() * 10).toStringAsFixed(1),
        'battery': 100 - random.nextInt(10),
        'mode': random.nextBool() ? 'GUIDED' : 'LOITER',
        'armed': random.nextBool(),
      };
      onData(data);
    });
  }

  void stopMockTelemetry() {
    _mockTimer?.cancel();
    _mockTimer = null;
  }
}
