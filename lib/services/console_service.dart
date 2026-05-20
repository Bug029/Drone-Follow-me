import 'dart:async';
import 'dart:io';

class ConsoleService {
  RawDatagramSocket? _socket;
  StreamSubscription? _subscription;
  final String host;
  final int port;
  Function(String)? onResponse;

  ConsoleService({required this.host, required this.port});

  Future<void> connect() async {
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    _subscription = _socket!.listen((event) {
      if (event == RawSocketEvent.read) {
        final datagram = _socket!.receive();
        if (datagram != null) {
          onResponse?.call(String.fromCharCodes(datagram.data));
        }
      }
    });
  }

  void sendCommand(String command) {
    if (_socket != null) {
      _socket!.send(command.codeUnits, InternetAddress(host), port);
    }
  }

  void disconnect() {
    _subscription?.cancel();
    _socket?.close();
  }
}