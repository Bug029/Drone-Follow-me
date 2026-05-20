import 'dart:async';
import 'dart:convert';
import 'dart:io';

class RealTelemetryService {
  RawDatagramSocket? _socket;
  StreamSubscription? _subscription;
  final String host;
  final int port;
  Function(Map<String, dynamic>)? onData;

  RealTelemetryService({
    required this.host,
    required this.port,
    this.onData,
  });

  Future<void> connect() async {
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    _subscription = _socket!.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        final datagram = _socket!.receive();
        if (datagram != null) {
          try {
            final json = jsonDecode(utf8.decode(datagram.data));
            if (onData != null) onData!(json);
          } catch (_) {
            // paquet non JSON, ignoré
          }
        }
      }
    });
  }

  void disconnect() {
    _subscription?.cancel();
    _socket?.close();
    _socket = null;
  }
}