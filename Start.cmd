@echo off
setlocal
cd /d "%~dp0" || exit /b 1
powershell.exe -NoProfile -Command "& ([scriptblock]::Create([IO.File]::ReadAllText((Join-Path $PWD 'Guard.ps1'))))"
if errorlevel 1 pause
