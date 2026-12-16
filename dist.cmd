@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dist.ps1" %*
set "code=%ERRORLEVEL%"
pause
exit /b %code%
