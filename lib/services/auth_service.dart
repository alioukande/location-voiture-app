import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"name": name, "email": email, "password": password}),
      );

      final data = jsonDecode(response.body);

      print("REGISTER => ${response.statusCode}");
      print(data);

      if (response.statusCode == 201 && data["status"] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data["token"]);
        return true;
      }

      print(data["message"] ?? data["errors"]);
      return false;
    } catch (e) {
      print("Erreur register: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> login(email, password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"email": email, "password": password}),
      );

      final data = jsonDecode(response.body);

      print("LOGIN => ${response.statusCode}");
      print(data);

      if (response.statusCode == 200 && data["status"] == true) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString("token", data["token"]);
        await prefs.setInt("user_id", data["user"]["id"]); // 🔥 IMPORTANT

        return {"user": data["user"], "token": data["token"]};
      }

      print(data["message"]);
      return null;
    } catch (e) {
      print("Erreur login: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString("token");

      if (token == null) {
        return {"status": false, "error": "No token"};
      }

      final response = await http.get(
        Uri.parse("$baseUrl/user"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      print("TOKEN => $token");

      final data = jsonDecode(response.body);

      print("USER => ${response.statusCode}");
      print(data);

      if (response.statusCode == 200) {
        return {"status": true, "user": data["user"] ?? data};
      }

      return {"status": false, "error": "Unauthorized"};
    } catch (e) {
      print("Erreur getUser: $e");
      return {"status": false, "error": "Server error"};
    }
  }

  Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString("token");

      if (token != null) {
        await http.post(
          Uri.parse("$baseUrl/logout"),
          headers: {
            "Accept": "application/json",
            "Authorization": "Bearer $token",
          },
        );
      }

      await prefs.remove("token");

      return true;
    } catch (e) {
      print("Erreur logout: $e");
      return false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String telephone,
    required String adresse,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString("token");

      final response = await http.put(
        Uri.parse("$baseUrl/profile"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "name": name,
          "telephone": telephone,
          "adresse": adresse,
        }),
      );

      final data = jsonDecode(response.body);

      print(data);

      // print(response.body);

      return response.statusCode == 200 && data["status"] == true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> uploadPhotoWeb(Uint8List bytes, String filename) async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/profile/photo"),
    );

    request.headers["Authorization"] = "Bearer $token";
    request.headers["Accept"] = "application/json";

    request.files.add(
      http.MultipartFile.fromBytes("photo", bytes, filename: filename),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    print("PHOTO STATUS => ${response.statusCode}");
    print("PHOTO RESPONSE => $body");

    return response.statusCode == 200;
  }
}
