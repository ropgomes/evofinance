@echo off
echo ========================================
echo SETUP ANDROID PARA EVOFINANCE
echo ========================================
echo.
echo Este script ira configurar o ambiente Android
echo para desenvolvimento mobile.
echo.
pause

echo Baixando Android Studio...
echo.
echo Por favor, baixe o Android Studio manualmente de:
echo https://developer.android.com/studio
echo.
echo Apos a instalacao:
echo 1. Abra o Android Studio
echo 2. Complete a configuracao inicial
echo 3. Va em Tools > AVD Manager
echo 4. Crie um novo dispositivo virtual
echo 5. Execute: flutter doctor --android-licenses
echo 6. Execute: flutter emulators
echo 7. Execute: flutter run
echo.
pause

echo Verificando Flutter...
flutter doctor

echo.
echo Configuracao mobile-only...
flutter config --no-enable-web --no-enable-windows-desktop --no-enable-linux-desktop --no-enable-macos-desktop

echo.
echo ========================================
echo PROXIMOS PASSOS:
echo 1. Instale o Android Studio
echo 2. Configure um emulador
echo 3. Execute: flutter run
echo ========================================
pause
