$ErrorActionPreference = 'Stop'

$projectRoot = $PSScriptRoot
$latestApk = Join-Path $projectRoot 'Elemory-latest.apk'
$apkOutput = Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-release.apk'
$pubspecPath = Join-Path $projectRoot 'pubspec.yaml'

function Invoke-Flutter([string[]] $arguments) {
    & flutter @arguments
    if ($LASTEXITCODE -ne 0) {
        throw "flutter $($arguments -join ' ') failed with exit code $LASTEXITCODE"
    }
}

function Get-SourceFingerprint {
    $files = @(
        Get-ChildItem (Join-Path $projectRoot 'lib') -File -Recurse
        Get-ChildItem (Join-Path $projectRoot 'assets') -File -Recurse
        Get-ChildItem (Join-Path $projectRoot 'android/app/src/main') -File -Recurse
        Get-Item $pubspecPath
        Get-Item (Join-Path $projectRoot 'pubspec.lock')
        Get-Item (Join-Path $projectRoot 'android/app/build.gradle.kts')
        Get-Item (Join-Path $projectRoot 'android/build.gradle.kts')
        Get-Item (Join-Path $projectRoot 'android/settings.gradle.kts')
    )
    $entries = foreach ($file in ($files | Sort-Object FullName)) {
        '{0}:{1}' -f $file.FullName.Substring($projectRoot.Length), (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes(($entries -join "`n"))
        return [System.BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '')
    } finally {
        $sha.Dispose()
    }
}

Push-Location $projectRoot
try {
    if (Test-Path -LiteralPath $latestApk) {
        Remove-Item -LiteralPath $latestApk -Force
    }

    Invoke-Flutter @('clean')

    # Flutter resolves Android dependencies before it tries to create Windows
    # desktop plugin symlinks. The latter can fail when Developer Mode is off.
    $previousErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $pubLines = @(& flutter pub get 2>&1)
        $pubExitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }
    if ($pubExitCode -eq 0) { Write-Host 'Dependencies ready.' }
    if ($pubExitCode -ne 0) {
        $symlinkError = ($pubLines | Out-String) -match 'Building with plugins requires symlink support'
        $dependenciesReady = (Test-Path '.dart_tool/package_config.json') -and (Test-Path '.flutter-plugins-dependencies')
        if (-not ($symlinkError -and $dependenciesReady)) {
            throw "flutter pub get failed with exit code $pubExitCode"
        }
        Write-Warning 'Windows desktop plugin symlinks are unavailable; Android dependencies were resolved.'
    }

    $pubspec = [System.IO.File]::ReadAllText($pubspecPath)
    $versionMatch = [regex]::Match($pubspec, '(?m)^version:[ \t]*(\d+)\.(\d+)\.(\d+)\+(\d+)[ \t]*(?=\r?$)')
    if (-not $versionMatch.Success) {
        throw 'Expected pubspec.yaml version in major.minor.patch+build format.'
    }
    $newVersion = '{0}.{1}.{2}+{3}' -f $versionMatch.Groups[1].Value, $versionMatch.Groups[2].Value, ([int]$versionMatch.Groups[3].Value + 1), ([int]$versionMatch.Groups[4].Value + 1)
    $updatedPubspec = $pubspec.Remove($versionMatch.Index, $versionMatch.Length).Insert($versionMatch.Index, "version: $newVersion")
    [System.IO.File]::WriteAllText($pubspecPath, $updatedPubspec, [System.Text.UTF8Encoding]::new($false))

    $sourceBefore = Get-SourceFingerprint
    $buildStarted = [DateTime]::UtcNow
    Invoke-Flutter @('build', 'apk', '--release', '--no-pub')
    if (-not (Test-Path -LiteralPath $apkOutput)) {
        throw "Build completed without $apkOutput"
    }
    if ((Get-Item -LiteralPath $apkOutput).LastWriteTimeUtc -lt $buildStarted) {
        throw 'The APK is older than this build.'
    }
    if ((Get-SourceFingerprint) -ne $sourceBefore) {
        throw 'Source files changed during the build. Run build_apk.ps1 again.'
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($apkOutput)
    try {
        $packagedFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($entry in $archive.Entries) { [void] $packagedFiles.Add($entry.FullName) }
        if (-not $packagedFiles.Contains('lib/arm64-v8a/libapp.so')) {
            throw 'The APK is missing compiled Flutter application code.'
        }
        foreach ($asset in (Get-ChildItem (Join-Path $projectRoot 'assets') -File -Recurse)) {
            $relative = $asset.FullName.Substring($projectRoot.Length + 1).Replace('\', '/')
            $encodedRelative = (($relative -split '/') | ForEach-Object { [System.Uri]::EscapeDataString($_) }) -join '/'
            if (-not $packagedFiles.Contains("assets/flutter_assets/$encodedRelative")) {
                throw "The APK is missing $relative. Add its folder to pubspec.yaml assets."
            }
        }
    } finally {
        $archive.Dispose()
    }

    $sdkSetting = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $projectRoot 'android/local.properties')), '(?m)^sdk\.dir=(.+)$')
    if (-not $sdkSetting.Success) { throw 'Android SDK path is missing from android/local.properties.' }
    $sdkRoot = $sdkSetting.Groups[1].Value.Trim().Replace('\\', '\')
    $aapt = Get-ChildItem (Join-Path $sdkRoot 'build-tools') -Filter aapt.exe -File -Recurse | Sort-Object FullName -Descending | Select-Object -First 1
    if (-not $aapt) { throw 'Android aapt.exe was not found for APK verification.' }
    $badging = (& $aapt.FullName dump badging $apkOutput) -join "`n"
    if ($LASTEXITCODE -ne 0 -or $badging -notmatch "versionName='$([regex]::Escape(($newVersion -split '\+')[0]))'" -or $badging -notmatch "versionCode='$([regex]::Escape(($newVersion -split '\+')[1]))'" -or $badging -notmatch "application-label:'Elemory'") {
        throw 'The APK name or version does not match the current project.'
    }

    $temporaryApk = "$latestApk.tmp"
    Copy-Item -LiteralPath $apkOutput -Destination $temporaryApk -Force
    if ((Get-FileHash -LiteralPath $apkOutput -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $temporaryApk -Algorithm SHA256).Hash) {
        throw 'The copied APK does not match the build output.'
    }
    Move-Item -LiteralPath $temporaryApk -Destination $latestApk -Force
    Write-Host "Ready: $latestApk (Elemory $newVersion)"
} finally {
    Pop-Location
}
