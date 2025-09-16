import 'package:flutter/foundation.dart';
import '../services/finance_repository.dart';
import '../models/bank.dart';
import '../models/credit_card.dart';
import '../models/expense_type.dart';
import '../models/revenue_type.dart';
import '../models/investment_type.dart';
import '../models/movement_type.dart';
import '../models/transaction.dart';

class FinanceProvider with ChangeNotifier {
  final FinanceRepository _repository = FinanceRepository();
  
  List<Bank> _banks = [];
  List<CreditCard> _creditCards = [];
  List<ExpenseType> _expenseTypes = [];
  List<RevenueType> _revenueTypes = [];
  List<InvestmentType> _investmentTypes = [];
  List<MovementType> _movementTypes = [];
  List<Transaction> _transactions = [];
  
  bool _isLoading = false;
  String? _error;

  // Constructor
  FinanceProvider() {
    // Initialize with default movement types
    _movementTypes = MovementType.defaultTypes;
  }

  // Getters
  List<Bank> get banks => _banks;
  List<CreditCard> get creditCards => _creditCards;
  List<ExpenseType> get expenseTypes => _expenseTypes;
  List<RevenueType> get revenueTypes => _revenueTypes;
  List<InvestmentType> get investmentTypes => _investmentTypes;
  List<MovementType> get movementTypes => _movementTypes;
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all data
  Future<void> loadAllData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.wait([
        loadBanks(),
        loadCreditCards(),
        loadExpenseTypes(),
        loadRevenueTypes(),
        loadInvestmentTypes(),
      ]);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Banks
  Future<void> loadBanks() async {
    try {
      _banks = await _repository.getAllBanks();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addBank(Bank bank) async {
    try {
      final newBank = await _repository.createBank(bank);
      _banks.add(newBank);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Credit Cards
  Future<void> loadCreditCards() async {
    try {
      _creditCards = await _repository.getAllCreditCards();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addCreditCard(CreditCard creditCard) async {
    try {
      final newCreditCard = await _repository.createCreditCard(creditCard);
      _creditCards.add(newCreditCard);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Expense Types
  Future<void> loadExpenseTypes() async {
    try {
      _expenseTypes = await _repository.getAllExpenseTypes();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addExpenseType(ExpenseType expenseType) async {
    try {
      final newExpenseType = await _repository.createExpenseType(expenseType);
      _expenseTypes.add(newExpenseType);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Revenue Types
  Future<void> loadRevenueTypes() async {
    try {
      _revenueTypes = await _repository.getAllRevenueTypes();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addRevenueType(RevenueType revenueType) async {
    try {
      final newRevenueType = await _repository.createRevenueType(revenueType);
      _revenueTypes.add(newRevenueType);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Investment Types
  Future<void> loadInvestmentTypes() async {
    try {
      _investmentTypes = await _repository.getAllInvestmentTypes();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addInvestmentType(InvestmentType investmentType) async {
    try {
      final newInvestmentType = await _repository.createInvestmentType(investmentType);
      _investmentTypes.add(newInvestmentType);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Transactions
  Future<void> loadTransactions(DateTime startDate, DateTime endDate) async {
    try {
      _transactions = await _repository.getTransactionsByPeriod(startDate, endDate);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      final newTransaction = await _repository.createTransaction(transaction);
      _transactions.insert(0, newTransaction);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Movement Types
  MovementType? getMovementTypeByKey(String key) {
    try {
      return _movementTypes.firstWhere((type) => type.key == key);
    } catch (e) {
      return null;
    }
  }

  void updateMovementType(MovementType updatedType) {
    final index = _movementTypes.indexWhere((type) => type.key == updatedType.key);
    if (index != -1) {
      _movementTypes[index] = updatedType;
      notifyListeners();
    }
  }

  void resetMovementTypesToDefault() {
    _movementTypes = MovementType.defaultTypes;
    notifyListeners();
  }

  void addMovementType(MovementType movementType) {
    _movementTypes.add(movementType);
    notifyListeners();
  }

  void deleteMovementType(MovementType movementType) {
    _movementTypes.removeWhere((type) => type.key == movementType.key);
    notifyListeners();
  }
}
