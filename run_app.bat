@echo off
echo Iniciando EvoFinance...
echo.

echo Instalando dependencias...
flutter pub get

echo.
echo Executando aplicacao no Chrome...
flutter run -d chrome

pause
