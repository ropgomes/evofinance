import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction.dart';
import '../widgets/app_footer.dart';
import 'package:intl/intl.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _filterType = 'all'; // all, credit, debit

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactions();
    });
  }

  Future<void> _loadTransactions() async {
    try {
      print('Carregando transações...');
      await Provider.of<FinanceProvider>(
        context,
        listen: false,
      ).loadTransactions(_startDate, _endDate);
      print('Transações carregadas com sucesso');
    } catch (e) {
      print('Erro ao carregar transações: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar transações: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transações'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orange,
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            onPressed: _showDateRangeDialog,
            icon: const Icon(Icons.date_range),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header com período e totais
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Período: ${DateFormat('dd/MM/yyyy').format(_startDate)} - ${DateFormat('dd/MM/yyyy').format(_endDate)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    Chip(
                      label: Text(_getFilterLabel()),
                      backgroundColor: _getFilterColor(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Consumer<FinanceProvider>(
                  builder: (context, provider, child) {
                    final transactions = _getFilteredTransactions(
                      provider.transactions,
                    );
                    final totalCredits = transactions
                        .where((t) => t.isCredit)
                        .fold(0.0, (sum, t) => sum + t.amount);
                    final totalDebits = transactions
                        .where((t) => !t.isCredit)
                        .fold(0.0, (sum, t) => sum + t.amount);

                    return Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            'Entradas',
                            totalCredits,
                            Colors.green,
                            Icons.arrow_upward,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildSummaryCard(
                            'Saídas',
                            totalDebits,
                            Colors.red,
                            Icons.arrow_downward,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildSummaryCard(
                            'Saldo',
                            totalCredits - totalDebits,
                            totalCredits >= totalDebits
                                ? Colors.green
                                : Colors.red,
                            Icons.account_balance_wallet,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // Lista de transações
          Expanded(
            child: Consumer<FinanceProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 64, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text('Erro: ${provider.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadTransactions,
                          child: const Text('Tentar Novamente'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredTransactions = _getFilteredTransactions(
                  provider.transactions,
                );

                if (filteredTransactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Nenhuma transação encontrada',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Altere o período ou filtros para ver mais resultados',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadTransactions,
                  child: ListView.builder(
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      return _buildTransactionCard(transaction);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppFooter(currentPage: 'transactions'),
    );
  }

  Widget _buildSummaryCard(
    String title,
    double value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'R\$ ${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    final isCredit = transaction.isCredit;
    final color = isCredit ? Colors.green : Colors.red;
    final icon = isCredit ? Icons.arrow_upward : Icons.arrow_downward;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          transaction.description,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('dd/MM/yyyy').format(transaction.date)),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getTransactionTypeColor(
                      transaction.type,
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getTransactionTypeName(transaction.type),
                    style: TextStyle(
                      fontSize: 12,
                      color: _getTransactionTypeColor(transaction.type),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: transaction.isPaid
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    transaction.isPaid ? 'Pago' : 'Pendente',
                    style: TextStyle(
                      fontSize: 12,
                      color: transaction.isPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Text(
          '${isCredit ? '+' : '-'} R\$ ${transaction.amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 16,
          ),
        ),
        onTap: () => _showTransactionDetails(transaction),
      ),
    );
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> transactions) {
    return transactions.where((transaction) {
      switch (_filterType) {
        case 'credit':
          return transaction.isCredit;
        case 'debit':
          return !transaction.isCredit;
        default:
          return true;
      }
    }).toList();
  }

  String _getFilterLabel() {
    switch (_filterType) {
      case 'credit':
        return 'Entradas';
      case 'debit':
        return 'Saídas';
      default:
        return 'Todas';
    }
  }

  Color _getFilterColor() {
    switch (_filterType) {
      case 'credit':
        return Colors.green;
      case 'debit':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String _getTransactionTypeName(String type) {
    switch (type) {
      case '1':
        return 'Investimento';
      case '4':
        return 'Receita';
      case '5':
        return 'Despesa';
      default:
        return 'Outro';
    }
  }

  Color _getTransactionTypeColor(String type) {
    switch (type) {
      case '1':
        return Colors.purple;
      case '4':
        return Colors.green;
      case '5':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrar Transações'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Todas'),
              value: 'all',
              groupValue: _filterType,
              onChanged: (value) {
                setState(() {
                  _filterType = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Apenas Entradas'),
              value: 'credit',
              groupValue: _filterType,
              onChanged: (value) {
                setState(() {
                  _filterType = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Apenas Saídas'),
              value: 'debit',
              groupValue: _filterType,
              onChanged: (value) {
                setState(() {
                  _filterType = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDateRangeDialog() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadTransactions();
    }
  }

  void _showTransactionDetails(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(transaction.description),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(
              'Valor',
              'R\$ ${transaction.amount.toStringAsFixed(2)}',
            ),
            _buildDetailRow(
              'Data',
              DateFormat('dd/MM/yyyy').format(transaction.date),
            ),
            _buildDetailRow('Tipo', _getTransactionTypeName(transaction.type)),
            _buildDetailRow(
              'Categoria',
              transaction.isCredit ? 'Entrada' : 'Saída',
            ),
            _buildDetailRow('Status', transaction.isPaid ? 'Pago' : 'Pendente'),
            if (transaction.bankId != null)
              _buildDetailRow('Banco ID', transaction.bankId.toString()),
            if (transaction.creditCardId != null)
              _buildDetailRow('Cartão ID', transaction.creditCardId.toString()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
