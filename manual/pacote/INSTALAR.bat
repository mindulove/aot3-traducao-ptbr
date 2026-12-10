@echo off
setlocal
title Attack on Titan 3 em PT-BR - Instalar (RNR)
set "RC=1"
if not exist "%~dp0instalar.ps1" goto semarquivos
if not exist "%~dp0hpatchz.exe" goto semarquivos
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar.ps1" %*
set "RC=%ERRORLEVEL%"
goto fim
:semarquivos
echo.
echo Faltam arquivos do pacote ao lado deste .bat.
echo Extraia TODOS os arquivos do zip e rode o INSTALAR.bat a partir dessa pasta.
:fim
echo.
pause
exit /b %RC%
