class InvestmentType {
  final int? id;
  final String name;
  final String description;
  final String category; // CDB, LCI, LCA, Tesouro, Ações, etc.
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  InvestmentType({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InvestmentType.fromJson(Map<String, dynamic> json) {
    return InvestmentType(
      id: json['id'] as int?,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String,
      isActive: json['is_active'] == 1,
      createdAt: DateTime.parse(json['created_at'].toString()),
      updatedAt: DateTime.parse(json['updated_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  InvestmentType copyWith({
    int? id,
    String? name,
    String? description,
    String? category,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InvestmentType(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
