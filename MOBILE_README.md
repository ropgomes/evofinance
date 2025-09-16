# EvoFinance - Aplicação Mobile de Gestão Financeira

## 🎯 OBJETIVO
Aplicação **EXCLUSIVAMENTE MOBILE** (Android/iOS) para gestão de gastos e investimentos financeiros com conexão direta ao banco MySQL.

## 📱 PLATAFORMAS SUPORTADAS
- ✅ **Android** (Principal)
- ✅ **iOS** (Compatível)
- ❌ **Web** (DESABILITADO)
- ❌ **Desktop** (DESABILITADO)

## 🗄️ BANCO DE DADOS
- **Host:** mysql11-farm10.kinghost.net
- **Usuário:** evolusoftware
- **Senha:** And250505
- **Database:** evolusoftware

## 🏗️ FUNCIONALIDADES IMPLEMENTADAS

### Dashboard Principal
- Cards com totais de receitas, despesas e saldo
- Filtros por período (7, 15, 30, 60 dias)
- Gráfico de pizza com visão geral financeira
- Lista de transações recentes
- Atualização automática dos dados

### Cadastro de Transações
- Formulário completo para receitas e despesas
- Seleção de categorias (tipos de receita/despesa)
- Associação com bancos e cartões de crédito
- Controle de status (pago/pendente)
- Validação de campos obrigatórios

### Configurações
- Gerenciamento de bancos
- Acesso a todos os cadastros
- Interface de configurações organizadas

### Modelos de Dados
- **Bancos**: Cadastro de instituições financeiras
- **Cartões de Crédito**: Com limite, vencimento, bandeira
- **Tipos de Despesas**: Categorização de gastos
- **Tipos de Receitas**: Categorização de entradas
- **Tipos de Investimentos**: Classificação por categoria
- **Transações**: Movimentações financeiras completas

## 🚀 COMO EXECUTAR

### 1. Pré-requisitos
```bash
# Verificar se Flutter está instalado
flutter --version

# Verificar configuração mobile-only
flutter doctor
```

### 2. Configurar Android
```bash
# Executar script de configuração
.\configure_android.bat

# Ou manualmente baixar SDK
.\download_android_sdk.ps1

# Aceitar licenças
flutter doctor --android-licenses

# Verificar configuração
flutter doctor
```

### 3. Criar Emulador Android
```bash
# Listar emuladores disponíveis
flutter emulators

# Se não houver, criar no Android Studio:
# Tools > AVD Manager > Create Virtual Device
```

### 4. Executar Aplicação
```bash
# Instalar dependências
flutter pub get

# Listar dispositivos
flutter devices

# Executar no emulador/dispositivo
flutter run

# Ou executar em dispositivo específico
flutter run -d <device_id>
```

## 🔧 COMANDOS ÚTEIS

### Desenvolvimento
```bash
# Hot reload durante desenvolvimento
r (no terminal do flutter run)

# Hot restart
R (no terminal do flutter run)

# Limpar cache
flutter clean && flutter pub get
```

### Build
```bash
# Build APK para Android
flutter build apk

# Build App Bundle (Google Play)
flutter build appbundle

# Build para iOS (apenas no macOS)
flutter build ios
```

### Debug
```bash
# Verificar logs
flutter logs

# Inspecionar app
flutter inspector

# Análise de performance
flutter analyze
```

## 📁 ESTRUTURA DO PROJETO

```
lib/
├── main.dart                     # Entry point mobile
├── models/                       # Modelos de dados
│   ├── bank.dart                 # Modelo de banco
│   ├── credit_card.dart          # Modelo de cartão
│   ├── expense_type.dart         # Tipos de despesa
│   ├── revenue_type.dart         # Tipos de receita
│   ├── investment_type.dart      # Tipos de investimento
│   └── transaction.dart          # Transações
├── providers/                    # Gerenciamento de estado
│   ├── dashboard_provider.dart   # Estado do dashboard
│   └── finance_provider.dart     # Estado geral financeiro
├── screens/                      # Telas da aplicação
│   ├── home_screen.dart          # Tela principal com navegação
│   ├── dashboard_screen.dart     # Dashboard financeiro
│   ├── add_transaction_screen.dart # Adicionar transação
│   ├── manage_banks_screen.dart  # Gerenciar bancos
│   └── settings_screen.dart      # Configurações
├── services/                     # Serviços
│   ├── database_service.dart     # Conexão MySQL
│   └── finance_repository.dart   # Repository pattern
└── widgets/                      # Componentes reutilizáveis
    ├── dashboard_card.dart       # Cards do dashboard
    └── transaction_list_item.dart # Item de transação
```

## 🔍 DEBUGGING

### Problemas Comuns

1. **Android SDK não encontrado**
   ```bash
   flutter config --android-sdk "C:\Users\%USERNAME%\AppData\Local\Android\Sdk"
   flutter doctor --android-licenses
   ```

2. **Emulador não inicia**
   ```bash
   flutter emulators
   flutter emulators --launch <emulator_name>
   ```

3. **Erro de conexão MySQL**
   - Verificar credenciais no `database_service.dart`
   - Confirmar conectividade de rede
   - Testar conexão em ambiente mobile (não web)

4. **Dependências não encontradas**
   ```bash
   flutter clean
   flutter pub get
   ```

## 🌟 PRÓXIMAS FUNCIONALIDADES

- [ ] Gerenciamento completo de cartões de crédito
- [ ] CRUD completo para tipos de despesas/receitas
- [ ] Gerenciamento de tipos de investimentos
- [ ] Relatórios detalhados por período
- [ ] Gráficos avançados (barras, linhas)
- [ ] Exportação de dados (CSV, PDF)
- [ ] Notificações de vencimento
- [ ] Backup automático
- [ ] Metas financeiras
- [ ] Categorização automática por ML

## ⚡ PERFORMANCE

- Carregamento assíncrono de dados
- Cache inteligente com Provider
- Paginação em listas grandes
- Otimização de consultas MySQL
- Loading states em todas as operações

## 🔒 SEGURANÇA

- Conexão segura com MySQL
- Validação de dados no frontend
- Sanitização de inputs
- Tratamento de erros robusto

---

**Desenvolvido exclusivamente para dispositivos móveis Android/iOS**  
**Conecta diretamente ao banco MySQL da Kinghost**
