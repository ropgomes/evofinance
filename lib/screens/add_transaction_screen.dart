import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/finance_provider.dart';
import '../models/transaction.dart';
import '../models/expense_type.dart';
import '../models/revenue_type.dart';
import '../models/investment_type.dart';
import '../widgets/app_footer.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  String _selectedType =
      '5'; // Chave para Despesas (1=Investimentos, 4=Receitas, 5=Despesas)
  DateTime _selectedDate = DateTime.now();
  int? _selectedCategoryId;
  int? _selectedBankId;
  int? _selectedCreditCardId;
  bool _isPaid = false;
  bool _isCredit = true; // true = crédito (entrada), false = débito (saída)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceProvider>().loadAllData();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Transação')),
      body: Consumer<FinanceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Get movement type configuration
          final movementType = provider.getMovementTypeByKey(_selectedType);
          final showCategory = movementType?.hasCategory ?? true;
          final categoryRequired = movementType?.categoryRequired ?? true;
          final showBank = movementType?.hasBank ?? true;
          final bankRequired = movementType?.bankRequired ?? true;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Movement Type selector
                  Text(
                    'Movimentação',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Movimentação',
                      hintText: 'Selecione o tipo de movimentação',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedType,
                    items: provider.movementTypes.map((movementType) {
                      return DropdownMenuItem<String>(
                        value: movementType.key,
                        child: Text(movementType.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                        _selectedCategoryId = null;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Selecione o tipo de movimentação';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Descrição',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, insira uma descrição';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Valor',
                      border: OutlineInputBorder(),
                      prefixText: 'R\$ ',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, insira um valor';
                      }
                      if (double.tryParse(value.replaceAll(',', '.')) == null) {
                        return 'Por favor, insira um valor válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Credit/Debit selector
                  Text(
                    'Tipo de Operação',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: RadioListTile<bool>(
                            title: const Text('Crédito'),
                            value: true,
                            groupValue: _isCredit,
                            onChanged: (value) {
                              setState(() {
                                _isCredit = value!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<bool>(
                            title: const Text('Débito'),
                            value: false,
                            groupValue: _isCredit,
                            onChanged: (value) {
                              setState(() {
                                _isCredit = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date
                  ListTile(
                    title: Text(
                      'Data: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null && picked != _selectedDate) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Category
                  if (showCategory) ...[
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            decoration: InputDecoration(
                              labelText: categoryRequired
                                  ? 'Categoria'
                                  : 'Categoria (opcional)',
                              hintText: 'Selecione uma categoria',
                              border: const OutlineInputBorder(),
                            ),
                            value: _selectedCategoryId,
                            validator: categoryRequired
                                ? (value) {
                                    if (value == null) {
                                      return 'Selecione uma categoria';
                                    }
                                    return null;
                                  }
                                : null,
                            items:
                                _selectedType ==
                                    '4' // Chave 4 = Receitas
                                ? provider.revenueTypes.map((type) {
                                    return DropdownMenuItem<int>(
                                      value: type.id,
                                      child: Text(type.name),
                                    );
                                  }).toList()
                                : _selectedType ==
                                      '5' // Chave 5 = Despesas
                                ? provider.expenseTypes.map((type) {
                                    return DropdownMenuItem<int>(
                                      value: type.id,
                                      child: Text(type.name),
                                    );
                                  }).toList()
                                : provider.investmentTypes.map((type) {
                                    return DropdownMenuItem<int>(
                                      value: type.id,
                                      child: Text(type.name),
                                    );
                                  }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategoryId = value;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () =>
                              _showAddCategoryDialog(context, provider),
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: 'Adicionar nova categoria',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Bank
                  if (showBank) ...[
                    DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: bankRequired ? 'Banco' : 'Banco (opcional)',
                        border: const OutlineInputBorder(),
                      ),
                      value: _selectedBankId,
                      validator: bankRequired
                          ? (value) {
                              if (value == null) {
                                return 'Selecione um banco';
                              }
                              return null;
                            }
                          : null,
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Selecione um banco'),
                        ),
                        ...provider.banks.map((bank) {
                          return DropdownMenuItem<int>(
                            value: bank.id,
                            child: Text(bank.name),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedBankId = value;
                          _selectedCreditCardId = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Credit Card (only for expenses)
                  if (_selectedType == '5' &&
                      _selectedBankId != null) // Chave 5 = Despesas
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: 'Cartão de Crédito (opcional)',
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedCreditCardId,
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Selecione um cartão'),
                        ),
                        ...provider.creditCards
                            .where((card) => card.bankId == _selectedBankId)
                            .map((card) {
                              return DropdownMenuItem<int>(
                                value: card.id,
                                child: Text(
                                  '${card.name} - *${card.lastFourDigits}',
                                ),
                              );
                            }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCreditCardId = value;
                        });
                      },
                    ),

                  if (_selectedType == '5' &&
                      _selectedBankId != null) // Chave 5 = Despesas
                    const SizedBox(height: 16),

                  // Paid status (only for expenses)
                  if (_selectedType == '5') // Chave 5 = Despesas
                    CheckboxListTile(
                      title: const Text('Pago'),
                      value: _isPaid,
                      onChanged: (value) {
                        setState(() {
                          _isPaid = value ?? false;
                        });
                      },
                    ),

                  const SizedBox(height: 32),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveTransaction,
                      child: const Text('Salvar Transação'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  void _saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null) {
      return;
    }

    final transaction = Transaction(
      type: _selectedType,
      description: _descriptionController.text,
      amount: amount,
      date: _selectedDate,
      categoryId: _selectedCategoryId,
      bankId: _selectedBankId,
      creditCardId: _selectedCreditCardId,
      isPaid: _selectedType == '4'
          ? true
          : _isPaid, // Chave 4 = Receitas (sempre pagas)
      isCredit: _isCredit,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await context.read<FinanceProvider>().addTransaction(transaction);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transação salva com sucesso!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao salvar transação: $e')));
      }
    }
  }

  void _showAddCategoryDialog(BuildContext context, FinanceProvider provider) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            _selectedType ==
                    '4' // Chave 4 = Receitas
                ? 'Nova Categoria de Receita'
                : _selectedType ==
                      '5' // Chave 5 = Despesas
                ? 'Nova Categoria de Despesa'
                : 'Nova Categoria de Investimento',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome da categoria',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              if (_selectedType == '1') ...[
                // Chave 1 = Investimentos
                const SizedBox(height: 16),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Categoria (ex: CDB, LCI, Ações)',
                    border: OutlineInputBorder(),
                    helperText: 'CDB, LCI, LCA, Tesouro, Ações, etc.',
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty &&
                    (_selectedType != '1' ||
                        categoryController.text.isNotEmpty)) {
                  // Chave 1 = Investimentos
                  try {
                    final now = DateTime.now();
                    if (_selectedType == '4') {
                      // Chave 4 = Receitas
                      final revenueType = RevenueType(
                        name: nameController.text,
                        description: descriptionController.text.isEmpty
                            ? nameController.text
                            : descriptionController.text,
                        createdAt: now,
                        updatedAt: now,
                      );
                      await provider.addRevenueType(revenueType);
                    } else if (_selectedType == '5') {
                      // Chave 5 = Despesas
                      final expenseType = ExpenseType(
                        name: nameController.text,
                        description: descriptionController.text.isEmpty
                            ? nameController.text
                            : descriptionController.text,
                        createdAt: now,
                        updatedAt: now,
                      );
                      await provider.addExpenseType(expenseType);
                    } else {
                      // ID 1 = Investimentos
                      final investmentType = InvestmentType(
                        name: nameController.text,
                        description: descriptionController.text.isEmpty
                            ? nameController.text
                            : descriptionController.text,
                        category: categoryController.text.isEmpty
                            ? 'Outros'
                            : categoryController.text,
                        createdAt: now,
                        updatedAt: now,
                      );
                      await provider.addInvestmentType(investmentType);
                    }
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Categoria adicionada com sucesso!'),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erro ao adicionar categoria: $e'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
  }
}
