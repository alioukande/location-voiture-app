import 'package:flutter/material.dart';
import 'package:location_voiture/models/voiture.dart';
import 'package:location_voiture/screens/reservation_screen.dart';
import 'package:location_voiture/services/voiture_service.dart';

class RechercheScreen extends StatefulWidget {
  const RechercheScreen({super.key});

  @override
  State<RechercheScreen> createState() => _RechercheScreenState();
}

class _RechercheScreenState extends State<RechercheScreen> {
  final TextEditingController searchController = TextEditingController();

  List<Voiture> voitures = [];
  List<Voiture> resultats = [];

  @override
  void initState() {
    super.initState();
    loadVoitures();
  }

  void loadVoitures() async {
    final data = await VoitureService().getVoitures();

    setState(() {
      voitures = data;
      resultats = data;
    });
  }

  void rechercher(String valeur) {
    setState(() {
      resultats = voitures.where((v) {
        return v.marque.toLowerCase().contains(valeur.toLowerCase()) ||
            v.model.toLowerCase().contains(valeur.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recherche")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: rechercher,
              decoration: const InputDecoration(
                hintText: "Rechercher une voiture...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.95,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: resultats.length,
              itemBuilder: (context, index) {
                final v = resultats[index];

                return Card(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 300,
                        child: Image.network(
                          "http://127.0.0.1:8000/storage/${v.image}",
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text(
                              v.marque,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(v.model),

                            Text("${v.prix_par_jour} DH"),
                            SizedBox(height: 10),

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
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ReservationScreen(voiture: v),
                                  ),
                                );
                              },
                              child: const Text("Réserver"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
