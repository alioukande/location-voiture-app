import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService auth = AuthService();

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.user['name']);

    phoneController = TextEditingController(
      text: widget.user['telephone'] ?? '',
    );

    addressController = TextEditingController(
      text: widget.user['adresse'] ?? '',
    );
  }

  Future<void> saveProfile() async {
    setState(() {
      loading = true;
    });

    bool success = await auth.updateProfile(
      name: nameController.text,
      telephone: phoneController.text,
      adresse: addressController.text,
    );

    setState(() {
      loading = false;
    });

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la mise à jour")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier le profil")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Nom",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: "Téléphone",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Adresse",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            loading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      child: const Text("Enregistrer"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
