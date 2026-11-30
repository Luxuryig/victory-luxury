# VIctory Luxury installer: detects the graphics card, installs what is needed, builds VIctory Luxury from src\,
# sets up DLSS + frame generation (and the RTX 40 multi frame generation mod on RTX 40 cards), and makes Play.cmd.
# Run it with Install.cmd (double-click). Run as a normal user, not as administrator: it asks for admin
# rights only for the two optional system steps (NVIDIA driver profile, Windows Defender exclusion).
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$root = $PSScriptRoot
$src = Join-Path $root 'src'
$release = Join-Path $src 'target\release'
$tmp = Join-Path $env:TEMP 'victory-luxury'
New-Item -ItemType Directory -Force $tmp | Out-Null

function Step([string]$Text) { Write-Host ''; Write-Host "== $Text" -ForegroundColor Cyan }
function Ask([string]$Question) {
    $a = Read-Host "$Question [Y/n]"
    return ($a -eq '' -or $a -match '^[Yy]')
}
function Get-Url([string]$Url, [string]$To) {
    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        & curl.exe --location --fail --silent --show-error --output $To $Url
        if ($LASTEXITCODE -ne 0) { throw "download failed: $Url" }
    } else { Invoke-WebRequest -Uri $Url -OutFile $To -UseBasicParsing }
}
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    $cargoBin = Join-Path $env:USERPROFILE '.cargo\bin'
    if ((Test-Path $cargoBin) -and ($env:Path -notlike "*$cargoBin*")) { $env:Path = "$cargoBin;$env:Path" }
}
function Run-Elevated([string]$Command) {
    $p = Start-Process powershell -Verb RunAs -PassThru -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', $Command
    $p.WaitForExit()
    return $p.ExitCode
}

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) {
    Write-Host 'Please run Install.cmd normally (not "Run as administrator"). It asks for admin rights itself where needed.' -ForegroundColor Yellow
    Read-Host 'Press Enter to exit'; exit 1
}

# ---------------------------------------------------------------------------------------------------------
Step 'Graphics card'
$gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name })
$gpus | ForEach-Object { Write-Host "  found: $_" }
$nvidia = $gpus | Where-Object { $_ -match 'NVIDIA' } | Select-Object -First 1
$tier = 'other'
if ($nvidia -match 'RTX\s*40\d\d') { $tier = 'rtx40' }
elseif ($nvidia -match 'RTX\s*50\d\d') { $tier = 'rtx50' }
elseif ($nvidia -match 'RTX\s*(20|30)\d\d') { $tier = 'rtx2030' }
switch ($tier) {
    'rtx40' { Write-Host "  RTX 40 series: DLSS, DLSS frame generation, and the multi frame generation mod (4X)." -ForegroundColor Green }
    'rtx50' { Write-Host "  RTX 50 series: DLSS and native multi frame generation (4X), no mod needed." -ForegroundColor Green }
    'rtx2030' { Write-Host "  RTX 20/30 series: DLSS, and DLSS frame generation (4X) through the MFG Unlock add-on (experimental), with AMD FSR 3 as the fallback." -ForegroundColor Yellow }
    default { Write-Host "  No NVIDIA RTX card found: no DLSS; AMD FSR 3 frame generation (2X) with the Series S profile." -ForegroundColor Yellow }
}

# ---------------------------------------------------------------------------------------------------------
Step 'Build tools (Rust and Visual Studio C++ Build Tools)'
Refresh-Path
$haveWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$haveVc = (Test-Path $vswhere) -and [bool](& $vswhere -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath)
if (-not $haveVc) {
    if (-not $haveWinget) { throw 'Visual Studio Build Tools with "Desktop development with C++" are needed: install them from https://visualstudio.microsoft.com/visual-cpp-build-tools/ and run Install.cmd again.' }
    Write-Host '  Installing Visual Studio 2022 Build Tools with the C++ workload (a few GB, takes a while; accept the admin prompt) ...'
    winget install -e --id Microsoft.VisualStudio.2022.BuildTools --accept-package-agreements --accept-source-agreements --override '--quiet --wait --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended'
} else { Write-Host '  C++ build tools: already installed' }
if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    if (-not $haveWinget) { throw 'Rust is needed: install it from https://rustup.rs and run Install.cmd again.' }
    Write-Host '  Installing Rust (rustup) ...'
    winget install -e --id Rustlang.Rustup --accept-package-agreements --accept-source-agreements
    Refresh-Path
    if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) { throw 'Rust was installed but cargo is not found yet: close this window and run Install.cmd again.' }
} else { Write-Host '  Rust: already installed' }

# ---------------------------------------------------------------------------------------------------------
Step 'Building VIctory Luxury (10-30 minutes the first time)'
Push-Location $src
try {
    cargo build --release --locked -p victory
    if ($LASTEXITCODE -ne 0) { throw 'the build failed (see the messages above)' }
} finally { Pop-Location }
if (-not (Test-Path (Join-Path $release 'victory.exe'))) { throw "no $release\victory.exe after the build" }
Write-Host '  built: src\target\release\victory.exe' -ForegroundColor Green

# ---------------------------------------------------------------------------------------------------------
# Frame generation in the F1 menu, by card: 4X DLSS on RTX 40 (with the mod) and RTX 50,
# 2X AMD FSR 3 on RTX 20/30 and other cards (DLSS frame generation needs an RTX 40 or newer).
$framegen = '4'; $fgType = 'dlss'
if ($tier -eq 'rtx2030') { $fgType = 'auto' }
if ($tier -eq 'other') { $framegen = '2'; $fgType = 'fsr' }
if ($tier -ne 'other') {
    Step 'NVIDIA DLSS files (from NVIDIA''s GitHub, about 70 MB)'
    & (Join-Path $src 'scripts\get-nvidia-sdks.ps1')
}
if ($fgType -ne 'dlss') {
    Step 'AMD FSR 3 frame generation files (from AMD''s GitHub, about 30 MB)'
    & (Join-Path $src 'scripts\get-amd-fsr.ps1')
}

if ($tier -eq 'rtx2030') {
    Step 'RTX 20/30 frame generation: ReShade + MFG Unlock (github.com/mavismmg/MFGAdaUnlock-RenoDx, experimental)'
    # MFG Unlock is a ReShade add-on: it lets NVIDIA's DLSS frame generation run on RTX 20/30 (NVIDIA ships it
    # for RTX 40/50 only). ReShade (with add-on support, from reshade.me) loads it, as dxgi.dll beside victory.exe.
    $page = (Invoke-WebRequest -Uri 'https://reshade.me/' -UseBasicParsing).Content
    $rsName = [regex]::Match($page, 'downloads/(ReShade_Setup_[0-9.]+_Addon\.exe)').Groups[1].Value
    if (-not $rsName) { throw 'could not find the ReShade (add-on support) download on reshade.me' }
    $rsSetup = Join-Path $tmp $rsName
    Get-Url "https://reshade.me/downloads/$rsName" $rsSetup
    $rsSig = Get-AuthenticodeSignature $rsSetup
    if ($rsSig.Status -ne 'Valid' -or $rsSig.SignerCertificate.Subject -notmatch 'CN=ReShade') { throw "$rsName is not signed by ReShade" }
    $rsDir = Join-Path $tmp 'reshade'
    New-Item -ItemType Directory -Force $rsDir | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $rsSetup -C $rsDir ReShade64.dll
    if (-not (Test-Path (Join-Path $rsDir 'ReShade64.dll'))) { throw 'could not unpack ReShade64.dll' }
    Copy-Item (Join-Path $rsDir 'ReShade64.dll') (Join-Path $release 'dxgi.dll') -Force
    # The add-on must load before VIctory Luxury starts Streamline on these cards: early loading on.
    Set-Content -Path (Join-Path $release 'ReShade.ini') -Encoding ASCII -Value "[ADDON]`r`nLoadFromDllMain=1`r`n"
    Get-Url 'https://github.com/mavismmg/MFGAdaUnlock-RenoDx/releases/latest/download/renodx-mfgunlock.addon64' (Join-Path $release 'renodx-mfgunlock.addon64')
    Write-Host "  installed beside victory.exe: dxgi.dll ($rsName), ReShade.ini, renodx-mfgunlock.addon64" -ForegroundColor Green
    Write-Host '  Experimental on RTX 20/30. If frame generation does not come on, set F1 > FRAME GEN TYPE to FSR 3.' -ForegroundColor Yellow
}

if ($tier -eq 'rtx40') {
    Step 'RTX 40 multi frame generation mod (github.com/danzig666/RTX40MFG-minimal)'
    $zip = Join-Path $tmp 'RTX40MFG-minimal-v0.6.zip'
    Get-Url 'https://github.com/danzig666/RTX40MFG-minimal/releases/download/v0.6/RTX40MFG-minimal-v0.6.zip' $zip
    $mod = Join-Path $tmp 'mfg'
    Remove-Item $mod -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive $zip -DestinationPath $mod -Force
    $asi = Get-ChildItem $mod -Recurse -Filter 'RTX40MFG.asi' | Select-Object -First 1
    $ini = Get-ChildItem $mod -Recurse -Filter 'RTX40MFG.ini' | Select-Object -First 1
    $ual = Get-ChildItem $mod -Recurse -Filter 'version.dll' | Select-Object -First 1
    if (-not ($asi -and $ini -and $ual)) { throw 'the mod zip is missing RTX40MFG.asi, RTX40MFG.ini or version.dll' }
    Copy-Item $asi.FullName, $ini.FullName $release -Force
    # The ASI loader goes in as winmm.dll: victory.exe loads winmm.dll, not version.dll.
    Copy-Item $ual.FullName (Join-Path $release 'winmm.dll') -Force
    Write-Host '  installed beside victory.exe: RTX40MFG.asi, RTX40MFG.ini, winmm.dll (Ultimate ASI Loader)'

    Write-Host '  The mod needs NVIDIA''s DLSS frame generation file version 310.9.1 (from Streamline SDK 2.14.1) ...'
    $old = Join-Path $tmp 'sl2141'
    & (Join-Path $src 'scripts\get-nvidia-sdks.ps1') -StreamlineTag 'v2.14.1' -To $old
    $new = Join-Path $old 'Streamline\bin\x64\nvngx_dlssg.dll'
    $ver = (Get-Item $new).VersionInfo
    if (-not ($ver.FileMajorPart -eq 310 -and $ver.FileMinorPart -eq 9 -and $ver.FileBuildPart -eq 1)) { throw "expected nvngx_dlssg.dll 310.9.1, got $($ver.FileVersion)" }
    $sig = Get-AuthenticodeSignature $new
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'NVIDIA') { throw 'nvngx_dlssg.dll 310.9.1 is not signed by NVIDIA' }
    $bin = Join-Path $src 'nvidia-sdk\Streamline\bin\x64'
    $cur = Join-Path $bin 'nvngx_dlssg.dll'
    if (-not (Test-Path "$cur.original")) { Copy-Item $cur "$cur.original" -Force }
    Copy-Item $new $cur -Force
    Write-Host '  nvngx_dlssg.dll is now 310.9.1 (the original is kept as nvngx_dlssg.dll.original)' -ForegroundColor Green
}

# ---------------------------------------------------------------------------------------------------------
Step 'Settings (the F1 menu in game changes them later)'
$settings = Get-Content (Join-Path $root 'config\victory-settings.txt')
$settings = $settings | ForEach-Object { if ($_ -like 'VICTORY_MENU_FRAMEGEN=*') { "VICTORY_MENU_FRAMEGEN=$framegen" } elseif ($_ -like 'VICTORY_MENU_FG_TYPE=*') { "VICTORY_MENU_FG_TYPE=$fgType" } else { $_ } }
if ($tier -eq 'other') {
    $settings = $settings | Where-Object { $_ -notmatch '^VICTORY_(MENU_DLSS|DLSS_MODE|DLSS_PRESET)=' }
}
Set-Content -Path (Join-Path $src 'victory-settings.txt') -Value $settings -Encoding ASCII
Write-Host "  Xbox Series S profile, 540p, DLSS performance (model L), frame generation ${framegen}X ($fgType)"

# ---------------------------------------------------------------------------------------------------------
if ($nvidia -and (Ask 'Add the low-latency NVIDIA driver profile for victory.exe (Resizable BAR on, unlimited shader cache, max performance, NVIDIA Smooth Motion off)? Needs admin')) {
    $npiZip = Join-Path $tmp 'nvidiaProfileInspector.zip'
    Get-Url 'https://github.com/Orbmu2k/nvidiaProfileInspector/releases/latest/download/nvidiaProfileInspector.zip' $npiZip
    $npi = Join-Path $root 'tools\nvidiaProfileInspector'
    Expand-Archive $npiZip -DestinationPath $npi -Force
    $exe = Join-Path $npi 'nvidiaProfileInspector.exe'
    $nip = Join-Path $root 'config\victory-lowlag.nip'
    $p = Start-Process $exe -Verb RunAs -PassThru -ArgumentList '-silentImport', "`"$nip`""
    $p.WaitForExit()
    Write-Host '  NVIDIA profile imported (undo: delete the "VIctory Fork Smooth Motion" profile in tools\nvidiaProfileInspector)'
}

# ---------------------------------------------------------------------------------------------------------
Step 'Your game folder'
$game = ''
while (-not $game) {
    $gameDir = (Read-Host 'Full path of your game folder, the one with game_scarlett_master.exe in it (you can drag the folder into this window)').Trim('"', ' ').TrimEnd([char]92)
    $try = Join-Path $gameDir 'game_scarlett_master.exe'
    if ($gameDir -and (Test-Path $try)) { $game = $try }
    else { Write-Host "  no game_scarlett_master.exe in '$gameDir', try again" -ForegroundColor Yellow }
}
Write-Host "  game: $game" -ForegroundColor Green

if (Ask 'Exclude the game folder and VIctory Luxury''s shader cache from Windows Defender live scanning (fewer hitches while the game streams)? Needs admin') {
    $cache = Join-Path $env:LOCALAPPDATA 'victory\cache'
    New-Item -ItemType Directory -Force $cache | Out-Null
    $code = Run-Elevated "Add-MpPreference -ExclusionPath '$($gameDir -replace "'", "''")','$($cache -replace "'", "''")'"
    Write-Host "  done (exit $code). Undo as admin: Remove-MpPreference -ExclusionPath '$gameDir','$cache'"
}

# ---------------------------------------------------------------------------------------------------------
Step 'Play.cmd'
$play = @"
@echo off
rem Starts VIctory Luxury. F1 in game opens the settings menu.
cd /d "%~dp0src"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0src\scripts\play-nvidia.ps1" -Exe "$game"
"@
Set-Content -Path (Join-Path $root 'Play.cmd') -Value $play -Encoding ASCII
Write-Host '  made Play.cmd: double-click it to play.' -ForegroundColor Green
Write-Host ''
Write-Host 'VIctory Luxury is installed. The first start takes longer: shaders are built the first time each one is seen, so the first minutes stutter more.'
Read-Host 'Press Enter to close'
