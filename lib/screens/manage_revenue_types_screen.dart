import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/revenue_type.dart';
import '../widgets/app_footer.dart';

class ManageRevenueTypesScreen extends StatefulWidget {
  const ManageRevenueTypesScreen({super.key});

  @override
  State<ManageRevenueTypesScreen> createState() =>
      _ManageRevenueTypesScreenState();
}

class _ManageRevenueTypesScreenState extends State<ManageRevenueTypesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  RevenueType? _editingRevenueType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() async {
    try {
      print('Iniciando carregamento de tipos de receitas...');
      await Provider.of<FinanceProvider>(
        context,
        listen: false,
      ).loadRevenueTypes();
      print('Tipos de receitas carregados com sucesso');
    } catch (e) {
      print('Erro detalhado ao carregar tipos de receitas: $e');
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
        title: const Text('Tipos de Receitas'),
        //actions: [
        //  IconButton(
        //    onPressed: _showAddRevenueTypeDialog,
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
                    onPressed: () => provider.loadRevenueTypes(),
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          final revenueTypes = provider.revenueTypes;

          if (revenueTypes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.attach_money_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum tipo de receita cadastrado',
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
            itemCount: revenueTypes.length,
            itemBuilder: (context, index) {
              final revenueType = revenueTypes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.withOpacity(0.1),
                    child: const Icon(Icons.attach_money, color: Colors.green),
                  ),
                  title: Text(
                    revenueType.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: revenueType.description.isNotEmpty
                      ? Text(revenueType.description)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () =>
                            _showEditRevenueTypeDialog(revenueType),
                        icon: const Icon(Icons.edit, color: Colors.blue),
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(revenueType),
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
        onPressed: () => _showAddRevenueTypeDialog(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  void _showAddRevenueTypeDialog() {
    _editingRevenueType = null;
    _nameController.clear();
    _descriptionController.clear();
    _showRevenueTypeDialog();
  }

  void _showEditRevenueTypeDialog(RevenueType revenueType) {
    _editingRevenueType = revenueType;
    _nameController.text = revenueType.name;
    _descriptionController.text = revenueType.description;
    _showRevenueTypeDialog();
  }

  void _showRevenueTypeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            _editingRevenueType == null
                ? 'Novo Tipo de Receita'
                : 'Editar Tipo de Receita',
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
              onPressed: _saveRevenueType,
              child: Text(_editingRevenueType == null ? 'Adicionar' : 'Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _saveRevenueType() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<FinanceProvider>(context, listen: false);

      try {
        if (_editingRevenueType == null) {
          // Criar novo
          final newRevenueType = RevenueType(
            id: 0,
            name: _nameController.text,
            description: _descriptionController.text,
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await provider.addRevenueType(newRevenueType);
        } else {
          // TODO: Implementar método updateRevenueType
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
                _editingRevenueType == null
                    ? 'Tipo de receita adicionado com sucesso!'
                    : 'Tipo de receita atualizado com sucesso!',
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

  void _confirmDelete(RevenueType revenueType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Exclusão'),
          content: Text(
            'Deseja realmente excluir o tipo de receita "${revenueType.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteRevenueType(revenueType);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  void _deleteRevenueType(RevenueType revenueType) async {
    try {
      // TODO: Implementar método deleteRevenueType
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
