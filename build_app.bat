@echo off
echo ========================================
echo    FLUTTER BUILD SCRIPT - 3ILM NAFI3
echo ========================================
echo.

echo 1. Nettoyage du projet...
flutter clean
echo.

echo 2. Recuperation des dependances...
flutter pub get
echo.

echo 3. Construction APK Release...
flutter build apk --release
echo.

echo 4. Verification du fichier APK...
if exist "build\app\outputs\apk\release\app-release.apk" (
    echo ✅ APK genere avec succes !
    echo    Fichier: build\app\outputs\apk\release\app-release.apk
    dir "build\app\outputs\apk\release\app-release.apk"
) else (
    echo ❌ APK non trouve. Build a echoue.
)
echo.

echo 5. Construction Android App Bundle (optionnel)...
flutter build appbundle --release
echo.

echo 6. Verification du fichier AAB...
if exist "build\app\outputs\bundle\release\app-release.aab" (
    echo ✅ AAB genere avec succes !
    echo    Fichier: build\app\outputs\bundle\release\app-release.aab
    dir "build\app\outputs\bundle\release\app-release.aab"
) else (
    echo ❌ AAB non trouve. Build a echoue.
)

echo.
echo ========================================
echo        BUILD TERMINE
echo ========================================
pause