import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/investment_type.dart';
import '../widgets/app_footer.dart';

class ManageInvestmentTypesScreen extends StatefulWidget {
  const ManageInvestmentTypesScreen({super.key});

  @override
  State<ManageInvestmentTypesScreen> createState() =>
      _ManageInvestmentTypesScreenState();
}

class _ManageInvestmentTypesScreenState
    extends State<ManageInvestmentTypesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  InvestmentType? _editingInvestmentType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() async {
    try {
      print('Iniciando carregamento de tipos de investimentos...');
      await Provider.of<FinanceProvider>(
        context,
        listen: false,
      ).loadInvestmentTypes();
      print('Tipos de investimentos carregados com sucesso');
    } catch (e) {
      print('Erro detalhado ao carregar tipos de investimentos: $e');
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
        title: const Text('Tipos de Investimentos'),
        //actions: [
        //  IconButton(
        //    onPressed: _showAddInvestmentTypeDialog,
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
                    onPressed: () => provider.loadInvestmentTypes(),
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          final investmentTypes = provider.investmentTypes;

          if (investmentTypes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.trending_up_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum tipo de investimento cadastrado',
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
            itemCount: investmentTypes.length,
            itemBuilder: (context, index) {
              final investmentType = investmentTypes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    child: const Icon(Icons.trending_up, color: Colors.blue),
                  ),
                  title: Text(
                    investmentType.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: investmentType.description.isNotEmpty
                      ? Text(investmentType.description)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () =>
                            _showEditInvestmentTypeDialog(investmentType),
                        icon: const Icon(Icons.edit, color: Colors.blue),
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(investmentType),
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
        onPressed: () => _showAddInvestmentTypeDialog(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  void _showAddInvestmentTypeDialog() {
    _editingInvestmentType = null;
    _nameController.clear();
    _descriptionController.clear();
    _categoryController.clear();
    _showInvestmentTypeDialog();
  }

  void _showEditInvestmentTypeDialog(InvestmentType investmentType) {
    _editingInvestmentType = investmentType;
    _nameController.text = investmentType.name;
    _descriptionController.text = investmentType.description;
    _categoryController.text = investmentType.category;
    _showInvestmentTypeDialog();
  }

  void _showInvestmentTypeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            _editingInvestmentType == null
                ? 'Novo Tipo de Investimento'
                : 'Editar Tipo de Investimento',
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
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    hintText: 'Ex: CDB, LCI, LCA, Tesouro, Ações',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, insira a categoria';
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
              onPressed: _saveInvestmentType,
              child: Text(
                _editingInvestmentType == null ? 'Adicionar' : 'Salvar',
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveInvestmentType() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<FinanceProvider>(context, listen: false);

      try {
        if (_editingInvestmentType == null) {
          // Criar novo
          final newInvestmentType = InvestmentType(
            id: 0,
            name: _nameController.text,
            description: _descriptionController.text,
            category: _categoryController.text,
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await provider.addInvestmentType(newInvestmentType);
        } else {
          // TODO: Implementar método updateInvestmentType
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
                _editingInvestmentType == null
                    ? 'Tipo de investimento adicionado com sucesso!'
                    : 'Tipo de investimento atualizado com sucesso!',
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

  void _confirmDelete(InvestmentType investmentType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Exclusão'),
          content: Text(
            'Deseja realmente excluir o tipo de investimento "${investmentType.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteInvestmentType(investmentType);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  void _deleteInvestmentType(InvestmentType investmentType) async {
    try {
      // TODO: Implementar método deleteInvestmentType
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
    _categoryController.dispose();
    super.dispose();
  }
}
