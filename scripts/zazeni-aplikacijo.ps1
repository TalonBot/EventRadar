# Zazene razvojno aplikacijo v vidnem Android emulatorju.
param([string]$Device = 'emulator-5554', [string]$AuthConfig = '')

$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'zazeni-emulator.ps1')
$sdkRoot = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$adb = Join-Path $sdkRoot 'platform-tools\adb.exe'
$deadline = (Get-Date).AddMinutes(3)
do {
    $deviceLines = @(& $adb devices)
    $available = $deviceLines | Where-Object { $_ -match ('^' + [regex]::Escape($Device) + '\s+device$') }
    $booted = if ($available) { (& $adb -s $Device shell getprop sys.boot_completed) -join '' } else { '' }
    if ($booted.Trim() -eq '1') { break }
    if ((Get-Date) -ge $deadline) { throw "Naprava $Device se ni zagnala. Preveri flutter devices." }
    Start-Sleep -Seconds 2
} while ($true)

Push-Location (Join-Path (Split-Path $PSScriptRoot -Parent) 'app')
try {
    $flutterArgs = @('run', '-d', $Device)
    $configPath = if ($AuthConfig) { $AuthConfig } else { Join-Path (Get-Location) 'auth.local.json' }
    if (Test-Path -LiteralPath $configPath) {
        $flutterArgs += ('--dart-define-from-file=' + (Resolve-Path -LiteralPath $configPath).Path)
    } elseif ($AuthConfig) {
        throw 'Datoteka z javno konfiguracijo prijave ni najdena.'
    }
    & flutter @flutterArgs
    if ($LASTEXITCODE -ne 0) { throw 'Zagon aplikacije ni uspel. Preveri izpis zgoraj.' }
} finally {
    Pop-Location
}
