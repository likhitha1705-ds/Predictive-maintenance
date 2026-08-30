@echo off
echo ==========================================
echo  PREDICTIVE MAINTENANCE - Frontend
echo ==========================================
echo.

cd /d "%~dp0frontend"

echo Installing Node dependencies...
call npm install

echo.
echo Starting React frontend on http://localhost:3000
echo.
call npm run dev

pause
