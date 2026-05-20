import 'package:flutter/material.dart';
import 'package:usb_serial/usb_serial.dart';
import 'package:provider/provider.dart';
import '../services/serial_telemetry_service.dart';
import '../providers/telemetry_provider.dart';

class SerialTelemetryScreen extends StatefulWidget {
  const SerialTelemetryScreen({Key? key}) : super(key: key);

  @override
  State<SerialTelemetryScreen> createState() => _SerialTelemetryScreenState();
}

class _SerialTelemetryScreenState extends State<SerialTelemetryScreen> {
  List<UsbDevice> _devices = [];
  bool _scanning = false;
  UsbDevice? _selectedDevice;

  @override
  void initState() {
    super.initState();
    _scanDevices();
  }

  Future<void> _scanDevices() async {
    setState(() => _scanning = true);
    try {
      _devices = await SerialTelemetryService.getAvailableDevices();
    } catch (_) {}
    setState(() => _scanning = false);
  }

  void _connect(UsbDevice device) async {
    final provider = context.read<TelemetryProvider>();
    await provider.connectSerial(device);
    setState(() => _selectedDevice = device);
  }

  void _disconnect() {
    final provider = context.read<TelemetryProvider>();
    provider.disconnect();
    setState(() => _selectedDevice = null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TelemetryProvider>();
    final isConnected = provider.connected &&
        provider.connectionType == ConnectionType.serial;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Module Télémétrie USB'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _scanDevices),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Périphériques série détectés',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (_scanning)
                      const Center(child: CircularProgressIndicator())
                    else if (_devices.isEmpty)
                      const Text('Aucun périphérique USB série trouvé.',
                          style: TextStyle(color: Colors.grey))
                    else
                      ..._devices.map((device) => ListTile(
                        leading: const Icon(Icons.usb),
                        title: Text(device.productName ?? 'Périphérique inconnu'),
                        subtitle: Text(
                            '${device.manufacturerName ?? ""} - ${device.deviceId}'),
                        trailing: isConnected &&
                            _selectedDevice?.deviceId == device.deviceId
                            ? ElevatedButton(
                          onPressed: _disconnect,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          child: const Text('Déconnecter'),
                        )
                            : ElevatedButton(
                          onPressed: () => _connect(device),
                          child: const Text('Connecter'),
                        ),
                      )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (isConnected)
              Card(
                color: Colors.green.shade900,
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.greenAccent),
                      SizedBox(width: 12),
                      Text('Connecté au module série',
                          style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Instructions :\n'
                  '1. Branchez le module de télémétrie via un câble OTG.\n'
                  '2. Appuyez sur "Rafraîchir" pour lister les appareils.\n'
                  '3. Sélectionnez le module dans la liste et appuyez sur "Connecter".\n'
                  '4. Retournez à l\'onglet Télémétrie pour voir les données.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}