class PriceSetting {
  final String id;
  final String userType;
  final String riceType;
  final double? pastPrice;
  final double updatedPrice;
  final double? pastProfitPercentage;
  final double? updatedProfitPercentage;
  final DateTime createdAt;

  PriceSetting({
    required this.id,
    required this.userType,
    required this.riceType,
    this.pastPrice,
    required this.updatedPrice,
    this.pastProfitPercentage,
    this.updatedProfitPercentage,
    required this.createdAt,
  });

  factory PriceSetting.fromMap(Map<String, dynamic> map) {
    return PriceSetting(
      id: map['id'] ?? '',
      userType: map['user_type'] ?? '',
      riceType: map['rice_type'] ?? '',
      pastPrice: map['past_price'] != null ? (map['past_price'] as num).toDouble() : null,
      updatedPrice: (map['updated_price'] as num).toDouble(),
      pastProfitPercentage: map['past_profit_percentage'] != null 
          ? (map['past_profit_percentage'] as num).toDouble() 
          : null,
      updatedProfitPercentage: map['updated_profit_percentage'] != null 
          ? (map['updated_profit_percentage'] as num).toDouble() 
          : null,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}