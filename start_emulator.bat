@echo off
SET "EMULATOR_PATH=C:\Users\USER-WIN11\AppData\Local\Android\Sdk\emulator\emulator.exe"
SET "AVD_NAME=Medium_Phone_API_36.1"

echo ========================================
echo SONIC - EMULATOR LAUNCHER
echo ========================================

echo Menjalankan Emulator: %AVD_NAME%...
:: Mencoba menjalankan emulator di background
start /B "SONIC_EMULATOR" "%EMULATOR_PATH%" -avd %AVD_NAME% -no-snapshot-load -no-boot-anim

echo.
echo Mencoba memverifikasi proses...
:: Jeda 5 detik
ping 127.0.0.1 -n 6 > nul

echo Emulator sudah diperintahkan untuk jalan.
echo.
echo TIPS: 
echo 1. Pastikan tidak ada emulator lain yang sedang jalan.
echo 2. Tunggu 1 menit sampai emulator masuk ke layar HOME.
echo 3. Baru jalankan ./run_app.bat
echo.
pause
