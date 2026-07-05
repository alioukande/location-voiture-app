class Voiture {
  final int id;
  final String marque;
  final String model;
  final int annee;
  final double prix_par_jour;
  final String image;
  final String statut;
  final bool disponible;

  Voiture({
    required this.id,
    required this.marque,
    required this.model,
    required this.annee,
    required this.prix_par_jour,
    required this.image,
    required this.statut,
    required this.disponible,
  });

  factory Voiture.fromJson(Map<String, dynamic> json) {
    return Voiture(
      id: json['id'] ?? 0,
      marque: json['marque'] ?? '',
      model: json['model'] ?? '',
      annee: json['annee'] ?? 0,

      prix_par_jour: json['prix_par_jour'] != null
          ? double.tryParse(json['prix_par_jour'].toString()) ?? 0.0
          : 0.0,

      image: json['image'] ?? '',
      statut: json['statut'] ?? 'indisponible',

      disponible: json['disponible'] == 1,
    );
  }
}
