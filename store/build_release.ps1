# build_release.ps1
# 1. Bump version
# 2. Run Flutter build APK
# 3. Notify user

Write-Host "--- Starting Masterpiece Release Build ---" -ForegroundColor Cyan

# 1. Bump version
powershell -File .\bump_version.ps1

if ($LASTEXITCODE -ne 0) {
    Write-Error "Version bump failed. Aborting build."
    exit 1
}

# 2. Build APK
Write-Host "Running Flutter Build..." -ForegroundColor Yellow
flutter build apk --release

if ($LASTEXITCODE -eq 0) {
    Write-Host "`nBUILD SUCCESSFUL! 🎉" -ForegroundColor Green
    Write-Host "Output: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Gray
} else {
    Write-Error "Flutter build failed."
    exit 1
}
