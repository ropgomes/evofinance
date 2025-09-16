class Transaction {
  final int? id;
  final String
  type; // Movement type key (1=Investimentos, 4=Receitas, 5=Despesas)
  final String description;
  final double amount;
  final DateTime date;
  final int? categoryId; // expense_type_id or revenue_type_id
  final int? bankId;
  final int? creditCardId;
  final bool isPaid;
  final bool isCredit; // true = crédito (entrada), false = débito (saída)
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    this.id,
    required this.type,
    required this.description,
    required this.amount,
    required this.date,
    this.categoryId,
    this.bankId,
    this.creditCardId,
    this.isPaid = false,
    this.isCredit = true, // Default: crédito (entrada)
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int?,
      type: json['type'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'].toString()),
      categoryId: json['category_id'] as int?,
      bankId: json['bank_id'] as int?,
      creditCardId: json['credit_card_id'] as int?,
      isPaid: json['is_paid'] == 1,
      isCredit: json['is_credit'] == 1,
      createdAt: DateTime.parse(json['created_at'].toString()),
      updatedAt: DateTime.parse(json['updated_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'category_id': categoryId,
      'bank_id': bankId,
      'credit_card_id': creditCardId,
      'is_paid': isPaid ? 1 : 0,
      'is_credit': isCredit ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
