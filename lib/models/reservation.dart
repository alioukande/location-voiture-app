class Reservation {
  final int id;
  final int voitureId;
  final int userId;
  final int assuranceId;

  final String startTime;
  final String endTime;

  final double totalPrice;
  final String statut;

  Reservation({
    required this.id,
    required this.voitureId,
    required this.userId,
    required this.assuranceId,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.statut,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] ?? 0,
      voitureId: json['voiture_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      assuranceId: json['assurance_id'] ?? 0,

      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',

      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
      statut: json['statut'] ?? '',
    );
  }
}
