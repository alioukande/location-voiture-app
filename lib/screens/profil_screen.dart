import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:typed_data';

import 'package:location_voiture/services/auth_service.dart';
import 'package:location_voiture/screens/login_screen.dart';
import 'package:location_voiture/screens/edit_profile_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final AuthService auth = AuthService();

  Map<String, dynamic>? user;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final result = await auth.getUser();

    if (result["status"] == true) {
      setState(() {
        user = result["user"];
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      Uint8List bytes = await picked.readAsBytes();

      bool success = await auth.uploadPhotoWeb(bytes, picked.name);

      print("UPLOAD => $success");

      if (success) {
        loadUser();
      }
    }
  }

  Future<void> logout() async {
    await auth.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Mon Profil")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 📸 PHOTO
            CircleAvatar(
              radius: 50,
              backgroundImage:
                  user?["photo"] != null && user!["photo"].toString().isNotEmpty
                  ? NetworkImage(
                      "http://127.0.0.1:8000/storage/${user!['photo']}",
                    )
                  : null,
              child:
                  (user?["photo"] == null || user!["photo"].toString().isEmpty)
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),

            const SizedBox(height: 10),

            // 📸 bouton changer photo
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Changer photo"),
            ),

            const SizedBox(height: 20),

            Text(
              user?["name"] ?? "Nom inconnu",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              user?["email"] ?? "Email inconnu",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 15),

            ListTile(
              leading: const Icon(Icons.phone),
              title: Text(user?["telephone"] ?? "Non renseigné"),
            ),

            ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(user?["adresse"] ?? "Non renseignée"),
            ),

            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(user: user!),
                  ),
                );

                if (result == true) {
                  loadUser();
                }
              },
              icon: const Icon(Icons.edit),
              label: const Text("Modifier le profil"),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text("Déconnexion"),
            ),
          ],
        ),
      ),
    );
  }
}
