import 'package:flutter/foundation.dart';
import '../services/finance_repository.dart';
import '../services/database_service.dart';
import '../models/transaction.dart';
import 'package:intl/intl.dart';

class DashboardProvider with ChangeNotifier {
  final FinanceRepository _repository = FinanceRepository();
  
  Map<String, double> _dashboardData = {
    'totalIncome': 0.0,
    'totalExpensePaid': 0.0,
    'totalExpensePending': 0.0,
    'totalInvestments': 0.0,
    'totalCredits': 0.0,
    'totalDebitsPaid': 0.0,
    'totalDebitsPending': 0.0,
    'balance': 0.0,
  };
  
  List<Transaction> _recentTransactions = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedMonth = DateTime.now();

  Map<String, double> get dashboardData => _dashboardData;
  List<Transaction> get recentTransactions => _recentTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedMonth => _selectedMonth;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Initialize database on first load
      final dbService = DatabaseService();
      await dbService.createTables();
      
      // Get start and end dates for the selected month
      final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
      final endDate = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
      
      print('🔍 Dashboard Debug: Carregando dados de $startDate até $endDate');
      
      _dashboardData = await _repository.getDashboardData(startDate, endDate);
      _recentTransactions = await _repository.getTransactionsByPeriod(startDate, endDate);
      
      print('💰 Dashboard Debug: Dados carregados:');
      print('   - Total Income: ${_dashboardData['totalIncome']}');
      print('   - Total Expense Paid: ${_dashboardData['totalExpensePaid']}');
      print('   - Total Expense Pending: ${_dashboardData['totalExpensePending']}');
      print('   - Total Investments: ${_dashboardData['totalInvestments']}');
      print('   - Total Credits: ${_dashboardData['totalCredits']}');
      print('   - Total Debits Paid: ${_dashboardData['totalDebitsPaid']}');
      print('   - Total Debits Pending: ${_dashboardData['totalDebitsPending']}');
      print('   - Balance: ${_dashboardData['balance']}');
      print('   - Recent Transactions: ${_recentTransactions.length}');
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void changeMonth(DateTime month) {
    if (_selectedMonth != month) {
      _selectedMonth = month;
      loadDashboardData();
    }
  }

  double get totalCredits => _dashboardData['totalCredits'] ?? 0.0;
  double get totalDebitsPaid => _dashboardData['totalDebitsPaid'] ?? 0.0;
  double get totalDebitsPending => _dashboardData['totalDebitsPending'] ?? 0.0;
  double get balance => _dashboardData['balance'] ?? 0.0;
  
  String get monthLabel {
    return DateFormat('MMMM yyyy', 'pt').format(_selectedMonth);
  }
}
