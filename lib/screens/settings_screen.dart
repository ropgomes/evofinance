import 'package:flutter/material.dart';
import 'manage_banks_screen.dart';
import 'manage_movement_types_screen.dart';
import 'manage_expense_types_screen.dart';
import 'manage_revenue_types_screen.dart';
import 'manage_investment_types_screen.dart';
import '../widgets/app_footer.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(context, 'Cadastros'),
          _buildSettingsCard(
            context,
            title: 'Tipos de Movimentação',
            subtitle: 'Cadastre e gerencie tipos de movimentação',
            icon: Icons.category,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ManageMovementTypesScreen(),
                ),
              );
            },
          ),
          _buildSettingsCard(
            context,
            title: 'Bancos',
            subtitle: 'Gerencie seus bancos',
            icon: Icons.account_balance,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ManageBanksScreen(),
                ),
              );
            },
          ),
          _buildSettingsCard(
            context,
            title: 'Cartões de Crédito',
            subtitle: 'Gerencie seus cartões de crédito',
            icon: Icons.credit_card,
            onTap: () {
              // TODO: Navigate to manage credit cards screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Em desenvolvimento')),
              );
            },
          ),
          _buildSettingsCard(
            context,
            title: 'Tipos de Despesas',
            subtitle: 'Gerencie categorias de despesas',
            icon: Icons.shopping_cart,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ManageExpenseTypesScreen(),
                ),
              );
            },
          ),
          _buildSettingsCard(
            context,
            title: 'Tipos de Receitas',
            subtitle: 'Gerencie categorias de receitas',
            icon: Icons.attach_money,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ManageRevenueTypesScreen(),
                ),
              );
            },
          ),
          _buildSettingsCard(
            context,
            title: 'Tipos de Investimentos',
            subtitle: 'Gerencie tipos de investimentos',
            icon: Icons.trending_up,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ManageInvestmentTypesScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Dados'),
          _buildSettingsCard(
            context,
            title: 'Exportar Dados',
            subtitle: 'Exportar dados para backup',
            icon: Icons.file_download,
            onTap: () {
              // TODO: Implement data export
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Em desenvolvimento')),
              );
            },
          ),
          _buildSettingsCard(
            context,
            title: 'Importar Dados',
            subtitle: 'Importar dados de backup',
            icon: Icons.file_upload,
            onTap: () {
              // TODO: Implement data import
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Em desenvolvimento')),
              );
            },
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Sobre'),
          _buildSettingsCard(
            context,
            title: 'Versão',
            subtitle: '1.0.0',
            icon: Icons.info,
            onTap: () {},
          ),
        ],
      ),
      bottomNavigationBar: const AppFooter(currentPage: 'settings'),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withOpacity(0.1),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
