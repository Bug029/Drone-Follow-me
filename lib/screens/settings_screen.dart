import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/follow_me_provider.dart';
import '../providers/console_provider.dart';
import '../providers/telemetry_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _altitudeController = TextEditingController(text: '10');
  final TextEditingController _speedController = TextEditingController(text: '5');

  @override
  void dispose() {
    _altitudeController.dispose();
    _speedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowMeProvider>();
    final consoleProvider = context.watch<ConsoleProvider>();
    final telemetryProvider = context.watch<TelemetryProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // ---------- SUIVI GPS ----------
          _buildSectionTitle('Suivi GPS'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Nom du fichier',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => followProvider.setFileName(val),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: followProvider.sendIntervalSeconds,
                    decoration: const InputDecoration(
                      labelText: 'Intervalle d\'envoi',
                      border: OutlineInputBorder(),
                    ),
                    items: [1, 2, 5, 10]
                        .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text('$s seconde${s > 1 ? 's' : ''}'),
                    ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) followProvider.setSendInterval(val);
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          // ---------- TÉLÉMÉTRIE ----------
          _buildSectionTitle('Télémétrie'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Utiliser connexion réelle (UDP)'),
                      Switch(
                        value: telemetryProvider.useRealTelemetry,
                        onChanged: (val) {
                          telemetryProvider.setRealTelemetryConfig(useReal: val);
                        },
                      ),
                    ],
                  ),
                  if (telemetryProvider.useRealTelemetry) ...[
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Adresse IP du serveur',
                        border: OutlineInputBorder(),
                        hintText: '192.168.1.100',
                      ),
                      onChanged: (val) {
                        telemetryProvider.setRealTelemetryConfig(
                          useReal: true,
                          host: val,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Port UDP',
                        border: OutlineInputBorder(),
                        hintText: '14555',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        final port = int.tryParse(val) ?? 14555;
                        telemetryProvider.setRealTelemetryConfig(
                          useReal: true,
                          port: port,
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mode simulation avancée (SITL)'),
                      Switch(
                        value: telemetryProvider.useSitl,
                        onChanged: (val) {
                          telemetryProvider.setUseSitl(val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          // ---------- CONSOLE ----------
          _buildSectionTitle('Console Mission Planner'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Adresse IP',
                      border: OutlineInputBorder(),
                      hintText: '192.168.1.100',
                    ),
                    onChanged: (val) {
                      consoleProvider.setConnectionDetails(val, consoleProvider.port);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                      hintText: '14550',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      final port = int.tryParse(val) ?? 14550;
                      consoleProvider.setConnectionDetails(consoleProvider.ipAddress, port);
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          // ---------- PARAMÈTRES DRONE ----------
          _buildSectionTitle('Paramètres drone'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _altitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Altitude de suivi (m)',
                      border: OutlineInputBorder(),
                      hintText: '10',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _speedController,
                    decoration: const InputDecoration(
                      labelText: 'Vitesse max (m/s)',
                      border: OutlineInputBorder(),
                      hintText: '5',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      final alt = double.tryParse(_altitudeController.text) ?? 10;
                      final speed = double.tryParse(_speedController.text) ?? 5;
                      Provider.of<ConsoleProvider>(context, listen: false)
                          .sendCommand('set alt $alt; set speed $speed');
                    },
                    icon: const Icon(Icons.send),
                    label: const Text('Envoyer paramètres'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.blueAccent,
      ),
    );
  }
}