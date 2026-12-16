# Vidni Android telefon za uporabniski preizkus.
param([string]$Name = 'EventRadar_Pixel_7_API_36')

$ErrorActionPreference = 'Stop'
$sdkRoot = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$emulator = Join-Path $sdkRoot 'emulator\emulator.exe'
if (-not (Test-Path -LiteralPath $emulator)) { throw 'Android Emulator ni najden.' }
$avds = @(& $emulator -list-avds)
if ($LASTEXITCODE -ne 0 -or $Name -notin $avds) {
    throw "Virtualna naprava '$Name' ni najdena. Preveri Android Studio > Device Manager."
}
$adb = Join-Path $sdkRoot 'platform-tools\adb.exe'
if (Test-Path -LiteralPath $adb) {
    $deviceLines = & $adb devices
    foreach ($line in $deviceLines) {
        if ($line -match '^(emulator-\d+)\s+device$') {
            $serial = $Matches[1]
            if ($Name -in @(& $adb -s $serial emu avd name)) {
                Write-Output "Emulator $Name že deluje ($serial)."
                return
            }
        }
    }
}
Start-Process -FilePath $emulator -ArgumentList @('-avd', $Name, '-no-boot-anim')
