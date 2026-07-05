import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ReservationService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<bool> createReservation({
    required int voitureId,
    int? assuranceId,
    required String start_time,
    required String end_time,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    final response = await http.post(
      Uri.parse("$baseUrl/reservations"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "voiture_id": voitureId,
        "assurance_id": assuranceId,
        "start_time": start_time,
        "end_time": end_time,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print("Erreur reservation: $data");
      return false;
    }
  }

  Future<List<dynamic>> getMesReservations(int userId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/mes-reservations/$userId"),
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Erreur load reservations: ${response.body}");
      return [];
    }
  }

  Future<bool> annulerReservation(int id) async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    final response = await http.post(
      Uri.parse("$baseUrl/reservations/$id/annuler"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    return response.statusCode == 200;
  }
}
