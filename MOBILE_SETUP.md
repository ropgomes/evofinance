# EvoFinance - Mobile Financial Management App

Este projeto é uma aplicação **EXCLUSIVAMENTE MOBILE** para gestão financeira.

## Plataformas Suportadas
- ✅ Android
- ✅ iOS
- ❌ Web (DESABILITADO)
- ❌ Windows Desktop (DESABILITADO)
- ❌ Linux Desktop (DESABILITADO)
- ❌ macOS Desktop (DESABILITADO)

## Configuração do Ambiente Android

### 1. Instalar Android Studio
```bash
# Baixe de: https://developer.android.com/studio
# Ou execute o script: setup_android.bat
```

### 2. Configurar SDK e Emulador
```bash
# Após instalar o Android Studio:
flutter doctor --android-licenses
flutter doctor
```

### 3. Criar Emulador
```bash
# No Android Studio:
# Tools > AVD Manager > Create Virtual Device
# Escolha um device (ex: Pixel 6)
# Escolha uma API (ex: API 33)
```

### 4. Executar App
```bash
flutter emulators
flutter run
```

## Banco de Dados
- **Host:** mysql11-farm10.kinghost.net
- **Usuário:** evolusoftware
- **Senha:** And250505
- **Database:** evolusoftware

## Estrutura Mobile-Only
```
lib/
├── main.dart                 # Entry point mobile
├── models/                   # Data models
├── providers/                # State management
├── screens/                  # Mobile screens
├── services/                 # MySQL connection
└── widgets/                  # Mobile widgets
```

## Comandos Importantes
```bash
# Verificar dispositivos mobile
flutter devices

# Listar emuladores
flutter emulators

# Executar no emulador
flutter run

# Build para Android
flutter build apk

# Build para iOS (somente no macOS)
flutter build ios
```

## IMPORTANTE
Esta aplicação está configurada para funcionar APENAS em dispositivos móveis (Android/iOS). 
Web e Desktop foram desabilitados intencionalmente.
