class Assurance {
  final int id;
  final String type;
  final double prix_base;

  Assurance({required this.id, required this.type, required this.prix_base});

  factory Assurance.fromJson(Map<String, dynamic> json) {
    return Assurance(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      prix_base: double.tryParse(json['prix_base'].toString()) ?? 0.0,
    );
  }
}
