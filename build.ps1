$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

$env:PYTHONUTF8 = "1"
$VenvPython = Join-Path $ProjectRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $VenvPython)) {
    throw "Sanal ortam bulunamadi: $VenvPython"
}

Write-Host "[1/5] Uygulama simgesi uretiliyor..." -ForegroundColor Cyan
& $VenvPython (Join-Path $ProjectRoot "generate_icon.py")
if ($LASTEXITCODE -ne 0) { throw "Simge uretimi basarisiz." }

Write-Host "[2/5] setup.iss UTF-8 BOM formatina aliniyor..." -ForegroundColor Cyan
$IssPath = Join-Path $ProjectRoot "setup.iss"
$IssContent = [System.IO.File]::ReadAllText($IssPath, [System.Text.Encoding]::UTF8)
[System.IO.File]::WriteAllText($IssPath, $IssContent, [System.Text.UTF8Encoding]::new($true))

Write-Host "[3/5] PyInstaller ile YesilAdim.exe derleniyor..." -ForegroundColor Cyan
$WorkPath = Join-Path $env:TEMP "yesiladim_pyinstaller_build"
$SpecPath = Join-Path $env:TEMP "yesiladim_pyinstaller_spec"
if (Test-Path $WorkPath) { Remove-Item $WorkPath -Recurse -Force }
if (Test-Path $SpecPath) { Remove-Item $SpecPath -Recurse -Force }

$HtmlData = "$(Join-Path $ProjectRoot '4_mobil_uygulama.html');."
$PngData = "$(Join-Path $ProjectRoot '1_sistem_semasi.png');."
$IconData = "$(Join-Path $ProjectRoot 'assets\icon.ico');assets"

& $VenvPython -m PyInstaller `
    --noconfirm `
    --clean `
    --onefile `
    --windowed `
    --name "YesilAdim" `
    --icon (Join-Path $ProjectRoot "assets\icon.ico") `
    --workpath $WorkPath `
    --specpath $SpecPath `
    --distpath (Join-Path $ProjectRoot "dist") `
    --add-data $HtmlData `
    --add-data $PngData `
    --add-data $IconData `
    --collect-all webview `
    --collect-all clr_loader `
    --collect-all pythonnet `
    --hidden-import clr `
    (Join-Path $ProjectRoot "app.py")

if ($LASTEXITCODE -ne 0) { throw "PyInstaller derlemesi basarisiz." }

$ExePath = Join-Path $ProjectRoot "dist\YesilAdim.exe"
if (-not (Test-Path $ExePath)) {
    throw "YesilAdim.exe olusturulamadi."
}

Write-Host "[4/5] YesilAdim.exe smoke test calistiriliyor..." -ForegroundColor Cyan
$SmokeFile = Join-Path $env:TEMP "yesiladim_smoke_result.txt"
if (Test-Path $SmokeFile) { Remove-Item $SmokeFile -Force }
$proc = Start-Process -FilePath $ExePath -ArgumentList @("--smoke-test", $SmokeFile) -Wait -PassThru
if ($proc.ExitCode -ne 0) {
    throw "Smoke test basarisiz oldu (ExitCode=$($proc.ExitCode))."
}
if (-not (Test-Path $SmokeFile)) {
    throw "Smoke test cikti dosyasi olusturulmadi."
}
$SmokeText = (Get-Content $SmokeFile -Raw).Trim()
if ($SmokeText -ne "SMOKE_TEST_OK") {
    throw "Beklenmeyen smoke test sonucu: $SmokeText"
}
Remove-Item $SmokeFile -Force
Write-Host "Smoke test basarili: $SmokeText" -ForegroundColor Green

Write-Host "[5/5] Inno Setup ile kurulum dosyasi derleniyor..." -ForegroundColor Cyan
$IsccCandidates = @(
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
)
$IsccExe = $IsccCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $IsccExe) {
    throw "ISCC.exe (Inno Setup 6) bulunamadi."
}

& $IsccExe $IssPath
if ($LASTEXITCODE -ne 0) { throw "Inno Setup derlemesi basarisiz." }

$SetupExe = Join-Path $ProjectRoot "installer\YesilAdim_Setup_v1.0.0.exe"
if (-not (Test-Path $SetupExe)) {
    throw "Kurulum dosyasi olusturulamadi: $SetupExe"
}

Write-Host "Derleme tamamlandi!" -ForegroundColor Green
Write-Host "EXE   : $ExePath"
Write-Host "Setup : $SetupExe"
