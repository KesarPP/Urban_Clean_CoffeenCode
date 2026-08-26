import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8005'; // Use 10.0.2.2 for Android Emulator

  static Future<Map<String, dynamic>> checkDuplicate({
    required String category,
    required String description,
    required double lat,
    required double lng,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/check-duplicate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'category': category,
        'description': description,
        'location_coords': {'lat': lat, 'lng': lng},
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to check duplicates');
    }
  }

  static Future<List<dynamic>> getRecommendations() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/recommendations'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load recommendations');
    }
  }

  static Future<Map<String, dynamic>> notifyStatus({
    required String reportId,
    required String status,
    required String category,
    required String contact,
    required String preference,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/notify-status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'report_id': reportId,
        'status': status,
        'category': category,
        'contact': contact,
        'preference': preference,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to notify status');
    }
  }
}
