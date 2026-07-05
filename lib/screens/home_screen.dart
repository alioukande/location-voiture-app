import 'package:flutter/material.dart';
import 'package:location_voiture/models/voiture.dart';
import 'package:location_voiture/screens/login_screen.dart';
import 'package:location_voiture/screens/reservation_screen.dart';
import 'package:location_voiture/services/voiture_service.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AuthService auth = AuthService();
  // Map<String, dynamic>? user;
  bool loading = true;
  bool isLoggingOut = false;
  List<Voiture> voitures = [];
  bool loadingVoiture = true;

  @override
  void initState() {
    super.initState();
    // loadUser();
    loadVoitures();
  }

  // void loadUser() async {
  //   var res = await auth.getUser();

  //   setState(() {
  //     user = res['user'];
  //     loading = false;
  //   });
  // }

  void logoutUser() async {
    setState(() {
      isLoggingOut = true;
    });
    //
    bool res = await auth.logout();

    setState(() {
      isLoggingOut = false;
    });

    if (!mounted) return;

    if (res) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
        (route) => false,
      );
    }
  }

  void loadVoitures() async {
    try {
      var data = await VoitureService().getVoitures();
      setState(() {
        voitures = data;
        loadingVoiture = false;
      });
    } catch (e) {
      print("erreur voitures : $e");
      setState(() {
        loadingVoiture = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Accueil"),
        actions: [
          isLoggingOut
              ? Padding(
                  padding: EdgeInsets.all(10),
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : IconButton(icon: Icon(Icons.logout), onPressed: logoutUser),
        ],
      ),
      body: loadingVoiture
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: voitures.length,
              itemBuilder: (context, index) {
                var v = voitures[index];
                // print("Image path : ${v.image}");
                // print("Full URL: http://127.0.0.1:8000/storage/${v.image}");
                // String imageUrl =
                //     "http:// 192.168.11.113:8000/storage/${v.image}";

                // print("URL image = $imageUrl");
                // $imageUrl = "http://127.0.0.1:8000/storage/${v.image}";

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 4,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(15),
                        ),

                        child: Container(
                          width: 150,
                          height: 150,
                          child: Image.network(
                            // imageUrl,
                            "http://127.0.0.1:8000/storage/${v.image}",
                            // webHtmlElementStrategy: WebHtmlElementStrategy.always,
                            fit: BoxFit.cover,
                            width: 150,
                            height: 150,

                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;

                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              print("Erreur image: $error");

                              return Container(
                                color: Colors.grey,
                                child: const Icon(Icons.broken_image, size: 40),
                              );
                            },
                          ),
                        ),
                      ),

                      // 📄 INFOS
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${v.marque} ${v.model}",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 4),

                              Text(
                                "Année: ${v.annee}",
                                style: TextStyle(color: Colors.grey[700]),
                              ),

                              SizedBox(height: 6),

                              Text(
                                "${v.prix_par_jour.toStringAsFixed(0)} DH / jour",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 6),

                              // 🚦 STATUT
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: v.statut == "disponible"
                                      ? Colors.green
                                      : Colors.red,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  v.statut,
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),

                              SizedBox(height: 12),

                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color.fromARGB(
                                    255,
                                    24,
                                    91,
                                    168,
                                  ),
                                  foregroundColor: Colors.white,
                                ),

                                onPressed: v.statut == "disponible"
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ReservationScreen(voiture: v),
                                          ),
                                        );
                                      }
                                    : null,

                                child: Text(
                                  v.statut == "disponible"
                                      ? "Réserver"
                                      : "Déjà réservée",
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
