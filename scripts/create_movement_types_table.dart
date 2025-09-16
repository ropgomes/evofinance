import 'dart:io';
import '../lib/services/database_service.dart';

void main() async {
  print('🔧 Criando tabela movement_types...');
  
  try {
    final dbService = DatabaseService();
    
    // Criar todas as tabelas (incluindo movement_types)
    await dbService.createTables();
    print('✅ Tabelas criadas com sucesso!');
    
    // Verificar se a tabela movement_types foi criada
    print('\n🔍 Verificando dados da tabela movement_types...');
    final movementTypes = await dbService.getAllMovementTypes();
    
    if (movementTypes.isEmpty) {
      print('⚠️ Tabela está vazia. Os dados iniciais devem ter sido inseridos.');
    } else {
      print('✅ Dados encontrados na tabela:');
      for (var type in movementTypes) {
        print('  - ID: ${type['id']}, Nome: ${type['name']}, Key: ${type['key']}');
        print('    Paid Card: ${type['show_paid_card']}, Pending Card: ${type['show_pending_card']}');
      }
    }
    
    // Fechar conexão
    await dbService.closeConnection();
    print('\n🎉 Script executado com sucesso!');
    
  } catch (e) {
    print('❌ Erro ao executar script: $e');
    exit(1);
  }
}