# Builds Vaibe Piano and installs it for the current user, with a Start Menu
# shortcut and an entry in Settings > Apps, so it can be removed from there.
# No administrator rights needed. Run it again after changing the code to
# update the installed copy. The Windows counterpart of install.sh.
#
#   .\install.ps1              build and install (or update)
#   .\install.ps1 -Uninstall   remove the app, its shortcut and its entry
#
# If scripts are blocked:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
param([switch]$Uninstall)

$ErrorActionPreference = 'Stop'

$appName = 'Vaibe Piano'
$installDir = Join-Path $env:LOCALAPPDATA "Programs\$appName"
$shortcut = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\$appName.lnk"
$uninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\VaibePiano'
$exe = Join-Path $installDir 'vaibe_piano.exe'
# "Open with": the file types, their icons and the app's own entry
# (feature_open_with, from pubspec.yaml's feature_open_with: section), bundled
# with the app.
$openWith = Join-Path $installDir 'data\flutter_assets\packages\app_assets\assets\open_with\open_with_windows.ps1'

if ($Uninstall) {
    if (Get-Process vaibe_piano -ErrorAction SilentlyContinue) {
        Write-Error "$appName is running; close it first."
    }
    if (Test-Path $openWith) {
        & $openWith unregister
    }
    Remove-Item $installDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item $shortcut -Force -ErrorAction SilentlyContinue
    Remove-Item $uninstallKey -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "$appName uninstalled."
    exit 0
}

$projectDir = $PSScriptRoot

if (Get-Process vaibe_piano -ErrorAction SilentlyContinue) {
    Write-Error "$appName is running; close it first so it can be replaced."
}

Write-Host 'Building...'
Push-Location $projectDir
try {
    flutter build windows --release
    if ($LASTEXITCODE -ne 0) {
        Write-Error "flutter build windows failed ($LASTEXITCODE)."
    }
} finally {
    Pop-Location
}
$bundle = Join-Path $projectDir 'build\windows\x64\runner\Release'

# Copy next to the old install and swap, so a failed copy never leaves a
# half-updated app behind.
$staging = "$installDir.new"
Remove-Item $staging -Recurse -Force -ErrorAction SilentlyContinue
New-Item $staging -ItemType Directory -Force | Out-Null
Copy-Item (Join-Path $bundle '*') $staging -Recurse -Force
# Kept with the app, so Settings > Apps can uninstall it.
Copy-Item $PSCommandPath (Join-Path $staging 'uninstall.ps1') -Force
Remove-Item $installDir -Recurse -Force -ErrorAction SilentlyContinue
Move-Item $staging $installDir

New-Item (Split-Path $shortcut) -ItemType Directory -Force | Out-Null
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut($shortcut)
$link.TargetPath = $exe
$link.WorkingDirectory = $installDir
$link.IconLocation = "$exe,0"
$link.Description = 'A virtual piano with MIDI keyboard support'
$link.Save()

$version = (Select-String -Path (Join-Path $projectDir 'pubspec.yaml') -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value
$size = [int]((Get-ChildItem $installDir -Recurse | Measure-Object Length -Sum).Sum / 1KB)
New-Item $uninstallKey -Force | Out-Null
$entry = @{
    DisplayName     = $appName
    DisplayVersion  = $version
    DisplayIcon     = "$exe,0"
    Publisher       = $appName
    InstallLocation = $installDir
    EstimatedSize   = $size
    NoModify        = 1
    NoRepair        = 1
    UninstallString = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$installDir\uninstall.ps1`" -Uninstall"
}
foreach ($name in $entry.Keys) {
    $type = if ($entry[$name] -is [int]) { 'DWord' } else { 'String' }
    New-ItemProperty $uninstallKey -Name $name -Value $entry[$name] -PropertyType $type -Force | Out-Null
}

& $openWith register $exe

Write-Host "$appName installed to $installDir"
