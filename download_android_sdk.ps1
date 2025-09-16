#!/bin/bash

# Script para download e configuração do Android SDK
echo "========================================="
echo "BAIXANDO ANDROID SDK COMMAND LINE TOOLS"
echo "========================================="

$SDK_DIR = "C:\Users\$env:USERNAME\AppData\Local\Android\Sdk"
$CMDTOOLS_URL = "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip"
$TEMP_DIR = "$env:TEMP\android-cmdtools"

# Criar diretórios
New-Item -ItemType Directory -Force -Path $SDK_DIR
New-Item -ItemType Directory -Force -Path $TEMP_DIR

# Download command line tools
Write-Host "Baixando Command Line Tools..."
Invoke-WebRequest -Uri $CMDTOOLS_URL -OutFile "$TEMP_DIR\cmdtools.zip"

# Extrair
Write-Host "Extraindo..."
Expand-Archive -Path "$TEMP_DIR\cmdtools.zip" -DestinationPath "$TEMP_DIR"

# Mover para local correto
Move-Item "$TEMP_DIR\cmdline-tools" "$SDK_DIR\cmdline-tools"
New-Item -ItemType Directory -Force -Path "$SDK_DIR\cmdline-tools\latest"
Move-Item "$SDK_DIR\cmdline-tools\*" "$SDK_DIR\cmdline-tools\latest\"

# Configurar Flutter
flutter config --android-sdk $SDK_DIR

Write-Host "Android SDK baixado e configurado!"
Write-Host "Agora execute: flutter doctor --android-licenses"
