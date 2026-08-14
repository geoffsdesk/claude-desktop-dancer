@echo off
setlocal
set "DIR=%USERPROFILE%\.claude-dancer"
if not exist "%DIR%" mkdir "%DIR%"
if "%~1"=="" (
  echo Usage: claude-status ^<state^> ["message"]
  echo   states: idle  dance  party  think  working  cheer  done  sleep
  echo   example: claude-status working "reading your spreadsheet"
  exit /b 1
)
>"%DIR%\status.txt" echo %~1^|%~2
endlocal
