import 'dart:async';
import 'dart:typed_data';
import 'package:usb_serial/usb_serial.dart';

class SerialTelemetryService {
  UsbPort? _port;
  StreamSubscription? _subscription;
  Function(Map<String, dynamic>)? onData;
  Function(String)? onError;
  bool _connected = false;

  bool get isConnected => _connected;

  // Liste les périphériques série disponibles
  static Future<List<UsbDevice>> getAvailableDevices() async {
    return UsbSerial.listDevices();
  }

  Future<void> connect(UsbDevice device) async {
    try {
      _port = await device.create();
      if (_port == null) throw Exception('Impossible d’ouvrir le port série');
      await _port!.open();
      await _port!.setDTR(true);
      await _port!.setRTS(true);
      await _port!.setPortParameters(
        57600,               // baudrate standard des modules SiK
        UsbPort.DATABITS_8,
        UsbPort.STOPBITS_1,
        UsbPort.PARITY_NONE,
      );
      _connected = true;
      _subscription = _port!.inputStream?.listen(_parseData);
    } catch (e) {
      _connected = false;
      onError?.call('Erreur connexion série : $e');
    }
  }

  void disconnect() {
    _subscription?.cancel();
    _port?.close();
    _connected = false;
  }

  void _parseData(Uint8List data) {
    int i = 0;
    while (i < data.length - 8) {
      if (data[i] == 0xFE) {
        int len = data[i + 1];
        if (i + len + 8 <= data.length) {
          int msgId = data[i + 5];
          Uint8List payload = data.sublist(i + 8, i + 8 + len);
          _handleMessage(msgId, payload);
          i += len + 8;
        } else {
          i++;
        }
      } else {
        i++;
      }
    }
  }

  void _handleMessage(int msgId, Uint8List payload) {
    switch (msgId) {
      case 0: // HEARTBEAT
        if (payload.length >= 4) {
          int baseMode = payload[2];
          bool armed = (baseMode & 128) != 0;
          int customMode = payload[3];
          onData?.call({
            'armed': armed,
            'mode': customMode.toString(),
          });
        }
        break;
      case 1: // SYS_STATUS
        if (payload.length >= 6) {
          int battery = payload[4];
          onData?.call({'battery': battery});
        }
        break;
      case 33: // GLOBAL_POSITION_INT
        if (payload.length >= 28) {
          ByteData bd = ByteData.sublistView(payload);
          int lat = bd.getInt32(0, Endian.little);
          int lon = bd.getInt32(4, Endian.little);
          int alt = bd.getInt32(8, Endian.little);
          onData?.call({
            'lat': lat / 1e7,
            'lon': lon / 1e7,
            'altitude': alt / 1000.0,
          });
        }
        break;
      case 24: // GPS_RAW_INT
        if (payload.length >= 30) {
          ByteData bd = ByteData.sublistView(payload);
          double speed = bd.getUint16(20, Endian.little) / 100.0;
          double heading = bd.getUint16(24, Endian.little) / 100.0;
          onData?.call({'speed': speed, 'heading': heading});
        }
        break;
    }
  }
}