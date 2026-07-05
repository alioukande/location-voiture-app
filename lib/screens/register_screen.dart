import 'package:flutter/material.dart';
import 'package:location_voiture/screens/login_screen.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  AuthService auth = AuthService();

  bool loading = false;
  String error = "";
  bool hidePassword = true;

  void registerUser() async {
    if (name.text.isEmpty || email.text.isEmpty || password.text.isEmpty) {
      setState(() {
        error = "Tous les champs sont obligatoires";
      });
      return;
    }

    setState(() {
      loading = true;
      error = "";
    });

    try {
      bool success = await auth.register(name.text, email.text, password.text);

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
        );
      } else {
        setState(() {
          error = "Erreur lors de l'inscription";
        });
      }
    } catch (e) {
      setState(() {
        error = "Erreur serveur";
      });
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Créer un compte")),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // NAME
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: "Nom"),
            ),

            // EMAIL
            TextField(
              controller: email,
              decoration: InputDecoration(labelText: "Email"),
            ),

            // PASSWORD (AVEC ETOILES)
            TextField(
              controller: password,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: "Password",
                suffixIcon: IconButton(
                  icon: Icon(
                    hidePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
              ),
            ),

            SizedBox(height: 20),

            // ERROR
            if (error.isNotEmpty)
              Text(error, style: TextStyle(color: Colors.red)),

            SizedBox(height: 10),

            // BUTTON
            loading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: registerUser,
                    child: Text("Créer compte"),
                  ),
          ],
        ),
      ),
    );
  }
}
