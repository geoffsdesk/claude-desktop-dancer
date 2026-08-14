@echo off
rem Makes her start with Windows.
copy /y "%~dp0Start-ClaudeDancer.vbs" "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Start-ClaudeDancer.vbs" >nul
if errorlevel 1 (echo Could not copy to Startup.) else (echo Added to Startup. She will dance on every login.)
pause
