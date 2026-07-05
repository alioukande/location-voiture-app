import 'package:flutter/material.dart';
import 'package:location_voiture/models/voiture.dart';
import 'package:location_voiture/models/assurance.dart';
import 'package:location_voiture/services/assurance_service.dart';
import 'package:location_voiture/services/reservation_service.dart';

class ReservationScreen extends StatefulWidget {
  final Voiture voiture;

  const ReservationScreen({super.key, required this.voiture});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  TextEditingController start_time = TextEditingController();
  TextEditingController end_time = TextEditingController();

  List<Assurance> assurances = [];
  Assurance? selectedAssurance;

  bool loadingAssurance = true;
  bool loading = false;
  double totalPrice = 0.0;

  @override
  void initState() {
    super.initState();
    loadAssurances();
  }

  void loadAssurances() async {
    try {
      var data = await AssuranceService().getAssurances();

      setState(() {
        assurances = data;
        loadingAssurance = false;
      });
    } catch (e) {
      setState(() {
        loadingAssurance = false;
      });
    }
  }

  // 📅 DATE PICKER (affichage dd/MM/yyyy)
  Future<void> selectDate(TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        controller.text =
            "${picked.day.toString().padLeft(2, '0')}/"
            "${picked.month.toString().padLeft(2, '0')}/"
            "${picked.year}";
      });
    }
  }

  // 🔥 CONVERSION POUR LARAVEL
  String toApiDate(String date) {
    final parts = date.split('/');
    return "${parts[2]}-${parts[1]}-${parts[0]}";
  }

  void confirmerReservation() async {
    if (start_time.text.isEmpty ||
        end_time.text.isEmpty ||
        selectedAssurance == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Remplis tous les champs")));
      return;
    }

    setState(() => loading = true);

    bool res = await ReservationService().createReservation(
      voitureId: widget.voiture.id,
      assuranceId: selectedAssurance!.id,

      // 🔥 FIX ICI (IMPORTANT)
      start_time: toApiDate(start_time.text),
      end_time: toApiDate(end_time.text),
    );

    setState(() => loading = false);

    if (res) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Réservation réussie")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur réservation")));
    }
  }

  void calculatePrice() {
    if (start_time.text.isEmpty ||
        end_time.text.isEmpty ||
        selectedAssurance == null) {
      return;
    }

    final startParts = start_time.text.split('/');
    final endParts = end_time.text.split('/');

    DateTime start = DateTime(
      int.parse(startParts[2]),
      int.parse(startParts[1]),
      int.parse(startParts[0]),
    );

    DateTime end = DateTime(
      int.parse(endParts[2]),
      int.parse(endParts[1]),
      int.parse(endParts[0]),
    );

    int jours = end.difference(start).inDays;

    if (jours == 0) jours = 1;

    double voiturePrice = double.parse(widget.voiture.prix_par_jour.toString());

    double assurancePrice = selectedAssurance!.prix_base;

    setState(() {
      totalPrice = (jours * voiturePrice) + assurancePrice;
    });
  }

  @override
  Widget build(BuildContext context) {
    var v = widget.voiture;

    return Scaffold(
      appBar: AppBar(title: Text("Réservation")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${v.marque} ${v.model}",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 5),

            Text("${v.prix_par_jour} DH / jour"),

            SizedBox(height: 20),

            TextField(
              controller: start_time,
              readOnly: true,
              onTap: () => selectDate(start_time),
              decoration: InputDecoration(
                labelText: "Date début",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: end_time,
              readOnly: true,
              onTap: () => selectDate(end_time),
              decoration: InputDecoration(
                labelText: "Date fin",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            loadingAssurance
                ? Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<Assurance>(
                    value: selectedAssurance,
                    decoration: InputDecoration(
                      labelText: "Assurance",
                      border: OutlineInputBorder(),
                    ),
                    items: assurances.map((a) {
                      return DropdownMenuItem(
                        value: a,
                        child: Text("${a.type} - ${a.prix_base} DH"),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedAssurance = value;
                      });
                      calculatePrice();
                    },
                  ),

            SizedBox(height: 30),

            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "Total estimé: ${totalPrice.toStringAsFixed(2)} DH",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),

            SizedBox(height: 10),

            loading
                ? Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: confirmerReservation,
                      child: Text("Confirmer réservation"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
