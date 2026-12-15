@echo off
setlocal
if exist "H:\LOVE\love.exe" (
    start "" "H:\LOVE\love.exe" "%~dp0."
    exit /b
)
where love.exe >nul 2>nul
if not errorlevel 1 (
    start "" love.exe "%~dp0."
    exit /b
)
echo LOVE 11.5 is required. Drag this folder onto love.exe to play.
pause
