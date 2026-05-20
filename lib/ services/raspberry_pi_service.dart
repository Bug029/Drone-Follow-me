import 'dart:convert';
import 'package:http/http.dart' as http;

class RaspberryPiService {
  final String baseUrl;

  RaspberryPiService({required String host, int port = 5000})
      : baseUrl = 'http://$host:$port';

  Future<Map<String, dynamic>> getTelemetry() async {
    final response = await http.get(Uri.parse('$baseUrl/telemetry'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Erreur télémétrie ${response.statusCode}');
    }
  }

  Future<void> sendLocation(double lat, double lon, String action) async {
    final response = await http.post(
      Uri.parse('$baseUrl/location'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'lat': lat, 'lon': lon, 'action': action}),
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur envoi position ${response.statusCode}');
    }
  }

  Future<void> sendCommand(String command) async {
    final response = await http.post(
      Uri.parse('$baseUrl/command'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'cmd': command}),
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur commande ${response.statusCode}');
    }
  }
}