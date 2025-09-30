class RiceLot {
  final String id;
  final String uniqueCode;
  final String farmerId;
  final String type;
  final double quantityKg;
  final DateTime createdAt;

  RiceLot({
    required this.id,
    required this.uniqueCode,
    required this.farmerId,
    required this.type,
    required this.quantityKg,
    required this.createdAt,
  });

  factory RiceLot.fromMap(Map<String, dynamic> map) {
    return RiceLot(
      id: map['id'] ?? '',
      uniqueCode: map['unique_code'] ?? '',
      farmerId: map['farmer_id'] ?? '',
      type: map['type'] ?? '',
      quantityKg: (map['quantity_kg'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}