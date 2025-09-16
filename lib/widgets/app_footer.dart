import 'package:evo_finance/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/transactions_screen.dart';

class AppFooter extends StatelessWidget {
  final String? currentPage;

  const AppFooter({super.key, this.currentPage});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _getCurrentIndex(),
      onTap: (index) => _onTabTapped(context, index),
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.black,
      selectedItemColor: Colors.orange,
      unselectedItemColor: Colors.orange.withOpacity(0.6),
      selectedLabelStyle: const TextStyle(color: Colors.orange),
      unselectedLabelStyle: TextStyle(color: Colors.orange.withOpacity(0.6)),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Transações',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Configurações',
        ),
      ],
    );
  }

  int _getCurrentIndex() {
    switch (currentPage) {
      case 'dashboard':
        return 0;
      case 'transactions':
        return 1;
      case 'settings':
        return 2;
      default:
        return 0;
    }
  }

  void _onTabTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        // Ir para Dashboard
        if (currentPage != 'dashboard') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
        break;
      case 1:
        // Ir para Transações
        if (currentPage != 'transactions') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TransactionsScreen()),
          );
        }
        break;
      case 2:
        // Ir para Configurações
        if (currentPage != 'settings') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          );
        }
        break;
    }
  }
}
