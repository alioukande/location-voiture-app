import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/assurance.dart';

class AssuranceService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<List<Assurance>> getAssurances() async {
    final response = await http.get(
      Uri.parse("$baseUrl/assurances"),
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Assurance.fromJson(e)).toList();
    } else {
      throw Exception("Erreur assurances");
    }
  }
}
