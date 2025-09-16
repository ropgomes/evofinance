class CreditCard {
  final int? id;
  final int bankId;
  final String name;
  final String lastFourDigits;
  final double creditLimit;
  final int closingDay;
  final int dueDay;
  final String brand; // Visa, Mastercard, etc.
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  CreditCard({
    this.id,
    required this.bankId,
    required this.name,
    required this.lastFourDigits,
    required this.creditLimit,
    required this.closingDay,
    required this.dueDay,
    required this.brand,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CreditCard.fromJson(Map<String, dynamic> json) {
    return CreditCard(
      id: json['id'] as int?,
      bankId: json['bank_id'] as int,
      name: json['name'] as String,
      lastFourDigits: json['last_four_digits'] as String,
      creditLimit: (json['credit_limit'] as num).toDouble(),
      closingDay: json['closing_day'] as int,
      dueDay: json['due_day'] as int,
      brand: json['brand'] as String,
      isActive: json['is_active'] == 1,
      createdAt: DateTime.parse(json['created_at'].toString()),
      updatedAt: DateTime.parse(json['updated_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bank_id': bankId,
      'name': name,
      'last_four_digits': lastFourDigits,
      'credit_limit': creditLimit,
      'closing_day': closingDay,
      'due_day': dueDay,
      'brand': brand,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
