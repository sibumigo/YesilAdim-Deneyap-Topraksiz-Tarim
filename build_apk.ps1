$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

$VenvPython = Join-Path $ProjectRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $VenvPython)) {
    throw "Python sanal ortam bulunamadi: $VenvPython"
}

$JdkDir = Get-ChildItem "C:\Program Files\Microsoft" -Directory -Filter "jdk-17*" -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
if (-not $JdkDir) {
    throw "OpenJDK 17 bulunamadi (C:\Program Files\Microsoft\jdk-17*)."
}
$env:JAVA_HOME = $JdkDir.FullName
$env:PATH = "$($JdkDir.FullName)\bin;$env:PATH"

$SdkRoot = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$AndroidJar = Join-Path $SdkRoot "platforms\android-34\android.jar"
$BuildTools = Join-Path $SdkRoot "build-tools\34.0.0"
$Aapt2 = Join-Path $BuildTools "aapt2.exe"
$D8 = Join-Path $BuildTools "d8.bat"
$ZipAlign = Join-Path $BuildTools "zipalign.exe"
$ApkSigner = Join-Path $BuildTools "apksigner.bat"

foreach ($tool in @($AndroidJar, $Aapt2, $D8, $ZipAlign, $ApkSigner)) {
    if (-not (Test-Path $tool)) {
        throw "Gerekli Android SDK araci bulunamadi: $tool"
    }
}

Write-Host "[1/6] Android launcher simgeleri uretiliyor..." -ForegroundColor Cyan
& $VenvPython (Join-Path $ProjectRoot "android\generate_android_icons.py")
if ($LASTEXITCODE -ne 0) { throw "Android simgeleri uretilemedi." }

Write-Host "[2/6] Derleme dosyalari ASCII gecici klasore hazirlaniyor..." -ForegroundColor Cyan
$BuildDir = Join-Path $env:TEMP "yesiladim_apk_build"
if (Test-Path $BuildDir) { Remove-Item $BuildDir -Recurse -Force }
New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null

$StageRes = Join-Path $BuildDir "res"
$StageSrc = Join-Path $BuildDir "src"
$StageAssets = Join-Path $BuildDir "assets"
$CompiledRes = Join-Path $BuildDir "compiled_res"
$GenDir = Join-Path $BuildDir "gen"
$ClassesDir = Join-Path $BuildDir "classes"
$DexDir = Join-Path $BuildDir "dex"

New-Item -ItemType Directory -Path $CompiledRes, $GenDir, $ClassesDir, $DexDir, $StageAssets -Force | Out-Null
Copy-Item -Path (Join-Path $ProjectRoot "android\res") -Destination $StageRes -Recurse -Force
Copy-Item -Path (Join-Path $ProjectRoot "android\src") -Destination $StageSrc -Recurse -Force
Copy-Item -Path (Join-Path $ProjectRoot "android\AndroidManifest.xml") -Destination (Join-Path $BuildDir "AndroidManifest.xml") -Force
Copy-Item -Path (Join-Path $ProjectRoot "4_mobil_uygulama.html") -Destination (Join-Path $StageAssets "4_mobil_uygulama.html") -Force
Copy-Item -Path (Join-Path $ProjectRoot "1_sistem_semasi.png") -Destination (Join-Path $StageAssets "1_sistem_semasi.png") -Force

Write-Host "[3/6] aapt2 ile kaynaklar ve manifest derleniyor..." -ForegroundColor Cyan
$ResZip = Join-Path $BuildDir "compiled_res.zip"
& $Aapt2 compile --dir $StageRes -o $ResZip
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile basarisiz." }

$UnalignedApk = Join-Path $BuildDir "unaligned.apk"
& $Aapt2 link `
    -I $AndroidJar `
    --manifest (Join-Path $BuildDir "AndroidManifest.xml") `
    -A $StageAssets `
    --java $GenDir `
    -o $UnalignedApk `
    $ResZip
if ($LASTEXITCODE -ne 0) { throw "aapt2 link basarisiz." }

Write-Host "[4/6] Java ve DEX derleniyor..." -ForegroundColor Cyan
$JavaFiles = Get-ChildItem -Path $StageSrc, $GenDir -Recurse -Filter "*.java" | Select-Object -ExpandProperty FullName
& javac -source 8 -target 8 -encoding UTF-8 -classpath $AndroidJar -d $ClassesDir $JavaFiles
if ($LASTEXITCODE -ne 0) { throw "javac derlemesi basarisiz." }

$ClassFiles = Get-ChildItem -Path $ClassesDir -Recurse -Filter "*.class" | Select-Object -ExpandProperty FullName
& $D8 --min-api 24 --lib $AndroidJar --output $DexDir $ClassFiles
if ($LASTEXITCODE -ne 0) { throw "d8 DEX donusumu basarisiz." }

& jar uf $UnalignedApk -C $DexDir classes.dex
if ($LASTEXITCODE -ne 0) { throw "classes.dex APK icine eklenemedi." }

Write-Host "[5/6] zipalign ve APK imzalama yapiliyor..." -ForegroundColor Cyan
$AlignedApk = Join-Path $BuildDir "aligned.apk"
& $ZipAlign -f -p 4 $UnalignedApk $AlignedApk
if ($LASTEXITCODE -ne 0) { throw "zipalign basarisiz." }

$KeystoreDir = Join-Path $env:USERPROFILE ".android"
if (-not (Test-Path $KeystoreDir)) { New-Item -ItemType Directory -Path $KeystoreDir -Force | Out-Null }
$KeystorePath = Join-Path $KeystoreDir "yesiladim.keystore"
$KeyAlias = "yesiladim"
$StorePass = "yesiladim123"

if (-not (Test-Path $KeystorePath)) {
    & keytool -genkeypair `
        -v `
        -keystore $KeystorePath `
        -alias $KeyAlias `
        -keyalg RSA `
        -keysize 2048 `
        -validity 10000 `
        -storepass $StorePass `
        -keypass $StorePass `
        -dname "CN=YesilAdim, OU=DeneyapTarim, O=YesilAdim, L=Istanbul, C=TR"
    if ($LASTEXITCODE -ne 0) { throw "Keystore olusturulamadi." }
}

$DistDir = Join-Path $ProjectRoot "dist"
if (-not (Test-Path $DistDir)) { New-Item -ItemType Directory -Path $DistDir -Force | Out-Null }
$FinalApk = Join-Path $DistDir "YesilAdim.apk"

& $ApkSigner sign `
    --ks $KeystorePath `
    --ks-key-alias $KeyAlias `
    --ks-pass "pass:$StorePass" `
    --key-pass "pass:$StorePass" `
    --v1-signing-enabled true `
    --v2-signing-enabled true `
    --v3-signing-enabled true `
    --out $FinalApk `
    $AlignedApk
if ($LASTEXITCODE -ne 0) { throw "apksigner imzalama basarisiz." }

Write-Host "[6/6] APK dogrulaniyor..." -ForegroundColor Cyan
& $ApkSigner verify --verbose --print-certs $FinalApk
if ($LASTEXITCODE -ne 0) { throw "apksigner verify basarisiz." }

& $Aapt2 dump badging $FinalApk | Select-Object -First 20
if ($LASTEXITCODE -ne 0) { throw "aapt2 dump badging basarisiz." }

Write-Host "APK basariyla olusturuldu: $FinalApk" -ForegroundColor Green
