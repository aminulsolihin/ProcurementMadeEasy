@echo off
chcp 65001 >nul
cd /d "%~dp0"
"C:\Users\ACER 05\Documents\Work\PC4\Slide Scanner\TER\procurement-report-combiner\target\release\combine.exe" build "TER.package.json"
echo.
pause
