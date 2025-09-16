# EvoFinance

Uma aplicação mobile para gestão de gastos e investimentos financeiros desenvolvida em Flutter.

## Funcionalidades

### Implementadas
- ✅ Dashboard com visão geral financeira
- ✅ Cadastro de transações (receitas e despesas)
- ✅ Gráficos de receitas vs despesas
- ✅ Filtros por período (7, 15, 30, 60 dias)
- ✅ Gerenciamento de bancos
- ✅ Conexão com banco de dados MySQL

### Cadastros Disponíveis
- ✅ Bancos
- ✅ Tipos de despesas
- ✅ Tipos de receitas
- ✅ Cartões de crédito
- ✅ Tipos de investimentos
- ✅ Transações financeiras

### Banco de Dados
- **Host:** mysql11-farm10.kinghost.net
- **Usuário:** evolusoftware
- **Senha:** And250505
- **Database:** evolusoftware

## Estrutura do Projeto

```
lib/
├── main.dart                 # Ponto de entrada da aplicação
├── models/                   # Modelos de dados
│   ├── bank.dart
│   ├── credit_card.dart
│   ├── expense_type.dart
│   ├── revenue_type.dart
│   ├── investment_type.dart
│   └── transaction.dart
├── providers/                # Gerenciamento de estado
│   ├── dashboard_provider.dart
│   └── finance_provider.dart
├── screens/                  # Telas da aplicação
│   ├── home_screen.dart
│   ├── dashboard_screen.dart
│   ├── add_transaction_screen.dart
│   ├── manage_banks_screen.dart
│   └── settings_screen.dart
├── services/                 # Serviços de conexão
│   ├── database_service.dart
│   └── finance_repository.dart
└── widgets/                  # Componentes reutilizáveis
    ├── dashboard_card.dart
    └── transaction_list_item.dart
```

## Dependências

- **flutter**: SDK do Flutter
- **provider**: Gerenciamento de estado
- **mysql1**: Conexão com MySQL
- **fl_chart**: Gráficos e visualizações
- **intl**: Formatação de datas e números
- **shared_preferences**: Armazenamento local

## Como Executar

1. Clone o repositório
2. Execute `flutter pub get` para instalar dependências
3. Execute `flutter run` para iniciar a aplicação

## Funcionalidades em Desenvolvimento

- 🔄 Gerenciamento completo de cartões de crédito
- 🔄 Gerenciamento de tipos de despesas e receitas
- 🔄 Gerenciamento de tipos de investimentos
- 🔄 Relatórios detalhados
- 🔄 Exportação/Importação de dados
- 🔄 Notificações de vencimento
- 🔄 Metas financeiras

## Tecnologias Utilizadas

- **Flutter**: Framework de desenvolvimento mobile
- **Dart**: Linguagem de programação
- **MySQL**: Banco de dados
- **Provider**: Arquitetura de estado
- **Material Design**: Design system

## Arquitetura

O projeto utiliza uma arquitetura baseada em Provider para gerenciamento de estado, com separação clara entre:

- **Models**: Representação dos dados
- **Services**: Lógica de negócio e conexão com APIs/BD
- **Providers**: Gerenciamento de estado
- **Screens**: Interface do usuário
- **Widgets**: Componentes reutilizáveis

## Status do Projeto

🚀 **Em desenvolvimento ativo**

Versão atual: 1.0.0

## Contribuição

Este é um projeto privado da Evolusoftware.

## Licença

Todos os direitos reservados - Evolusoftware 2025
