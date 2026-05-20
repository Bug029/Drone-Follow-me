import 'package:http/http.dart' as http;

class HttpService {
  // Pour le serveur de l'école :
  static const String baseUrl = 'https://bi.dev.icam.school/drone/recordLocation.php';

  // Pour ton serveur local (Flask) décommente la ligne suivante et commente celle du dessus :
  // static const String baseUrl = 'http://127.0.0.1:5000/drone/recordLocation.php';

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
        throw Exception('Erreur serveur ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}