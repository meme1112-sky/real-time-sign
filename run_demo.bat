@echo off
echo ========================================
echo    MVP Sign Language App - DEMO MODE
echo ========================================
echo.
echo This demo showcases bilingual functionality
echo without requiring a microphone!
echo.
echo Features:
echo - English and Arabic language support
echo - Simulated speech recognition
echo - Animated 3D avatar
echo - Text-to-speech in both languages
echo.
echo Starting demo application...
echo.

cd /d "%~dp0"
flutter run

echo.
echo Demo finished. Press any key to exit...
pause >nul 