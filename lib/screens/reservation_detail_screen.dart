import 'package:flutter/material.dart';
import 'package:location_voiture/services/avis_service.dart';

class ReservationDetailScreen extends StatefulWidget {
  final Map reservation;

  const ReservationDetailScreen({super.key, required this.reservation});

  @override
  State<ReservationDetailScreen> createState() =>
      _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  List avis = [];

  @override
  void initState() {
    super.initState();
    chargerAvis();
  }

  Future<void> chargerAvis() async {
    avis = await AvisService().getAvis(widget.reservation['voiture']['id']);

    setState(() {});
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
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Détail réservation")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                "http://127.0.0.1:8000/storage/${widget.reservation['voiture']['image']}",
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 15),

            Center(
              child: Text(
                "${widget.reservation['voiture']['marque']} ${widget.reservation['voiture']['model']}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text("Date début : ${widget.reservation['start_time']}"),

            const SizedBox(height: 10),

            Text("Date fin : ${widget.reservation['end_time']}"),

            const SizedBox(height: 10),

            Text("Prix total : ${widget.reservation['total_price']} DH"),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: getColor(widget.reservation['statut'] ?? 'en attente'),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.reservation['statut'] ?? 'en attente',
                style: const TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Assurance : ${widget.reservation['assurance']?['type'] ?? 'Aucune'}",
            ),

            const SizedBox(height: 30),

            const Divider(),

            const Text(
              "Avis des clients",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            if (avis.isEmpty)
              const Center(child: Text("Aucun avis pour cette voiture")),

            ...avis.map((a) {
              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a['user']['name'],
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: List.generate(
                          5,
                          (index) => Icon(
                            index < a['note'] ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        a['commentaire'] ?? "",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
