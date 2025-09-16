class MovementType {
  final int? id;
  final String name;
  final String key; // Chave única (agora usando números como strings)
  final bool hasCategory;
  final bool categoryRequired;
  final bool hasBank;
  final bool bankRequired;
  final bool showPaidCard; // Mostrar card de valores pagos
  final bool showPendingCard; // Mostrar card de valores pendentes
  final bool showPaidPendingSplit; // Novo campo para controlar se mostra quadros separados
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  MovementType({
    this.id,
    required this.name,
    required this.key,
    this.hasCategory = true,
    this.categoryRequired = true,
    this.hasBank = true,
    this.bankRequired = true,
    this.showPaidCard = false, // Padrão é false
    this.showPendingCard = false, // Padrão é false
    this.showPaidPendingSplit = false, // Padrão é false
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MovementType.fromJson(Map<String, dynamic> json) {
    return MovementType(
      id: json['id'] as int?,
      name: json['name'] as String,
      key: json['key'] as String,
      hasCategory: json['has_category'] == 1,
      categoryRequired: json['category_required'] == 1,
      hasBank: json['has_bank'] == 1,
      bankRequired: json['bank_required'] == 1,
      showPaidCard: json['show_paid_card'] == 1,
      showPendingCard: json['show_pending_card'] == 1,
      showPaidPendingSplit: json['show_paid_pending_split'] == 1,
      isActive: json['is_active'] == 1,
      createdAt: DateTime.parse(json['created_at'].toString()),
      updatedAt: DateTime.parse(json['updated_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'key': key,
      'has_category': hasCategory ? 1 : 0,
      'category_required': categoryRequired ? 1 : 0,
      'has_bank': hasBank ? 1 : 0,
      'bank_required': bankRequired ? 1 : 0,
      'show_paid_card': showPaidCard ? 1 : 0,
      'show_pending_card': showPendingCard ? 1 : 0,
      'show_paid_pending_split': showPaidPendingSplit ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'MovementType{id: $id, name: $name, key: $key, hasCategory: $hasCategory, categoryRequired: $categoryRequired, hasBank: $hasBank, bankRequired: $bankRequired}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementType &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          key == other.key;

  @override
  int get hashCode => id.hashCode ^ key.hashCode;

  MovementType copyWith({
    int? id,
    String? name,
    String? key,
    bool? hasCategory,
    bool? categoryRequired,
    bool? hasBank,
    bool? bankRequired,
    bool? showPaidCard,
    bool? showPendingCard,
    bool? showPaidPendingSplit,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MovementType(
      id: id ?? this.id,
      name: name ?? this.name,
      key: key ?? this.key,
      hasCategory: hasCategory ?? this.hasCategory,
      categoryRequired: categoryRequired ?? this.categoryRequired,
      hasBank: hasBank ?? this.hasBank,
      bankRequired: bankRequired ?? this.bankRequired,
      showPaidCard: showPaidCard ?? this.showPaidCard,
      showPendingCard: showPendingCard ?? this.showPendingCard,
      showPaidPendingSplit: showPaidPendingSplit ?? this.showPaidPendingSplit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Valores padrão para os tipos de movimento
  static MovementType get defaultInvestment => MovementType(
    id: 1,
    name: 'Investimentos',
    key: '1',
    hasCategory: true,
    categoryRequired: true,
    hasBank: true,
    bankRequired: true,
    showPaidCard: false,
    showPendingCard: false,
    showPaidPendingSplit: false, // Investimentos não precisam de split pago/pendente
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  static MovementType get defaultIncome => MovementType(
    id: 4,
    name: 'Receitas',
    key: '4',
    hasCategory: true,
    categoryRequired: true,
    hasBank: true,
    bankRequired: true,
    showPaidCard: true, // Receitas mostram card de pagos
    showPendingCard: true, // Receitas mostram card de pendentes
    showPaidPendingSplit: false, // Por padrão receitas não têm split
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  static MovementType get defaultExpense => MovementType(
    id: 5,
    name: 'Despesas',
    key: '5',
    hasCategory: true,
    categoryRequired: true,
    hasBank: true,
    bankRequired: false, // Banco opcional para despesas
    showPaidCard: true, // Despesas mostram card de pagos
    showPendingCard: true, // Despesas mostram card de pendentes
    showPaidPendingSplit: true, // Despesas têm split de pago/pendente
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  static List<MovementType> get defaultTypes => [
    defaultInvestment,
    defaultIncome,
    defaultExpense,
  ];
}