import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/movement_type.dart';
import '../widgets/app_footer.dart';

class MovementTypeConfigScreen extends StatelessWidget {
  const MovementTypeConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar Tipos de Movimento'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orange,
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Configure quais campos são obrigatórios para cada tipo de movimentação:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              
              // Configurações para cada tipo de movimento
              ...provider.movementTypes.map((movementType) => 
                _buildMovementTypeConfig(context, provider, movementType),
              ),
              
              const SizedBox(height: 24),
              
              // Botões de ação
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => _resetToDefaults(context, provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Restaurar Padrões'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Concluído'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  Widget _buildMovementTypeConfig(
    BuildContext context, 
    FinanceProvider provider, 
    MovementType movementType
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              movementType.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 16),
            
            // Configuração de Categoria
            Text(
              'Categoria',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Exibir campo categoria'),
                    value: movementType.hasCategory,
                    onChanged: (value) {
                      final updatedType = movementType.copyWith(
                        hasCategory: value ?? false,
                        categoryRequired: value == false ? false : movementType.categoryRequired,
                      );
                      provider.updateMovementType(updatedType);
                    },
                    activeColor: Colors.orange,
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Categoria obrigatória'),
                    value: movementType.hasCategory && movementType.categoryRequired,
                    onChanged: movementType.hasCategory ? (value) {
                      final updatedType = movementType.copyWith(
                        categoryRequired: value ?? false,
                      );
                      provider.updateMovementType(updatedType);
                    } : null,
                    activeColor: Colors.orange,
                  ),
                ),
              ],
            ),
            
            const Divider(),
            
            // Configuração de Quadro Pago/Pendente
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Mostrar quadro Pago/Pendente'),
              subtitle: const Text('Exibe cards separados para valores pagos e pendentes no dashboard'),
              value: movementType.showPaidPendingSplit,
              onChanged: (value) {
                final updatedType = movementType.copyWith(
                  showPaidPendingSplit: value ?? false,
                );
                provider.updateMovementType(updatedType);
              },
              activeColor: Colors.orange,
            ),
            
            const Divider(),
            
            // Configuração de Banco
            Text(
              'Banco',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Exibir campo banco'),
                    value: movementType.hasBank,
                    onChanged: (value) {
                      final updatedType = movementType.copyWith(
                        hasBank: value ?? false,
                        bankRequired: value == false ? false : movementType.bankRequired,
                      );
                      provider.updateMovementType(updatedType);
                    },
                    activeColor: Colors.orange,
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Banco obrigatório'),
                    value: movementType.hasBank && movementType.bankRequired,
                    onChanged: movementType.hasBank ? (value) {
                      final updatedType = movementType.copyWith(
                        bankRequired: value ?? false,
                      );
                      provider.updateMovementType(updatedType);
                    } : null,
                    activeColor: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _resetToDefaults(BuildContext context, FinanceProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurar Configurações Padrão'),
        content: const Text(
          'Tem certeza que deseja restaurar todas as configurações para os valores padrão? '
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.resetMovementTypesToDefault();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Configurações restauradas para o padrão!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.black,
            ),
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
  }
}