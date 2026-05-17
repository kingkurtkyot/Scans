# bump_version.ps1
# Automatically bumps the semantic version in pubspec.yaml
# Usage: ./bump_version.ps1

$pubspecPath = "pubspec.yaml"
if (-Not (Test-Path $pubspecPath)) {
    Write-Error "pubspec.yaml not found in current directory."
    exit 1
}

$content = Get-Content $pubspecPath -Raw
$versionRegex = "version: (\d+)\.(\d+)\.(\d+)\+(\d+)"

if ($content -match $versionRegex) {
    $major = [int]$Matches[1]
    $minor = [int]$Matches[2]
    $patch = [int]$Matches[3]
    $build = [int]$Matches[4]

    # Increment patch and build
    $newPatch = $patch + 1
    $newBuild = $build + 1
    $newVersion = "$major.$minor.$newPatch+$newBuild"

    $newContent = $content -replace "version: $major\.$minor\.$patch\+$build", "version: $newVersion"
    $newContent | Set-Content $pubspecPath -NoNewline

    Write-Host "Successfully bumped version to: $newVersion 🚀"
    exit 0
} else {
    Write-Error "Could not find version string in pubspec.yaml"
    exit 1
}
