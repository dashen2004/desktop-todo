@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -Command "$script = Join-Path (Get-Location) 'Install.ps1'; Unblock-File -LiteralPath $script; & $script"
if errorlevel 1 pause
