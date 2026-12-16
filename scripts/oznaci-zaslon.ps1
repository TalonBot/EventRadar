# Zajame zaslon izbranega Android emulatorja in ga odpre v ShareX urejevalniku.
param([string]$Device)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$sdkRoot = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$adb = Join-Path $sdkRoot 'platform-tools\adb.exe'
$sharexCandidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\ShareX\ShareX.exe'),
    (Join-Path $env:ProgramFiles 'ShareX\ShareX.exe')
)
$sharex = $sharexCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not (Test-Path -LiteralPath $adb)) { throw 'Android SDK ni najden. Namesti platform-tools.' }
if (-not $sharex) { throw 'ShareX ni najden. Namesti ShareX in ponovi zajem.' }

if (-not $Device) {
    $deviceLines = & $adb devices
    if ($LASTEXITCODE -ne 0) { throw 'ADB ni uspel prebrati naprav.' }
    $devices = @($deviceLines | Where-Object { $_ -match '^emulator-\d+\s+device$' } | ForEach-Object { ($_ -split '\s+')[0] })
    if ($devices.Count -ne 1) { throw 'Zaženi en emulator ali podaj -Device emulator-5554.' }
    $Device = $devices[0]
}

$captureDir = Join-Path $projectRoot '.local-review'
New-Item -ItemType Directory -Force -Path $captureDir | Out-Null
$captureName = 'eventradar-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.png'
$capture = Join-Path $captureDir $captureName
$remoteCapture = '/sdcard/' + $captureName
& $adb -s $Device shell screencap -p $remoteCapture
if ($LASTEXITCODE -ne 0) { throw 'Zajem zaslona ni uspel.' }
$pulled = $false
for ($attempt = 1; $attempt -le 3; $attempt++) {
    $pullOutput = & $adb -s $Device pull $remoteCapture $capture 2>&1
    if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $capture) -and (Get-Item -LiteralPath $capture).Length -gt 0) {
        $pulled = $true
        break
    }
    if ($attempt -lt 3) { Start-Sleep -Milliseconds 500 }
}
if (-not $pulled) { throw "Prenos posnetka ni uspel po treh poskusih: $pullOutput" }
& $adb -s $Device shell rm $remoteCapture
Write-Output "Posnetek: $capture"
# Odpremo samo lokalni urejevalnik; ne izvajamo nalaganja na splet.
Start-Process -FilePath $sharex -ArgumentList @('-ImageEditor', ('"' + $capture + '"'))
