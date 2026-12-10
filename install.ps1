# SnakeInSpace Probespiel — Windows. Prueft die Umgebung und startet.
# lokal:  liegt SnakeInSpace.exe neben diesem Skript, wird sie direkt gestartet.
# remote: sonst wird das Paket von $BaseUrl geladen, per SHA-256 geprueft und nach %LOCALAPPDATA%\SnakeInSpace entpackt.
$ErrorActionPreference = "Stop"
$BaseUrl = if ($env:SNAKE_BASE_URL) { $env:SNAKE_BASE_URL } else { "https://github.com/RiswanHassen/SnakeInSpace-playtest/releases/download/v0.3.0-playtest" }
$Version = "0.3.0-playtest"
$Pkg = "SnakeInSpace_${Version}_windows_x86_64"
$InstallDir = Join-Path $env:LOCALAPPDATA "SnakeInSpace"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }

function Fail($msg) { Write-Host "Abbruch: $msg" -ForegroundColor Red; exit 1 }

# 1. 64-Bit Windows
if (-not [Environment]::Is64BitOperatingSystem) { Fail "Dieses Paket braucht 64-Bit-Windows." }

# 2. Paket beschaffen
$Exe = Join-Path $Here "SnakeInSpace.exe"
if (-not (Test-Path $Exe)) {
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    $Zip = Join-Path $InstallDir "$Pkg.zip"
    Write-Host "Lade $Pkg.zip von $BaseUrl ..."
    Invoke-WebRequest -Uri "$BaseUrl/$Pkg.zip" -OutFile $Zip
    $Sums = (Invoke-WebRequest -Uri "$BaseUrl/SHA256SUMS.txt").Content
    $Expected = ($Sums -split "`n" | Where-Object { $_ -match "$Pkg\.zip" }) -split "\s+" | Select-Object -First 1
    $Actual = (Get-FileHash -Algorithm SHA256 $Zip).Hash.ToLower()
    if (-not $Expected -or $Actual -ne $Expected.ToLower()) { Fail "Pruefsumme stimmt nicht - Paket beschaedigt oder manipuliert." }
    Expand-Archive -Path $Zip -DestinationPath $InstallDir -Force
    $Exe = Join-Path (Join-Path $InstallDir $Pkg) "SnakeInSpace.exe"
    Write-Host "Entpackt nach $InstallDir\$Pkg"
}

# 3. Vulkan (Godot 4 braucht Vulkan; der Loader kommt mit dem Grafiktreiber)
$Vulkan = Join-Path $env:SystemRoot "System32\vulkan-1.dll"
if (-not (Test-Path $Vulkan)) {
    Write-Host "Kein Vulkan gefunden (vulkan-1.dll fehlt). Bitte den aktuellen Grafiktreiber installieren:" -ForegroundColor Yellow
    Write-Host "  NVIDIA: https://www.nvidia.com/drivers   AMD: https://www.amd.com/support   Intel: https://www.intel.com/content/www/us/en/download-center/home.html"
    Fail "Ohne Vulkan startet das Spiel nicht. Ein Skript darf keinen Grafiktreiber installieren."
}

# 4. Start (SNAKE_NO_START=1: nur pruefen und installieren)
if ($env:SNAKE_NO_START -eq "1") { Write-Host "Bereit: $Exe"; exit 0 }
Write-Host "Starte SnakeInSpace $Version ... (Beenden: ESC auf dem Startbildschirm)"
Start-Process -FilePath $Exe -WorkingDirectory (Split-Path $Exe)
