import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:location_voiture/models/voiture.dart';

class VoitureService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<List<Voiture>> getVoitures() async {
    final response = await http.get(
      Uri.parse("$baseUrl/voitures"),
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);

      return data.map((e) => Voiture.fromJson(e)).toList();
    } else {
      throw Exception("Erreur chargement voitures");
    }
  }
}
