import 'package:flutter/material.dart';
import 'package:location_voiture/screens/main_screen.dart';
import 'package:location_voiture/screens/register_screen.dart';
import 'package:location_voiture/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  AuthService auth = AuthService();
  bool isloading = false;
  String errorMessage = "";
  void LoginUser() async {
    setState(() {
      isloading = true;
      errorMessage = "";
    });

    try {
      final result = await auth.login(email.text, password.text);

      if (result != null) {
        final prefs = await SharedPreferences.getInstance();

        prefs.setInt('user_id', result['user']['id']);
        prefs.setString('token', result['token']);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainScreen()),
        );
      } else {
        setState(() {
          errorMessage = "Email ou mot de passe incorrect";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Erreur serveur";
      });
    }

    setState(() {
      isloading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.indigo],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Icon(Icons.directions_car, size: 80, color: Colors.white),
                SizedBox(height: 20),

                Text(
                  "Bienvenue",
                  style: TextStyle(
                    fontSize: 26,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 30),

                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: email,
                        decoration: InputDecoration(labelText: "Email"),
                      ),
                      TextField(
                        controller: password,
                        obscureText: true,
                        decoration: InputDecoration(labelText: "Mot de passe"),
                      ),

                      SizedBox(height: 15),

                      // 🔐 message erreur
                      if (errorMessage.isNotEmpty)
                        Text(errorMessage, style: TextStyle(color: Colors.red)),

                      SizedBox(height: 15),

                      isloading
                          ? CircularProgressIndicator()
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: LoginUser,
                              child: Text("Se connecter"),
                            ),

                      SizedBox(height: 10),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => RegisterScreen()),
                          );
                        },
                        child: Text("Créer un compte"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
