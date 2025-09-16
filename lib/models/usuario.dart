class Usuario {
  final int? id;
  final int clienteId;
  final String email;
  final String nome;
  final int nivel; // 0=super admin, 1=admin, 2=usuário
  final bool isActive;
  final String? pinAtual;
  final DateTime? pinExpiresAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Usuario({
    this.id,
    required this.clienteId,
    required this.email,
    required this.nome,
    this.nivel = 1,
    this.isActive = true,
    this.pinAtual,
    this.pinExpiresAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as int?,
      clienteId: json['cliente_id'] as int,
      email: json['email'] as String,
      nome: json['nome'] as String,
      nivel: json['nivel'] as int? ?? 1,
      isActive: json['is_active'] == 1,
      pinAtual: json['pin_atual'] as String?,
      pinExpiresAt: json['pin_expires_at'] != null ? DateTime.parse(json['pin_expires_at'].toString()) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'email': email,
      'nome': nome,
      'nivel': nivel,
      'is_active': isActive ? 1 : 0,
      'pin_atual': pinAtual,
      'pin_expires_at': pinExpiresAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get isSuperAdmin => nivel == 0;
  bool get isAdmin => nivel <= 1;
  bool get isPinValid => pinExpiresAt != null && DateTime.now().isBefore(pinExpiresAt!);
}