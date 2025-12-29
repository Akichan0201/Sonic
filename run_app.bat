@echo off
SET "FLUTTER_PATH=C:\src\flutter\flutter\bin"
SET "GIT_PATH=C:\laragon\bin\git\bin"
SET "ANDROID_TOOLS=C:\Users\USER-WIN11\AppData\Local\Android\Sdk\platform-tools"
SET "PWSH_PATH=C:\Windows\System32\WindowsPowerShell\v1.0"

SET "PATH=%FLUTTER_PATH%;%GIT_PATH%;%ANDROID_TOOLS%;%PWSH_PATH%;%SystemRoot%\system32;%SystemRoot%;%SystemRoot%\System32\Wbem"

echo ========================================
echo SONIC - APP RUNNER
echo ========================================

echo Menunggu emulator online...
adb wait-for-device
echo Emulator terdeteksi!

echo Melakukan pengecekan akhir...
adb devices

echo.
echo Memulai Aplikasi SONIC...
flutter run -d emulator-5554
pause
