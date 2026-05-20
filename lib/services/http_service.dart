import 'package:http/http.dart' as http;

class HttpService {
  static const String baseUrl = 'https://bi.dev.icam.school/drone/recordLocation.php';

  Future<void> sendLocation({
    required String fileName,
    required String lat,
    required String lon,
    required String action,
  }) async {
    final uri = Uri.parse(baseUrl).replace(queryParameters: {
      'fileName': fileName,
      'lat': lat,
      'lon': lon,
      'action': action,
    });
    try {
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('Erreur serveur ');
      }
    } catch (e) {
      rethrow;
    }
  }
}
