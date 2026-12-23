@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title DT WEB - Auto Build ^& Run (0.0.0.0:8000)

cd /d "%~dp0"

where php >nul 2>nul
if errorlevel 1 (
    if exist "C:\xampp\php\php.exe" (
        set "PATH=C:\xampp\php;%PATH%"
    ) else (
        echo [LOI] Khong tim thay PHP trong PATH hoac C:\xampp\php.
        cmd /k
        exit /b 1
    )
)

echo [1/4] Kiem tra MySQL tai cong 3306...
netstat -ano | findstr ":3306 " | findstr "LISTENING" >nul
if errorlevel 1 (
    if exist "C:\xampp\mysql\bin\mysqld.exe" (
        echo [INFO] MySQL chua chay - dang tu dong khoi dong MySQL XAMPP...
        start "" /B "C:\xampp\mysql\bin\mysqld.exe" --defaults-file="C:\xampp\mysql\bin\my.ini" --standalone
        set /a MYSQL_WAIT=0
        :wait_mysql
        timeout /t 1 /nobreak >nul
        netstat -ano | findstr ":3306 " | findstr "LISTENING" >nul
        if errorlevel 1 (
            set /a MYSQL_WAIT+=1
            if !MYSQL_WAIT! LSS 12 goto wait_mysql
            echo [CANH BAO] MySQL chua san sang sau 12 giay. Hay kiem tra XAMPP Control Panel.
        ) else (
            echo [OK] MySQL XAMPP da khoi dong thanh cong.
        )
    ) else (
        echo [CANH BAO] MySQL cong 3306 chua bat. Hay bat MySQL truoc khi su dung.
    )
) else (
    echo [OK] MySQL dang chay tai cong 3306.
)

echo.
echo [2/4] Dang build giao dien React (npm.cmd run build)...
call npm.cmd run build
if errorlevel 1 (
    echo.
    echo [LOI] Build giao dien that bai.
    cmd /k
    exit /b 1
)

echo.
echo [3/4] Kiem tra phan mo rong Zalo Bot OTP trong .env...
findstr /I /R "^ZALO_BOT_OTP_ENABLED=true" ".env" >nul 2>nul
if not errorlevel 1 (
    echo [INFO] ZALO_BOT_OTP_ENABLED=true - dang khoi tao DB MySQL rieng cho Zalo Bot ^(php artisan zalo:migrate^)...
    php artisan zalo:migrate
    findstr /I /R "^ZALO_BOT_MODE=webhook" ".env" >nul 2>nul
    if errorlevel 1 (
        echo [INFO] Dang mo cua so php artisan zalo:poll...
        start "DT WEB - Zalo Bot OTP (zalo:poll)" cmd /k "cd /d %~dp0 && php artisan zalo:poll"
    ) else (
        echo [INFO] Che do webhook - nhan su kien qua /api/zalo/webhook.
    )
) else (
    echo [INFO] ZALO_BOT_OTP_ENABLED=false - bo qua Zalo Bot OTP.
)

echo.
netstat -ano | findstr ":8000 " | findstr "LISTENING" >nul
if not errorlevel 1 (
    echo [THONG BAO] Da build xong! Cong 8000 dang co server chay san tai http://127.0.0.1:8000
    start "" "http://127.0.0.1:8000"
    echo.
    cmd /k
    exit /b 0
)

echo [4/4] Dang khoi dong Laravel server...
echo ====================================================
echo   DT WEB (PC)  : http://127.0.0.1:8000
echo   DT WEB (LAN) : http://0.0.0.0:8000
echo   Dang nhap OTP: http://127.0.0.1:8000/dang-nhap
echo   Nhan Ctrl+C (chon N) de dung server va giu terminal.
echo ====================================================
echo.

start "" "http://127.0.0.1:8000"
php artisan serve --host=0.0.0.0 --port=8000

echo.
echo [THONG BAO] Server da dung. Terminal van giu mo tai %CD%.
cmd /k
