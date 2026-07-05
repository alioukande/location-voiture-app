import 'package:flutter/material.dart';
import 'package:location_voiture/models/voiture.dart';
import 'package:location_voiture/screens/avis_screen.dart';
import 'package:location_voiture/screens/reservation_detail_screen.dart';
import '../services/reservation_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReservationsScreen extends StatefulWidget {
  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  List reservations = [];
  bool loading = true;
  String filter = 'all';

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Color getColor(String status) {
    switch (status) {
      case "confirmee":
        return Colors.green;
      case "terminee":
        return Colors.blue;
      case "annulee":
        return Colors.red;
      default:
        return Colors.orange; // en_attente
    }
  }

  Future<void> refreshReservations() async {
    setState(() => loading = true);
    loadReservations();
  }

  void loadReservations() async {
    final prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('user_id') ?? 0;
    print("USER ID = $userId");
    try {
      final data = await ReservationService().getMesReservations(userId);
      print("DATA = $data");

      setState(() {
        reservations = data;
        loading = false;
      });
    } catch (e) {
      print("Erreur reservations: $e");
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Mes Réservations")),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : reservations.isEmpty
          ? Center(child: Text("Aucune réservation"))
          : ListView.builder(
              itemCount: reservations.length,
              itemBuilder: (context, index) {
                final r = reservations[index];

                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ReservationDetailScreen(reservation: r),
                        ),
                      );
                    },
                    // title: Text(r['Voiture']['marque']),
                    title: Text(r['voiture']?['marque'] ?? "Voiture supprimée"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Début: ${r['start_time']}"),
                        Text("Fin: ${r['end_time']}"),
                        Text("Total: ${r['total_price']} DH"),

                        const SizedBox(height: 8),

                        if (r['statut'] == 'en attente')
                          ElevatedButton(
                            onPressed: () async {
                              bool ok = await ReservationService()
                                  .annulerReservation(r['id']);

                              if (ok) {
                                loadReservations();
                              }
                            },
                            child: const Text("Annuler"),
                          ),
                        SizedBox(height: 8),
                        if (r['statut'] == 'terminee' &&
                            !(r['has_avis'] ?? false))
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AvisScreen(reservationId: r['id']),
                                ),
                              ).then((_) {
                                loadReservations();
                              });
                            },
                            icon: const Icon(Icons.star),
                            label: const Text("Donner un avis"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.black,
                            ),
                          ),

                        if (r['has_avis'] == true)
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text(
                                "Avis envoyé",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),

                    trailing: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: getColor(
                          r['statut'] ?? "en attente",
                        ), // ou 'statut' selon ton API
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        r['statut'] ?? "en attente",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
