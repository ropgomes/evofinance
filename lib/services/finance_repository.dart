import '../models/bank.dart';
import '../models/credit_card.dart';
import '../models/expense_type.dart';
import '../models/revenue_type.dart';
import '../models/investment_type.dart';
import '../models/transaction.dart';
import 'database_service.dart';

class FinanceRepository {
  final DatabaseService _dbService = DatabaseService();

  // CRUD para Bancos
  Future<List<Bank>> getAllBanks() async {
    final conn = await _dbService.getConnection();
    final results = await conn.query(
      'SELECT * FROM banks WHERE is_active = 1 ORDER BY name',
    );

    return results
        .map(
          (row) => Bank.fromJson({
            'id': row['id'],
            'name': row['name'],
            'code': row['code'],
            'logo_url': row['logo_url'],
            'is_active': row['is_active'],
            'created_at': row['created_at'].toString(),
            'updated_at': row['updated_at'].toString(),
          }),
        )
        .toList();
  }

  Future<Bank> createBank(Bank bank) async {
    final conn = await _dbService.getConnection();
    final result = await conn.query(
      'INSERT INTO banks (name, code, logo_url) VALUES (?, ?, ?)',
      [bank.name, bank.code, bank.logoUrl],
    );

    final newId = result.insertId;
    return bank.copyWith(id: newId);
  }

  // CRUD para Tipos de Despesas
  Future<List<ExpenseType>> getAllExpenseTypes() async {
    final conn = await _dbService.getConnection();
    final results = await conn.query(
      'SELECT * FROM expense_types WHERE is_active = 1 ORDER BY name',
    );

    return results
        .map(
          (row) => ExpenseType.fromJson({
            'id': row['id'],
            'name': row['name'],
            'description': row['description'],
            'is_active': row['is_active'],
            'created_at': row['created_at'].toString(),
            'updated_at': row['updated_at'].toString(),
          }),
        )
        .toList();
  }

  Future<ExpenseType> createExpenseType(ExpenseType expenseType) async {
    final conn = await _dbService.getConnection();
    final result = await conn.query(
      'INSERT INTO expense_types (name, description) VALUES (?, ?)',
      [expenseType.name, expenseType.description],
    );

    final newId = result.insertId;
    return expenseType.copyWith(id: newId);
  }

  // CRUD para Tipos de Receitas
  Future<List<RevenueType>> getAllRevenueTypes() async {
    final conn = await _dbService.getConnection();
    final results = await conn.query(
      'SELECT * FROM revenue_types WHERE is_active = 1 ORDER BY name',
    );

    return results
        .map(
          (row) => RevenueType.fromJson({
            'id': row['id'],
            'name': row['name'],
            'description': row['description'],
            'is_active': row['is_active'],
            'created_at': row['created_at'].toString(),
            'updated_at': row['updated_at'].toString(),
          }),
        )
        .toList();
  }

  Future<RevenueType> createRevenueType(RevenueType revenueType) async {
    final conn = await _dbService.getConnection();
    final result = await conn.query(
      'INSERT INTO revenue_types (name, description) VALUES (?, ?)',
      [revenueType.name, revenueType.description],
    );

    final newId = result.insertId;
    return revenueType.copyWith(id: newId);
  }

  // CRUD para Cartões de Crédito
  Future<List<CreditCard>> getAllCreditCards() async {
    final conn = await _dbService.getConnection();
    final results = await conn.query(
      'SELECT * FROM credit_cards WHERE is_active = 1 ORDER BY name',
    );

    return results
        .map(
          (row) => CreditCard.fromJson({
            'id': row['id'],
            'bank_id': row['bank_id'],
            'name': row['name'],
            'last_four_digits': row['last_four_digits'],
            'credit_limit': row['credit_limit'],
            'closing_day': row['closing_day'],
            'due_day': row['due_day'],
            'brand': row['brand'],
            'is_active': row['is_active'],
            'created_at': row['created_at'].toString(),
            'updated_at': row['updated_at'].toString(),
          }),
        )
        .toList();
  }

  Future<CreditCard> createCreditCard(CreditCard creditCard) async {
    final conn = await _dbService.getConnection();
    final result = await conn.query(
      'INSERT INTO credit_cards (bank_id, name, last_four_digits, credit_limit, closing_day, due_day, brand) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        creditCard.bankId,
        creditCard.name,
        creditCard.lastFourDigits,
        creditCard.creditLimit,
        creditCard.closingDay,
        creditCard.dueDay,
        creditCard.brand,
      ],
    );

    final newId = result.insertId;
    return creditCard.copyWith(id: newId);
  }

  // CRUD para Tipos de Investimentos
  Future<List<InvestmentType>> getAllInvestmentTypes() async {
    final conn = await _dbService.getConnection();
    final results = await conn.query(
      'SELECT * FROM investment_types WHERE is_active = 1 ORDER BY category, name',
    );

    return results
        .map(
          (row) => InvestmentType.fromJson({
            'id': row['id'],
            'name': row['name'],
            'description': row['description'],
            'category': row['category'],
            'is_active': row['is_active'],
            'created_at': row['created_at'].toString(),
            'updated_at': row['updated_at'].toString(),
          }),
        )
        .toList();
  }

  Future<InvestmentType> createInvestmentType(
    InvestmentType investmentType,
  ) async {
    final conn = await _dbService.getConnection();
    final result = await conn.query(
      'INSERT INTO investment_types (name, description, category) VALUES (?, ?, ?)',
      [
        investmentType.name,
        investmentType.description,
        investmentType.category,
      ],
    );

    final newId = result.insertId;
    return investmentType.copyWith(id: newId);
  }

  // CRUD para Transações
  Future<List<Transaction>> getTransactionsByPeriod(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final conn = await _dbService.getConnection();
    final results = await conn.query(
      'SELECT * FROM transactions WHERE date BETWEEN ? AND ? ORDER BY date DESC',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    return results
        .map(
          (row) => Transaction.fromJson({
            'id': row['id'],
            'type': row['type'],
            'description': row['description'],
            'amount': row['amount'],
            'date': row['date'].toString(),
            'category_id': row['category_id'],
            'bank_id': row['bank_id'],
            'credit_card_id': row['credit_card_id'],
            'is_paid': row['is_paid'],
            'is_credit': row['is_credit'],
            'created_at': row['created_at'].toString(),
            'updated_at': row['updated_at'].toString(),
          }),
        )
        .toList();
  }

  Future<Transaction> createTransaction(Transaction transaction) async {
    final conn = await _dbService.getConnection();
    final result = await conn.query(
      'INSERT INTO transactions (type, description, amount, date, category_id, bank_id, credit_card_id, is_paid, is_credit) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        transaction.type,
        transaction.description,
        transaction.amount,
        transaction.date.toIso8601String().split('T')[0],
        transaction.categoryId,
        transaction.bankId,
        transaction.creditCardId,
        transaction.isPaid ? 1 : 0,
        transaction.isCredit ? 1 : 0,
      ],
    );

    final newId = result.insertId;
    return transaction.copyWith(id: newId);
  }

  // Dashboard data
  Future<Map<String, double>> getDashboardData(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final conn = await _dbService.getConnection();

    // Total de créditos (entradas) - todas as transações de crédito pagas
    final totalCreditsResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE is_credit = 1 AND date BETWEEN ? AND ? AND is_paid = 1',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    // Total de débitos pagos (saídas) - todas as transações de débito pagas
    final totalDebitsPaidResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE is_credit = 0 AND date BETWEEN ? AND ? AND is_paid = 1',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    // Total de débitos pendentes (saídas) - todas as transações de débito não pagas
    final totalDebitsPendingResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE is_credit = 0 AND date BETWEEN ? AND ? AND is_paid = 0',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    // Para compatibilidade com a interface atual, separamos por tipo:
    // Receitas (créditos do tipo 4)
    final incomeResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = "4" AND is_credit = 1 AND date BETWEEN ? AND ? AND is_paid = 1',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    // Investimentos (créditos do tipo 1)
    final investmentResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = "1" AND is_credit = 1 AND date BETWEEN ? AND ? AND is_paid = 1',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    // Despesas pagas (débitos do tipo 5)
    final expensesPaidResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = "5" AND is_credit = 0 AND date BETWEEN ? AND ? AND is_paid = 1',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    // Despesas pendentes (débitos do tipo 5)
    final expensesPendingResult = await conn.query(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = "5" AND is_credit = 0 AND date BETWEEN ? AND ? AND is_paid = 0',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );

    final totalCredits = (totalCreditsResult.first['total'] as num).toDouble();
    final totalDebitsPaid = (totalDebitsPaidResult.first['total'] as num)
        .toDouble();
    final totalDebitsPending = (totalDebitsPendingResult.first['total'] as num)
        .toDouble();
    final totalIncome = (incomeResult.first['total'] as num).toDouble();
    final totalInvestments = (investmentResult.first['total'] as num)
        .toDouble();
    final totalExpensesPaid = (expensesPaidResult.first['total'] as num)
        .toDouble();
    final totalExpensesPending = (expensesPendingResult.first['total'] as num)
        .toDouble();

    // Saldo = Total Créditos - Total Débitos Pagos (transações efetivadas)
    final balance =
        totalCredits -
        (totalDebitsPaid + totalDebitsPending + totalInvestments);

    return {
      'totalIncome': totalIncome,
      'totalExpensePaid': totalExpensesPaid,
      'totalExpensePending': totalExpensesPending,
      'totalInvestments': totalInvestments,
      'totalCredits': totalCredits,
      'totalDebitsPaid': totalDebitsPaid,
      'totalDebitsPending': totalDebitsPending,
      'balance': balance,
    };
  }
}

// Extensions para copyWith
extension BankExtension on Bank {
  Bank copyWith({
    int? id,
    String? name,
    String? code,
    String? logoUrl,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bank(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      logoUrl: logoUrl ?? this.logoUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension ExpenseTypeExtension on ExpenseType {
  ExpenseType copyWith({
    int? id,
    String? name,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExpenseType(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension RevenueTypeExtension on RevenueType {
  RevenueType copyWith({
    int? id,
    String? name,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RevenueType(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension CreditCardExtension on CreditCard {
  CreditCard copyWith({
    int? id,
    int? bankId,
    String? name,
    String? lastFourDigits,
    double? creditLimit,
    int? closingDay,
    int? dueDay,
    String? brand,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CreditCard(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      name: name ?? this.name,
      lastFourDigits: lastFourDigits ?? this.lastFourDigits,
      creditLimit: creditLimit ?? this.creditLimit,
      closingDay: closingDay ?? this.closingDay,
      dueDay: dueDay ?? this.dueDay,
      brand: brand ?? this.brand,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension InvestmentTypeExtension on InvestmentType {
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

extension TransactionExtension on Transaction {
  Transaction copyWith({
    int? id,
    String? type,
    String? description,
    double? amount,
    DateTime? date,
    int? categoryId,
    int? bankId,
    int? creditCardId,
    bool? isPaid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      bankId: bankId ?? this.bankId,
      creditCardId: creditCardId ?? this.creditCardId,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
