# Adds "Expresso" to the Windows Start menu, using your own logo (assets\icon.ico) when it exists,
# then the ExpressVPN icon, then a generic Windows icon.
# Run it once from the Expresso folder:
#   powershell -ExecutionPolicy Bypass -File .\install-windows.ps1
# Add -Desktop to also create a desktop shortcut.
param([switch]$Desktop)
$ErrorActionPreference = "Stop"

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$launch = Join-Path $dir "launch.py"
if (-not (Test-Path $launch)) { throw "launch.py not found next to this script." }

# 1) Python (prefer the py launcher; the plain "python" alias can be the Microsoft Store stub)
$py = Get-Command py -ErrorAction SilentlyContinue
if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
if (-not $py) { throw "Python not found. Install Python 3.9+ from python.org and tick 'Add to PATH'." }

# 2) Icon: your own logo first (Windows shortcuts need .ico), then ExpressVPN, then generic
$icon = $null
foreach ($rel in @("assets\icon.ico", "icon.ico", "docs\icon.ico")) {
    $candidate = Join-Path $dir $rel
    if (Test-Path $candidate) { $icon = "$candidate,0"; break }
}
if (-not $icon) {
    foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if (-not $base) { continue }
        $candidate = Join-Path $base "ExpressVPN\expressvpn-client.exe"
        if (Test-Path $candidate) { $icon = "$candidate,0"; break }
    }
}
if (-not $icon) {
    $icon = "$env:SystemRoot\System32\shell32.dll,13"
    Write-Host "No icon found, using a generic icon."
}

# 3) Shortcut(s)
function New-ExpressoShortcut($path) {
    $shell = New-Object -ComObject WScript.Shell
    $lnk = $shell.CreateShortcut($path)
    $lnk.TargetPath = $py.Source
    $lnk.Arguments = '"' + $launch + '"'
    $lnk.WorkingDirectory = $dir
    $lnk.IconLocation = $icon
    $lnk.Description = "Connect ExpressVPN to the first working server"
    $lnk.Save()
    Write-Host "Installed: $path"
}

New-ExpressoShortcut (Join-Path ([Environment]::GetFolderPath("Programs")) "Expresso.lnk")
if ($Desktop) {
    New-ExpressoShortcut (Join-Path ([Environment]::GetFolderPath("Desktop")) "Expresso.lnk")
}
Write-Host "Icon:      $icon"
Write-Host "Target:    $($py.Source) `"$launch`""
