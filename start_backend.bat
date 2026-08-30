@echo off
echo ==========================================
echo  PREDICTIVE MAINTENANCE - Backend Server
echo ==========================================
echo.

cd /d "%~dp0backend"

echo Checking Python...
py -3 --version 2>nul || python --version
if errorlevel 1 (
    echo ERROR: Python not found. Please install Python 3.10+
    pause
    exit /b
)

echo.
echo Installing dependencies...
py -3 -m pip install -r requirements.txt

echo.
echo Starting Flask backend on http://localhost:5000
echo.
py -3 app.py

pause
