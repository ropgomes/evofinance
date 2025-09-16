import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/movement_type.dart';
import '../widgets/app_footer.dart';

class ManageMovementTypesScreen extends StatefulWidget {
  const ManageMovementTypesScreen({super.key});

  @override
  State<ManageMovementTypesScreen> createState() => _ManageMovementTypesScreenState();
}

class _ManageMovementTypesScreenState extends State<ManageMovementTypesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de Movimentação'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orange,
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.movementTypes.length,
            itemBuilder: (context, index) {
              final movementType = provider.movementTypes[index];
              return _buildMovementTypeCard(movementType);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMovementTypeDialog(),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.black,
        tooltip: 'Adicionar novo tipo',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  Widget _buildMovementTypeCard(MovementType movementType) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange,
          child: Text(
            movementType.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          movementType.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chave: ${movementType.key}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showEditMovementTypeDialog(movementType);
                break;
              case 'delete':
                _confirmDeleteMovementType(movementType);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Editar'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete),
                title: Text('Excluir'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  void _showAddMovementTypeDialog() {
    _showMovementTypeDialog();
  }

  void _showEditMovementTypeDialog(MovementType movementType) {
    _showMovementTypeDialog(movementType: movementType);
  }

  void _showMovementTypeDialog({MovementType? movementType}) {
    final isEditing = movementType != null;
    final nameController = TextEditingController(text: movementType?.name ?? '');
    final keyController = TextEditingController(text: movementType?.key ?? '');
    
    bool hasCategory = movementType?.hasCategory ?? true;
    bool categoryRequired = movementType?.categoryRequired ?? true;
    bool hasBank = movementType?.hasBank ?? true;
    bool bankRequired = movementType?.bankRequired ?? true;
    bool showPaidCard = movementType?.showPaidCard ?? false;
    bool showPendingCard = movementType?.showPendingCard ?? false;
    bool showPaidPendingSplit = movementType?.showPaidPendingSplit ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEditing ? 'Editar Tipo de Movimentação' : 'Novo Tipo de Movimentação'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do tipo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: keyController,
                  decoration: const InputDecoration(
                    labelText: 'Chave única (ex: 1, 4, 5)',
                    border: OutlineInputBorder(),
                    helperText: 'Identificador único numérico',
                  ),
                ),
                const SizedBox(height: 16),
                
                // Configurações de Categoria
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Configurações de Categoria:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                CheckboxListTile(
                  title: const Text('Exibir campo categoria'),
                  value: hasCategory,
                  onChanged: (value) {
                    setState(() {
                      hasCategory = value ?? false;
                      if (!hasCategory) categoryRequired = false;
                    });
                  },
                  activeColor: Colors.orange,
                ),
                CheckboxListTile(
                  title: const Text('Categoria obrigatória'),
                  value: hasCategory && categoryRequired,
                  onChanged: hasCategory ? (value) {
                    setState(() {
                      categoryRequired = value ?? false;
                    });
                  } : null,
                  activeColor: Colors.orange,
                ),
                
                const SizedBox(height: 8),
                
                // Configurações de Banco
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Configurações de Banco:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                CheckboxListTile(
                  title: const Text('Exibir campo banco'),
                  value: hasBank,
                  onChanged: (value) {
                    setState(() {
                      hasBank = value ?? false;
                      if (!hasBank) bankRequired = false;
                    });
                  },
                  activeColor: Colors.orange,
                ),
                CheckboxListTile(
                  title: const Text('Banco obrigatório'),
                  value: hasBank && bankRequired,
                  onChanged: hasBank ? (value) {
                    setState(() {
                      bankRequired = value ?? false;
                    });
                  } : null,
                  activeColor: Colors.orange,
                ),
                
                const SizedBox(height: 8),
                
                // Configurações de Dashboard
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Configurações de Dashboard:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                CheckboxListTile(
                  title: const Text('Mostrar card de Pagos'),
                  subtitle: const Text('Exibe card com valores pagos no dashboard'),
                  value: showPaidCard,
                  onChanged: (value) {
                    setState(() {
                      showPaidCard = value ?? false;
                    });
                  },
                  activeColor: Colors.orange,
                ),
                CheckboxListTile(
                  title: const Text('Mostrar card de Pendentes'),
                  subtitle: const Text('Exibe card com valores pendentes no dashboard'),
                  value: showPendingCard,
                  onChanged: (value) {
                    setState(() {
                      showPendingCard = value ?? false;
                    });
                  },
                  activeColor: Colors.orange,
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
                if (nameController.text.isNotEmpty && keyController.text.isNotEmpty) {
                  final now = DateTime.now();
                  final newMovementType = MovementType(
                    id: movementType?.id,
                    name: nameController.text,
                    key: keyController.text,
                    hasCategory: hasCategory,
                    categoryRequired: categoryRequired,
                    hasBank: hasBank,
                    bankRequired: bankRequired,
                    showPaidCard: showPaidCard,
                    showPendingCard: showPendingCard,
                    showPaidPendingSplit: showPaidPendingSplit,
                    createdAt: movementType?.createdAt ?? now,
                    updatedAt: now,
                  );

                  final provider = Provider.of<FinanceProvider>(context, listen: false);
                  
                  if (isEditing) {
                    provider.updateMovementType(newMovementType);
                  } else {
                    provider.addMovementType(newMovementType);
                  }

                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEditing 
                        ? 'Tipo de movimentação atualizado!'
                        : 'Tipo de movimentação criado!'),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.black,
              ),
              child: Text(isEditing ? 'Atualizar' : 'Criar'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteMovementType(MovementType movementType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Tipo de Movimentação'),
        content: Text(
          'Tem certeza que deseja excluir o tipo "${movementType.name}"?\n\n'
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = Provider.of<FinanceProvider>(context, listen: false);
              provider.deleteMovementType(movementType);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Tipo "${movementType.name}" excluído!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}