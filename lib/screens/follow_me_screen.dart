import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/follow_me_provider.dart';
import '../providers/telemetry_provider.dart';

class FollowMeScreen extends StatefulWidget {
  const FollowMeScreen({Key? key}) : super(key: key);

  @override
  State<FollowMeScreen> createState() => _FollowMeScreenState();
}

class _FollowMeScreenState extends State<FollowMeScreen> {
  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowMeProvider>();
    final telemetryProvider = context.watch<TelemetryProvider>();

    double? lat = double.tryParse(followProvider.latitude ?? '');
    double? lon = double.tryParse(followProvider.longitude ?? '');
    final center = (lat != null && lon != null)
        ? LatLng(lat, lon)
        : const LatLng(48.8566, 2.3522);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Follow Me'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Activation
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: SwitchListTile(
                title: const Text('Suivi GPS'),
                subtitle: Text(followProvider.enabled ? 'Actif' : 'Inactif'),
                value: followProvider.enabled,
                activeColor: Colors.greenAccent,
                onChanged: (val) => followProvider.toggleFollowMe(val),
              ),
            ),
          ),
          // Carte
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                center: center,
                zoom: 18.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: center,
                      child: const Icon(Icons.my_location, color: Colors.blue, size: 40),
                    ),
                    if (telemetryProvider.connected)
                      Marker(
                        point: LatLng(telemetryProvider.droneLat, telemetryProvider.droneLon),
                        child: Transform.rotate(
                          angle: telemetryProvider.heading * (3.14159 / 180),
                          child: const Icon(Icons.flight, color: Colors.red, size: 40),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Barre inférieure coordonnées & boutons
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildCoordinateTile('Lat', followProvider.latitude ?? '--'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildCoordinateTile('Lon', followProvider.longitude ?? '--'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => followProvider.sendLandCommand(),
                    icon: const Icon(Icons.flight_land),
                    label: const Text('Atterrir ici (LAND)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade800,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Fichier (fileName)',
                    border: OutlineInputBorder(),
                    hintText: 'ex: mon_drone.txt',
                  ),
                  onChanged: (val) => followProvider.setFileName(val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateTile(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontFamily: 'monospace', fontSize: 14)),
          ],
        ),
      ),
    );
  }
}