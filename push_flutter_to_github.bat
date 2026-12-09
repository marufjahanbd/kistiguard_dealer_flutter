@echo off
setlocal
echo ========================================================
echo   KistiGuard Flutter Dealer Hub - Git Push to GitHub
echo ========================================================

set PATH=C:\laragon\bin\git\bin;%PATH%

cd /d "%~dp0"

echo [1/3] Adding all files to git...
git add .

echo [2/3] Committing changes...
git commit -m "feat: complete KistiGuard Dealer Flutter Hub app with API integration and GitHub Actions build"

echo [3/3] Pushing to GitHub...
git push origin main

echo.
echo ========================================================
echo   Push complete! Check GitHub Actions tab for APK build.
echo ========================================================
pause
