@echo off
rem Fallback launcher - flashes a console for a second, then hides.
start "" /b powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0ClaudeDancer.ps1"
