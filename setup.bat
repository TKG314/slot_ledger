@echo off
setlocal
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo [ERROR] flutter not found. Add Flutter SDK to PATH.
  pause & exit /b 1
)

if not exist app (
  echo === Creating Flutter project ===
  call flutter create --org com.tkg --project-name slot_ledger --platforms android app
  if errorlevel 1 ( pause & exit /b 1 )
)

echo === Copying source files ===
xcopy /E /Y /I lib app\lib >nul
copy  /Y   pubspec.yaml app\pubspec.yaml >nul
if exist assets ( xcopy /E /Y /I assets app\assets >nul )
xcopy /E /Y /I android_overlay app\android >nul

cd app
echo === flutter pub get ===
call flutter pub get
if errorlevel 1 ( pause & exit /b 1 )

echo === Building APK ===
call flutter build apk --release
if errorlevel 1 ( pause & exit /b 1 )

set APK=%~dp0app\build\app\outputs\flutter-apk\app-release.apk
echo.
echo === Build complete ===

where adb >nul 2>nul
if errorlevel 1 (
  echo [INFO] adb not found. Install skipped.
  echo APK: %APK%
  pause & exit /b 0
)

echo === Connected devices ===
adb devices

for /f "skip=1 tokens=2" %%S in ('adb devices') do (
  if "%%S"=="device" goto :install
)
echo [WARN] No device found via adb.
echo Enable USB debugging on the phone and re-run.
echo APK: %APK%
pause & exit /b 0

:install
echo === Installing to device ===
adb install -r "%APK%"
if errorlevel 1 ( echo [ERROR] Install failed. & pause & exit /b 1 )
echo Done! Check your app drawer.
pause
endlocal
