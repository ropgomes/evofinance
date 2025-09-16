import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/dashboard_provider.dart';
import '../providers/finance_provider.dart';
import '../models/movement_type.dart';
import '../widgets/transaction_list_item.dart';
import 'add_transaction_screen.dart';
import '../screens/transactions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, FinanceProvider>(
      builder: (context, dashboardProvider, financeProvider, child) {
        if (dashboardProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (dashboardProvider.error != null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Dashboard')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erro: ${dashboardProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => dashboardProvider.loadDashboardData(),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                Text(
                  'Evo',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                Text(
                  'Finance',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildPeriodSelector(dashboardProvider),
                const SizedBox(height: 16),
                _buildSummaryCards(dashboardProvider, financeProvider),
                const SizedBox(height: 24),
                _buildChart(dashboardProvider, financeProvider),
                const SizedBox(height: 24),
                _buildRecentTransactions(dashboardProvider),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddTransactionScreen(),
                ),
              );
              if (result == true) {
                dashboardProvider.loadDashboardData();
              }
            },
            backgroundColor: Colors.orange,
            foregroundColor: Colors.black,
            tooltip: 'Adicionar nova transação',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  bool _hasSpecialTreatment(MovementType movementType) {
    return movementType.showPaidCard || movementType.showPendingCard;
  }

  bool _shouldShowPaidCard(MovementType movementType) {
    return movementType.showPaidCard;
  }

  bool _shouldShowPendingCard(MovementType movementType) {
    return movementType.showPendingCard;
  }

  Widget _buildSummaryCards(
    DashboardProvider provider,
    FinanceProvider financeProvider,
  ) {
    final movementTypes = financeProvider.movementTypes;

    return Column(
      children: [
        // Dynamic cards based on movement types - apenas se deve mostrar card genérico
        for (var movementType in movementTypes)
          if (movementType.showPaidPendingSplit &&
              !_hasSpecialTreatment(movementType))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        _getIconForMovementType(movementType.key),
                        size: 40,
                        color: _getColorForMovementType(movementType.key),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movementType.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'R\$ ${_getValueForMovementType(provider, movementType.key).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _getColorForMovementType(
                                  movementType.key,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

        // Generate special treatment cards dynamically
        ..._buildSpecialTreatmentCards(provider, financeProvider),

        // Balance card
        const SizedBox(height: 8),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  size: 40,
                  color: provider.balance >= 0 ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Saldo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'R\$ ${provider.balance.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: provider.balance >= 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  double _getValueForMovementType(DashboardProvider provider, String key) {
    switch (key) {
      case 'income':
      case '4':
        return provider.totalCredits;
      case 'expense':
      case '5':
        return provider.totalDebitsPaid +
            provider.totalDebitsPending; // Total combined
      case 'investment':
      case '1':
        return 0.0; // Investment functionality not yet implemented
      default:
        return 0.0;
    }
  }

  IconData _getIconForMovementType(String key) {
    switch (key) {
      case 'income':
      case '4':
        return Icons.trending_up;
      case 'expense':
      case '5':
        return Icons.trending_down;
      case 'investment':
      case '1':
        return Icons.savings;
      default:
        return Icons.account_balance_wallet;
    }
  }

  Color _getColorForMovementType(String key) {
    switch (key) {
      case 'income':
      case '4':
        return Colors.green;
      case 'expense':
      case '5':
        return Colors.red;
      case 'investment':
      case '1':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  Widget _buildRecentTransactions(DashboardProvider provider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transações Recentes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const TransactionsScreen(),
                      ),
                    );
                  },
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (provider.recentTransactions.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                alignment: Alignment.center,
                child: const Column(
                  children: [
                    Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Nenhuma transação encontrada',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.recentTransactions.take(5).length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final transaction = provider.recentTransactions[index];
                  return TransactionListItem(transaction: transaction);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(DashboardProvider provider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Período',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _showMonthPicker(context, provider),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        provider.monthLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(
    DashboardProvider dashboardProvider,
    FinanceProvider financeProvider,
  ) {
    return Column(
      children: [
        // Gráfico de Movimentações Pendentes
        //_buildPendingChart(dashboardProvider, financeProvider),
        //const SizedBox(height: 16),
        // Gráfico de Movimentações Pagas
        _buildPaidChart(dashboardProvider, financeProvider),
      ],
    );
  }

  Widget _buildPaidChart(
    DashboardProvider dashboardProvider,
    FinanceProvider financeProvider,
  ) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Movimentações',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _buildBarChart(_getPaidBarData(dashboardProvider), [
                Colors.green,
                Colors.red,
                Colors.purple,
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(List<BarChartGroupData> barGroups, List<Color> colors) {
    if (barGroups.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              'Sem dados para exibir',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _getMaxValue(barGroups) * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  'R\$ ${rod.toY.toStringAsFixed(0)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      'R\$ ${(value / 1000).toStringAsFixed(0)}K',
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return const SizedBox.shrink(); // Não mostrar labels no eixo X
                },
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            horizontalInterval: _getMaxValue(barGroups) / 4,
            getDrawingHorizontalLine: (value) {
              return const FlLine(color: Colors.grey, strokeWidth: 0.5);
            },
            drawVerticalLine: false,
          ),
          barGroups: barGroups,
        ),
      ),
    );
  }

  double _getMaxValue(List<BarChartGroupData> barGroups) {
    double max = 0;
    for (var group in barGroups) {
      for (var rod in group.barRods) {
        if (rod.toY > max) {
          max = rod.toY;
        }
      }
    }
    return max > 0 ? max : 1000; // Valor mínimo para evitar divisão por zero
  }

  List<BarChartGroupData> _getPaidBarData(DashboardProvider provider) {
    List<BarChartGroupData> barGroups = [];
    int index = 0;

    // Créditos pagos (valores positivos)
    final paidCredits = provider.totalCredits;
    if (paidCredits > 0) {
      barGroups.add(
        BarChartGroupData(
          x: index++,
          barRods: [
            BarChartRodData(
              toY: paidCredits,
              color: Colors.green,
              width: 40,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
          ],
        ),
      );
    }

    // Débitos pagos (valores que representam saídas)
    final paidDebits = provider.totalDebitsPaid;
    if (paidDebits > 0) {
      barGroups.add(
        BarChartGroupData(
          x: index++,
          barRods: [
            BarChartRodData(
              toY: paidDebits,
              color: Colors.red,
              width: 40,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
          ],
        ),
      );
    }

    return barGroups;
  }

  void _showMonthPicker(BuildContext context, DashboardProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        int selectedYear = provider.selectedMonth.year;
        int selectedMonth = provider.selectedMonth.month;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Selecionar Período'),
              content: SizedBox(
                height: 400,
                width: 320,
                child: Column(
                  children: [
                    // Seletor de Ano
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Ano',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    selectedYear--;
                                  });
                                },
                                icon: const Icon(Icons.chevron_left),
                              ),
                              Text(
                                selectedYear.toString(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    selectedYear++;
                                  });
                                },
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Seletor de Mês
                    const Text(
                      'Mês',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 2.2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                        itemCount: 12,
                        itemBuilder: (context, index) {
                          final month = index + 1;
                          final isSelected = selectedMonth == month;
                          return ElevatedButton(
                            onPressed: () {
                              setState(() {
                                selectedMonth = month;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isSelected
                                  ? Colors.orange
                                  : Colors.grey[200],
                              foregroundColor: isSelected
                                  ? Colors.white
                                  : Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _getMonthName(month),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newDate = DateTime(selectedYear, selectedMonth);
                    Navigator.of(context).pop();
                    provider.changeMonth(newDate);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirmar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    return months[month - 1];
  }

  List<Widget> _buildSpecialTreatmentCards(
    DashboardProvider provider,
    FinanceProvider financeProvider,
  ) {
    final List<Widget> cards = [];
    final movementTypes = financeProvider.movementTypes;

    for (var movementType in movementTypes) {
      if (_hasSpecialTreatment(movementType)) {
        // Create paid card if enabled
        if (_shouldShowPaidCard(movementType)) {
          cards.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        _getPaidIconForMovementType(movementType.key),
                        size: 40,
                        color: _getPaidColorForMovementType(movementType.key),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getPaidLabelForMovementType(movementType),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'R\$ ${_getSpecialTreatmentValue(provider, movementType.key, 'paid').toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _getPaidColorForMovementType(
                                  movementType.key,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Create pending card if enabled
        if (_shouldShowPendingCard(movementType)) {
          cards.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        _getPendingIconForMovementType(movementType.key),
                        size: 40,
                        color: _getPendingColorForMovementType(
                          movementType.key,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getPendingLabelForMovementType(movementType),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'R\$ ${_getSpecialTreatmentValue(provider, movementType.key, 'pending').toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _getPendingColorForMovementType(
                                  movementType.key,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
      }
    }

    return cards;
  }

  double _getSpecialTreatmentValue(
    DashboardProvider provider,
    String typeKey,
    String status,
  ) {
    switch (typeKey) {
      case '5': // Despesas (Débitos)
        return status == 'paid'
            ? provider.totalDebitsPaid
            : provider.totalDebitsPending;
      case '4': // Receitas (Créditos)
        return provider
            .totalCredits; // Credits are always considered "received"
      default:
        return 0.0;
    }
  }

  // Métodos auxiliares para obter ícones, cores e labels dos cartões especiais
  IconData _getPaidIconForMovementType(String typeKey) {
    switch (typeKey) {
      case '5': // Despesas
        return Icons.check_circle;
      case '4': // Receitas
        return Icons.check_circle_outline;
      default:
        return Icons.check_circle;
    }
  }

  IconData _getPendingIconForMovementType(String typeKey) {
    switch (typeKey) {
      case '5': // Despesas
        return Icons.pending;
      case '4': // Receitas
        return Icons.schedule;
      default:
        return Icons.pending;
    }
  }

  Color _getPaidColorForMovementType(String typeKey) {
    switch (typeKey) {
      case '5': // Despesas
        return Colors.green;
      case '4': // Receitas
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  Color _getPendingColorForMovementType(String typeKey) {
    switch (typeKey) {
      case '5': // Despesas
        return Colors.orange;
      case '4': // Receitas
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String _getPaidLabelForMovementType(MovementType movementType) {
    switch (movementType.key) {
      case '5': // Despesas
        return 'Despesas Pagas';
      case '4': // Receitas
        return 'Receitas Recebidas';
      default:
        return '${movementType.name} Pagas';
    }
  }

  String _getPendingLabelForMovementType(MovementType movementType) {
    switch (movementType.key) {
      case '5': // Despesas
        return 'Despesas Pendentes';
      case '4': // Receitas
        return 'Receitas Pendentes';
      default:
        return '${movementType.name} Pendentes';
    }
  }
}
