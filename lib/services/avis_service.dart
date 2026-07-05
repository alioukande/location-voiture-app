import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AvisService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<bool> envoyerAvis({
    required int reservationId,
    required int note,
    required String commentaire,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.post(
      Uri.parse("$baseUrl/avis"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "reservation_id": reservationId,
        "note": note,
        "commentaire": commentaire,
      }),
    );

    print(response.statusCode);
    print(response.body);

    return response.statusCode == 201;
  }

  Future<List<dynamic>> getAvis(int voitureId) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("$baseUrl/voitures/$voitureId/avis"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }
}
