@echo off
title Shadowz Print SP_UI7
cd /d "%~dp0"

set "PYTHON=%~dp0venv311\Scripts\python.exe"

if not exist "%PYTHON%" (
    echo Python 3.11 virtual environment not found.
    pause
    exit /b 1
)

echo Checking SP_UI7 Python environment...
"%PYTHON%" -c "import flask,pymysql,pyotp,qrcode,reportlab,openpyxl,PIL,dotenv"
if errorlevel 1 (
    echo Installing required packages...
    "%PYTHON%" -m pip install -r requirements.txt
    if errorlevel 1 (
        echo Package installation failed.
        pause
        exit /b 1
    )
)

netstat -ano | findstr ":3307 " | findstr "LISTENING" >nul
if errorlevel 1 (
    if not exist "%~dp0mysql_portable\data\mysql" (
        echo Initializing SP_UI7 MariaDB...
        "%~dp0mysql_portable\bin\mariadb-install-db.exe" --datadir="%~dp0mysql_portable\data"
        if errorlevel 1 (
            echo Database initialization failed.
            pause
            exit /b 1
        )
    )

    echo Starting SP_UI7 MariaDB on port 3307...
    start "SP_UI7 MariaDB" /min "%~dp0mysql_portable\bin\mariadbd.exe" --datadir="%~dp0mysql_portable\data" --port=3307 --bind-address=127.0.0.1

    "%PYTHON%" "%~dp0scripts\wait_for_mysql.py" 3307
    if errorlevel 1 (
        echo MariaDB failed to start.
        pause
        exit /b 1
    )
)

echo Starting Shadowz Print...
echo Storefront: http://127.0.0.1:8000
echo Admin: http://127.0.0.1:8000/admin

start "" cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:8000"

"%PYTHON%" server.py

pause
