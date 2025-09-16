import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/expense_type.dart';
import '../widgets/app_footer.dart';

class ManageExpenseTypesScreen extends StatefulWidget {
  const ManageExpenseTypesScreen({super.key});

  @override
  State<ManageExpenseTypesScreen> createState() =>
      _ManageExpenseTypesScreenState();
}

class _ManageExpenseTypesScreenState extends State<ManageExpenseTypesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  ExpenseType? _editingExpenseType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() async {
    try {
      print('Iniciando carregamento de tipos de despesas...');
      await Provider.of<FinanceProvider>(
        context,
        listen: false,
      ).loadExpenseTypes();
      print('Tipos de despesas carregados com sucesso');
    } catch (e) {
      print('Erro detalhado ao carregar tipos de despesas: $e');
      print('Tipo do erro: ${e.runtimeType}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar dados: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de Despesas'),
        //actions: [
        //  IconButton(
        //    onPressed: _showAddExpenseTypeDialog,
        //    icon: const Icon(Icons.add),
        //  ),
        //],
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Erro: ${provider.error}'),
                  ElevatedButton(
                    onPressed: () => provider.loadExpenseTypes(),
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          final expenseTypes = provider.expenseTypes;

          if (expenseTypes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum tipo de despesa cadastrado',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Toque no botão + para adicionar',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: expenseTypes.length,
            itemBuilder: (context, index) {
              final expenseType = expenseTypes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    child: const Icon(Icons.shopping_cart, color: Colors.red),
                  ),
                  title: Text(
                    expenseType.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: expenseType.description.isNotEmpty
                      ? Text(expenseType.description)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () =>
                            _showEditExpenseTypeDialog(expenseType),
                        icon: const Icon(Icons.edit, color: Colors.blue),
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(expenseType),
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseTypeDialog(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  void _showAddExpenseTypeDialog() {
    _editingExpenseType = null;
    _nameController.clear();
    _descriptionController.clear();
    _showExpenseTypeDialog();
  }

  void _showEditExpenseTypeDialog(ExpenseType expenseType) {
    _editingExpenseType = expenseType;
    _nameController.text = expenseType.name;
    _descriptionController.text = expenseType.description;
    _showExpenseTypeDialog();
  }

  void _showExpenseTypeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            _editingExpenseType == null
                ? 'Novo Tipo de Despesa'
                : 'Editar Tipo de Despesa',
          ),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, insira o nome';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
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
              onPressed: _saveExpenseType,
              child: Text(_editingExpenseType == null ? 'Adicionar' : 'Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _saveExpenseType() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<FinanceProvider>(context, listen: false);

      try {
        if (_editingExpenseType == null) {
          // Criar novo
          final newExpenseType = ExpenseType(
            id: 0,
            name: _nameController.text,
            description: _descriptionController.text,
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await provider.addExpenseType(newExpenseType);
        } else {
          // Editar existente
          // TODO: Implementar método updateExpenseType
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Funcionalidade de edição em desenvolvimento'),
            ),
          );
          return;
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _editingExpenseType == null
                    ? 'Tipo de despesa adicionado com sucesso!'
                    : 'Tipo de despesa atualizado com sucesso!',
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Erro: $e')));
        }
      }
    }
  }

  void _confirmDelete(ExpenseType expenseType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Exclusão'),
          content: Text(
            'Deseja realmente excluir o tipo de despesa "${expenseType.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteExpenseType(expenseType);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  void _deleteExpenseType(ExpenseType expenseType) async {
    try {
      // TODO: Implementar método deleteExpenseType
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Funcionalidade de exclusão em desenvolvimento'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao excluir: $e')));
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
