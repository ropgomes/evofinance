@echo off
echo ========================================
echo CONFIGURANDO ANDROID SDK PARA EVOFINANCE
echo ========================================
echo.

REM Criar diretorio para SDK se nao existir
if not exist "C:\Android\Sdk" (
    echo Criando diretorio C:\Android\Sdk...
    mkdir "C:\Android\Sdk"
)

REM Configurar Flutter para usar o SDK
echo Configurando Flutter para usar Android SDK...
flutter config --android-sdk "C:\Android\Sdk"

echo.
echo ========================================
echo INSTRUCOES PARA COMPLETAR A CONFIGURACAO:
echo ========================================
echo.
echo 1. O Android Studio deve estar abrindo agora
echo 2. Na primeira inicializacao:
echo    - Aceite os termos e condicoes
echo    - Escolha "Standard" setup
echo    - Deixe baixar o SDK automaticamente
echo    - Anote o caminho do SDK (geralmente C:\Users\%USERNAME%\AppData\Local\Android\Sdk)
echo.
echo 3. Apos a instalacao completa:
echo    - Va em File ^> Settings ^> Appearance ^& Behavior ^> System Settings ^> Android SDK
echo    - Anote o caminho do SDK Path
echo    - Instale pelo menos uma API (recomendado: API 33 ou 34)
echo.
echo 4. Configure um emulador:
echo    - Va em Tools ^> AVD Manager
echo    - Clique em "Create Virtual Device"
echo    - Escolha um dispositivo (ex: Pixel 6)
echo    - Escolha uma API instalada
echo    - Finalize a criacao
echo.
echo 5. Volte aqui e execute:
echo    flutter config --android-sdk "CAMINHO_DO_SEU_SDK"
echo    flutter doctor --android-licenses
echo    flutter doctor
echo    flutter emulators
echo    flutter run
echo.
echo ========================================
pause
