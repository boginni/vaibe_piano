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
# "Open with": a ProgID offered for MusicXML files and one for SoundFonts,
# and the app's own entry, which also lists the plain .xml a MusicXML score
# may be saved as.
$classes = 'HKCU:\Software\Classes'
$progIds = [ordered]@{
    'VaibePiano.Score'     = @{ Name = 'MusicXML score'; Types = @('.mxl', '.musicxml'); Icon = 'score.ico' }
    'VaibePiano.SoundFont' = @{ Name = 'SoundFont'; Types = @('.sf2'); Icon = 'soundfont.ico' }
}
$appKey = "$classes\Applications\vaibe_piano.exe"
$supportedTypes = @('.mxl', '.musicxml', '.xml', '.sf2')

function Remove-OpenWith {
    Remove-Item $appKey -Recurse -Force -ErrorAction SilentlyContinue
    foreach ($progId in $progIds.Keys) {
        Remove-Item "$classes\$progId" -Recurse -Force -ErrorAction SilentlyContinue
        foreach ($type in $progIds[$progId].Types) {
            Remove-ItemProperty "$classes\$type\OpenWithProgids" -Name $progId -ErrorAction SilentlyContinue
            if ((Get-Item "$classes\$type" -ErrorAction SilentlyContinue).GetValue('') -eq $progId) {
                Set-Item "$classes\$type" -Value ''
            }
        }
    }
}

# Explorer redraws the files' icons once told the associations changed.
function Send-AssociationsChanged {
    Add-Type -Namespace VaibePiano -Name Shell -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("shell32.dll")]
public static extern void SHChangeNotify(int eventId, uint flags, System.IntPtr item1, System.IntPtr item2);
'@
    [VaibePiano.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
}

if ($Uninstall) {
    if (Get-Process vaibe_piano -ErrorAction SilentlyContinue) {
        Write-Error "$appName is running; close it first."
    }
    Remove-Item $installDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item $shortcut -Force -ErrorAction SilentlyContinue
    Remove-Item $uninstallKey -Recurse -Force -ErrorAction SilentlyContinue
    Remove-OpenWith
    Send-AssociationsChanged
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
# The scores' and SoundFonts' icons (tool/make_file_icons.py draws them).
Copy-Item (Join-Path $projectDir 'windows\packaging\icons') (Join-Path $staging 'file_icons') -Recurse -Force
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

Remove-OpenWith
$command = "`"$exe`" `"%1`""
foreach ($progId in $progIds.Keys) {
    New-Item "$classes\$progId\shell\open\command" -Force | Out-Null
    Set-Item "$classes\$progId" -Value $progIds[$progId].Name
    Set-Item "$classes\$progId\shell\open\command" -Value $command
    New-Item "$classes\$progId\DefaultIcon" -Force | Out-Null
    Set-Item "$classes\$progId\DefaultIcon" -Value (Join-Path $installDir "file_icons\$($progIds[$progId].Icon)")
    foreach ($type in $progIds[$progId].Types) {
        New-Item "$classes\$type\OpenWithProgids" -Force | Out-Null
        New-ItemProperty "$classes\$type\OpenWithProgids" -Name $progId -Value '' -PropertyType String -Force | Out-Null
        # The default, with its icon, unless another program is already.
        if (-not (Get-Item "$classes\$type").GetValue('')) {
            Set-Item "$classes\$type" -Value $progId
        }
    }
}
New-Item "$appKey\shell\open\command" -Force | Out-Null
Set-Item "$appKey\shell\open\command" -Value $command
New-ItemProperty $appKey -Name FriendlyAppName -Value $appName -PropertyType String -Force | Out-Null
New-Item "$appKey\SupportedTypes" -Force | Out-Null
foreach ($type in $supportedTypes) {
    New-ItemProperty "$appKey\SupportedTypes" -Name $type -Value '' -PropertyType String -Force | Out-Null
}

Send-AssociationsChanged

Write-Host "$appName installed to $installDir"
