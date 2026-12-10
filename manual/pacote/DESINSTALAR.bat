@echo off
setlocal
title Attack on Titan 3 em PT-BR - Desinstalar (RNR)
set "RC=1"
if not exist "%~dp0desinstalar.ps1" goto semarquivos
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0desinstalar.ps1" %*
set "RC=%ERRORLEVEL%"
goto fim
:semarquivos
echo.
echo Faltam arquivos do pacote ao lado deste .bat.
echo Extraia TODOS os arquivos do zip e rode o DESINSTALAR.bat a partir dessa pasta.
:fim
echo.
pause
exit /b %RC%
