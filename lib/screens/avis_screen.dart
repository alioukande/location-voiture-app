import 'package:flutter/material.dart';
import 'package:location_voiture/services/avis_service.dart';

class AvisScreen extends StatefulWidget {
  final int reservationId;

  const AvisScreen({super.key, required this.reservationId});

  @override
  State<AvisScreen> createState() => _AvisScreenState();
}

class _AvisScreenState extends State<AvisScreen> {
  int note = 5;

  final commentaireController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Donner un avis")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "Votre note",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    setState(() {
                      note = index + 1;
                    });
                  },

                  icon: Icon(
                    index < note ? Icons.star : Icons.star_border,

                    color: Colors.amber,
                    size: 40,
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),

            Text("Note : $note / 5", style: const TextStyle(fontSize: 18)),

            const SizedBox(height: 30),

            TextField(
              controller: commentaireController,

              maxLines: 5,

              decoration: const InputDecoration(
                labelText: "Commentaire",
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () async {
                  bool success = await AvisService().envoyerAvis(
                    reservationId: widget.reservationId,
                    note: note,
                    commentaire: commentaireController.text,
                  );

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Merci pour votre avis ⭐")),
                    );

                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          " Vous avez déjà donné un avis pour cette réservation.",
                        ),
                      ),
                    );
                  }
                },

                child: const Text("Envoyer mon avis"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
