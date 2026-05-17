# My Store — Auto Version Bumper
# Usage: .\bump_version.ps1 [patch|minor|major]
# Bumps the version in pubspec.yaml and builds a release APK

param(
    [string]$BumpType = "patch"
)

$pubspecPath = Join-Path $PSScriptRoot "..\pubspec.yaml"
$content = Get-Content $pubspecPath -Raw

# Extract current version
if ($content -match 'version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)') {
    $major = [int]$Matches[1]
    $minor = [int]$Matches[2]
    $patch = [int]$Matches[3]
    $build = [int]$Matches[4]

    switch ($BumpType) {
        "major" { $major++; $minor = 0; $patch = 0 }
        "minor" { $minor++; $patch = 0 }
        "patch" { $patch++ }
    }
    $build++

    $newVersion = "$major.$minor.$patch+$build"
    $oldVersion = $Matches[0]
    $content = $content -replace [regex]::Escape($oldVersion), "version: $newVersion"
    Set-Content $pubspecPath $content -NoNewline

    Write-Host "Version bumped to $newVersion" -ForegroundColor Green
    Write-Host "Building release APK..." -ForegroundColor Cyan

    flutter build apk --release

    Write-Host "Done! APK at build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Green
} else {
    Write-Host "ERROR: Could not find version in pubspec.yaml" -ForegroundColor Red
}
