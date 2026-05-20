import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/telemetry_provider.dart';

class RaspberryPiScreen extends StatefulWidget {
  const RaspberryPiScreen({Key? key}) : super(key: key);

  @override
  State<RaspberryPiScreen> createState() => _RaspberryPiScreenState();
}

class _RaspberryPiScreenState extends State<RaspberryPiScreen> {
  final TextEditingController _ipController = TextEditingController();
  final TextEditingController _portController = TextEditingController(text: '5000');
  bool _isConnected = false;

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    super.dispose();
  }

  void _connect() {
    final ip = _ipController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 5000;
    final provider = context.read<TelemetryProvider>();
    provider.setUseRpiServer(true);
    provider.connectRpi(ip, port);
    setState(() => _isConnected = true);
  }

  void _disconnect() {
    final provider = context.read<TelemetryProvider>();
    provider.setUseRpiServer(false);
    provider.disconnect();
    setState(() => _isConnected = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion Raspberry Pi'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Adresse du serveur Flask', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ipController,
                      decoration: const InputDecoration(
                        labelText: 'IP du Raspberry Pi',
                        border: OutlineInputBorder(),
                        hintText: '192.168.1.100',
                        prefixIcon: Icon(Icons.computer),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _portController,
                      decoration: const InputDecoration(
                        labelText: 'Port',
                        border: OutlineInputBorder(),
                        hintText: '5000',
                        prefixIcon: Icon(Icons.settings_ethernet),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (!_isConnected)
              ElevatedButton.icon(
                onPressed: _connect,
                icon: const Icon(Icons.wifi),
                label: const Text('Se connecter au serveur'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _disconnect,
                icon: const Icon(Icons.wifi_off),
                label: const Text('Déconnecter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            if (_isConnected)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Connecté au serveur RPi. Les données télémétriques sont actualisées chaque seconde.'),
              ),
            const Divider(),
            const Text('Le serveur Flask doit être lancé sur le Raspberry Pi (port 5000 par défaut).',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}