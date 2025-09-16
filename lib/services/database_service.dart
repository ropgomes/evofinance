import 'package:mysql1/mysql1.dart';

class DatabaseService {
  static const String _host = 'mysql11-farm10.kinghost.net';
  static const String _user = 'evolusoftware';
  static const String _password = 'And250505';
  static const String _database = 'evolusoftware';
  static const int _port = 3306;

  MySqlConnection? _connection;

  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Future<MySqlConnection> getConnection() async {
    try {
      final settings = ConnectionSettings(
        host: _host,
        port: _port,
        user: _user,
        password: _password,
        db: _database,
      );

      _connection = await MySqlConnection.connect(settings);
      return _connection!;
    } catch (e) {
      throw Exception('Erro ao conectar com o banco de dados: $e');
    }
  }

  Future<void> closeConnection() async {
    if (_connection != null) {
      await _connection!.close();
      _connection = null;
    }
  }

  Future<void> createTables() async {
    final conn = await getConnection();

    // Tabela de bancos
    await conn.query('''
      CREATE TABLE IF NOT EXISTS banks (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        code VARCHAR(10) NOT NULL UNIQUE,
        logo_url VARCHAR(500),
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de tipos de movimentação
    await conn.query('''
      CREATE TABLE IF NOT EXISTS movement_types (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        `key` VARCHAR(10) NOT NULL UNIQUE,
        has_category TINYINT(1) DEFAULT 1,
        category_required TINYINT(1) DEFAULT 1,
        has_bank TINYINT(1) DEFAULT 1,
        bank_required TINYINT(1) DEFAULT 1,
        show_paid_card TINYINT(1) DEFAULT 0,
        show_pending_card TINYINT(1) DEFAULT 0,
        show_paid_pending_split TINYINT(1) DEFAULT 0,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de tipos de despesas
    await conn.query('''
      CREATE TABLE IF NOT EXISTS expense_types (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        description TEXT,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de tipos de receitas
    await conn.query('''
      CREATE TABLE IF NOT EXISTS revenue_types (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        description TEXT,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de cartões de crédito
    await conn.query('''
      CREATE TABLE IF NOT EXISTS credit_cards (
        id INT AUTO_INCREMENT PRIMARY KEY,
        bank_id INT NOT NULL,
        name VARCHAR(255) NOT NULL,
        last_four_digits VARCHAR(4) NOT NULL,
        credit_limit DECIMAL(10,2) NOT NULL,
        closing_day INT NOT NULL,
        due_day INT NOT NULL,
        brand VARCHAR(50) NOT NULL,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (bank_id) REFERENCES banks(id)
      )
    ''');

    // Tabela de tipos de investimentos
    await conn.query('''
      CREATE TABLE IF NOT EXISTS investment_types (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        description TEXT,
        category VARCHAR(100) NOT NULL,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de transações
    await conn.query('''
      CREATE TABLE IF NOT EXISTS transactions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        type ENUM('income', 'expense') NOT NULL,
        description VARCHAR(255) NOT NULL,
        amount DECIMAL(10,2) NOT NULL,
        date DATE NOT NULL,
        category_id INT,
        bank_id INT,
        credit_card_id INT,
        is_paid TINYINT(1) DEFAULT 0,
        is_credit TINYINT(1) DEFAULT 1 COMMENT 'true = crédito (entrada), false = débito (saída)',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (bank_id) REFERENCES banks(id),
        FOREIGN KEY (credit_card_id) REFERENCES credit_cards(id)
      )
    ''');

    // Tabela de clientes
    await conn.query('''
      CREATE TABLE IF NOT EXISTS clientes (
        id INT AUTO_INCREMENT PRIMARY KEY,
        nome VARCHAR(255) NOT NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        telefone VARCHAR(20),
        cpf VARCHAR(14),
        endereco TEXT,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de usuários administradores
    await conn.query('''
      CREATE TABLE IF NOT EXISTS usuarios (
        id INT AUTO_INCREMENT PRIMARY KEY,
        cliente_id INT NOT NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        nome VARCHAR(255) NOT NULL,
        nivel INT DEFAULT 1 COMMENT '0=super admin, 1=admin, 2=usuário',
        is_active TINYINT(1) DEFAULT 1,
        pin_atual VARCHAR(8),
        pin_expires_at TIMESTAMP NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (cliente_id) REFERENCES clientes(id) ON DELETE CASCADE
      )
    ''');

    // Inserir alguns dados iniciais
    await _insertInitialData(conn);

    // Executar migrações
    await _runMigrations(conn);
  }

  Future<void> _runMigrations(MySqlConnection conn) async {
    try {
      // Verificar se a coluna is_credit existe na tabela transactions
      final result = await conn.query(
        '''
        SELECT COLUMN_NAME 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'transactions' AND COLUMN_NAME = 'is_credit'
      ''',
        [_database],
      );

      if (result.isEmpty) {
        // Adicionar coluna is_credit se não existir
        await conn.query('''
          ALTER TABLE transactions 
          ADD COLUMN is_credit TINYINT(1) DEFAULT 1 COMMENT 'true = crédito (entrada), false = débito (saída)'
        ''');
        print('✅ Coluna is_credit adicionada à tabela transactions');
      }
    } catch (e) {
      print('❌ Erro durante migração: $e');
    }
  }

  Future<void> _insertInitialData(MySqlConnection conn) async {
    // Inserir bancos iniciais
    await conn.query('''
      INSERT IGNORE INTO banks (name, code) VALUES 
      ('Banco do Brasil', '001'),
      ('Bradesco', '237'),
      ('Itaú', '341'),
      ('Santander', '033'),
      ('Caixa Econômica Federal', '104'),
      ('Nubank', '260'),
      ('Inter', '077'),
      ('Banco Original', '212')
    ''');

    // Inserir tipos de movimentação iniciais
    await conn.query('''
      INSERT IGNORE INTO movement_types (name, `key`, has_category, category_required, has_bank, bank_required, show_paid_card, show_pending_card, show_paid_pending_split) VALUES 
      ('Investimentos', '1', 1, 1, 1, 1, 0, 0, 0),
      ('Receitas', '4', 1, 1, 1, 1, 1, 1, 0),
      ('Despesas', '5', 1, 1, 1, 0, 1, 1, 1)
    ''');

    // Inserir tipos de despesas iniciais
    await conn.query('''
      INSERT IGNORE INTO expense_types (name, description) VALUES 
      ('Alimentação', 'Gastos com comida e bebida'),
      ('Transporte', 'Gastos com transporte público, combustível, etc.'),
      ('Moradia', 'Aluguel, financiamento, condomínio'),
      ('Saúde', 'Plano de saúde, medicamentos, consultas'),
      ('Educação', 'Cursos, livros, material escolar'),
      ('Lazer', 'Cinema, shows, viagens'),
      ('Vestuário', 'Roupas, calçados, acessórios'),
      ('Telefone/Internet', 'Contas de telefone e internet'),
      ('Outros', 'Outras despesas diversas')
    ''');

    // Inserir tipos de receitas iniciais
    await conn.query('''
      INSERT IGNORE INTO revenue_types (name, description) VALUES 
      ('Salário', 'Salário mensal'),
      ('Freelance', 'Trabalhos extras'),
      ('Investimentos', 'Rendimentos de investimentos'),
      ('Vendas', 'Vendas de produtos ou serviços'),
      ('Outros', 'Outras receitas diversas')
    ''');

    // Inserir tipos de investimentos iniciais
    await conn.query('''
      INSERT IGNORE INTO investment_types (name, description, category) VALUES 
      ('Poupança', 'Caderneta de poupança', 'Poupança'),
      ('CDB', 'Certificado de Depósito Bancário', 'Renda Fixa'),
      ('LCI', 'Letra de Crédito Imobiliário', 'Renda Fixa'),
      ('LCA', 'Letra de Crédito do Agronegócio', 'Renda Fixa'),
      ('Tesouro Selic', 'Tesouro Direto Selic', 'Tesouro Direto'),
      ('Tesouro Prefixado', 'Tesouro Direto Prefixado', 'Tesouro Direto'),
      ('Tesouro IPCA+', 'Tesouro Direto IPCA+', 'Tesouro Direto'),
      ('Ações', 'Ações na bolsa de valores', 'Renda Variável'),
      ('Fundos Imobiliários', 'Fundos de Investimento Imobiliário', 'Renda Variável')
    ''');
  }

  // CRUD operations for Movement Types
  Future<List<Map<String, dynamic>>> getAllMovementTypes() async {
    final conn = await getConnection();
    final results = await conn.query('''
      SELECT * FROM movement_types 
      WHERE is_active = 1 
      ORDER BY name
    ''');
    return results.map((row) => Map<String, dynamic>.from(row.fields)).toList();
  }

  Future<Map<String, dynamic>?> getMovementTypeByKey(String key) async {
    final conn = await getConnection();
    final results = await conn.query(
      '''
      SELECT * FROM movement_types 
      WHERE `key` = ? AND is_active = 1
    ''',
      [key],
    );

    if (results.isNotEmpty) {
      return Map<String, dynamic>.from(results.first.fields);
    }
    return null;
  }

  Future<int> createMovementType({
    required String name,
    required String key,
    bool hasCategory = true,
    bool categoryRequired = true,
    bool hasBank = true,
    bool bankRequired = true,
    bool showPaidCard = false,
    bool showPendingCard = false,
    bool showPaidPendingSplit = false,
  }) async {
    final conn = await getConnection();
    final result = await conn.query(
      '''
      INSERT INTO movement_types (
        name, `key`, has_category, category_required, 
        has_bank, bank_required, show_paid_card, 
        show_pending_card, show_paid_pending_split
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        name,
        key,
        hasCategory ? 1 : 0,
        categoryRequired ? 1 : 0,
        hasBank ? 1 : 0,
        bankRequired ? 1 : 0,
        showPaidCard ? 1 : 0,
        showPendingCard ? 1 : 0,
        showPaidPendingSplit ? 1 : 0,
      ],
    );
    return result.insertId!;
  }

  Future<void> updateMovementType({
    required int id,
    required String name,
    required String key,
    bool hasCategory = true,
    bool categoryRequired = true,
    bool hasBank = true,
    bool bankRequired = true,
    bool showPaidCard = false,
    bool showPendingCard = false,
    bool showPaidPendingSplit = false,
  }) async {
    final conn = await getConnection();
    await conn.query(
      '''
      UPDATE movement_types SET 
        name = ?, `key` = ?, has_category = ?, category_required = ?,
        has_bank = ?, bank_required = ?, show_paid_card = ?,
        show_pending_card = ?, show_paid_pending_split = ?,
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
    ''',
      [
        name,
        key,
        hasCategory ? 1 : 0,
        categoryRequired ? 1 : 0,
        hasBank ? 1 : 0,
        bankRequired ? 1 : 0,
        showPaidCard ? 1 : 0,
        showPendingCard ? 1 : 0,
        showPaidPendingSplit ? 1 : 0,
        id,
      ],
    );
  }

  Future<void> deleteMovementType(int id) async {
    final conn = await getConnection();
    await conn.query(
      '''
      UPDATE movement_types SET 
        is_active = 0,
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
    ''',
      [id],
    );
  }
}
