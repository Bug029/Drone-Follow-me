import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/telemetry_provider.dart';

class TelemetryScreen extends StatelessWidget {
  const TelemetryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TelemetryProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Télémétrie'),
        centerTitle: true,
      ),
      body: provider.connected
          ? _connectedView(provider, context)
          : _disconnectedView(provider, context),
    );
  }

  Widget _connectedView(TelemetryProvider provider, BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Jauge de batterie circulaire
          SizedBox(
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 130,
                  height: 130,
                  child: CircularProgressIndicator(
                    value: provider.battery / 100,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.shade800,
                    color: provider.battery > 30 ? Colors.green : Colors.red,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${provider.battery}%',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const Text('Batterie', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Grille de données
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildInfoCard('Altitude', '${provider.altitude.toStringAsFixed(1)} m', Icons.height, Colors.blue),
              _buildInfoCard('Vitesse', '${provider.speed.toStringAsFixed(1)} m/s', Icons.speed, Colors.orange),
              _buildInfoCard('Mode', provider.flightMode, Icons.flight, Colors.purple),
              _buildInfoCard('Armé', provider.armed ? 'Oui' : 'Non', Icons.lock, provider.armed ? Colors.green : Colors.red),
            ],
          ),
          const SizedBox(height: 24),
          // Statut
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade200, size: 20),
                const SizedBox(width: 8),
                Text(provider.status, style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => provider.disconnect(),
            icon: const Icon(Icons.link_off),
            label: const Text('Déconnecter'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _disconnectedView(TelemetryProvider provider, BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.signal_wifi_off, size: 80, color: Colors.grey.shade600),
          const SizedBox(height: 16),
          Text('Déconnecté', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(provider.status, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => provider.connect(),
            icon: const Icon(Icons.sensors),
            label: const Text('Connecter'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}