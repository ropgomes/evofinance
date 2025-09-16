# Script para configurar Android SDK para Flutter
Write-Host "Configurando Android SDK para Flutter..." -ForegroundColor Green

# Criar diretório para Android SDK
$sdkPath = "$env:LOCALAPPDATA\Android\Sdk"
if (!(Test-Path $sdkPath)) {
    New-Item -Path $sdkPath -ItemType Directory -Force
    Write-Host "Diretório SDK criado: $sdkPath" -ForegroundColor Yellow
}

# Baixar command line tools
$toolsUrl = "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip"
$toolsZip = "$env:TEMP\commandlinetools.zip"
$toolsPath = "$sdkPath\cmdline-tools"

Write-Host "Baixando Android Command Line Tools..." -ForegroundColor Yellow
try {
    Invoke-WebRequest -Uri $toolsUrl -OutFile $toolsZip -UseBasicParsing
    Write-Host "Download concluído!" -ForegroundColor Green
    
    # Extrair tools
    if (!(Test-Path $toolsPath)) {
        New-Item -Path $toolsPath -ItemType Directory -Force
    }
    
    Expand-Archive -Path $toolsZip -DestinationPath $toolsPath -Force
    
    # Mover para estrutura correta
    $extractedPath = "$toolsPath\cmdline-tools"
    $latestPath = "$toolsPath\latest"
    
    if (Test-Path $extractedPath) {
        if (Test-Path $latestPath) {
            Remove-Item $latestPath -Recurse -Force
        }
        Move-Item $extractedPath $latestPath
        Write-Host "Command Line Tools configurados!" -ForegroundColor Green
    }
    
    # Configurar variáveis de ambiente
    $env:ANDROID_HOME = $sdkPath
    $env:ANDROID_SDK_ROOT = $sdkPath
    
    # Configurar Flutter para usar este SDK
    Write-Host "Configurando Flutter..." -ForegroundColor Yellow
    & flutter config --android-sdk $sdkPath
    
    Write-Host "Instalando componentes essenciais do SDK..." -ForegroundColor Yellow
    
    # Instalar platform-tools e build-tools
    $sdkManager = "$latestPath\bin\sdkmanager.bat"
    if (Test-Path $sdkManager) {
        & $sdkManager --licenses
        & $sdkManager "platform-tools" "build-tools;34.0.0" "platforms;android-34" "emulator"
        Write-Host "Componentes instalados!" -ForegroundColor Green
    }
    
    Write-Host "Verificando configuração..." -ForegroundColor Yellow
    & flutter doctor
    
} catch {
    Write-Host "Erro durante a configuração: $_" -ForegroundColor Red
}

Write-Host "Script concluído!" -ForegroundColor Green
