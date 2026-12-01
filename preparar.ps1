$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
# Gera somente a infraestrutura Android que não acompanha este pacote.
$temp = Join-Path ([System.IO.Path]::GetTempPath()) ('estuda_' + [guid]::NewGuid().ToString('N'))
flutter create --platforms=android --org br.com.estuda --project-name estuda_mobile $temp
if ($LASTEXITCODE -ne 0) { throw 'flutter create falhou' }
Copy-Item "$temp/android" . -Recurse
Copy-Item "$temp/.metadata" .
Remove-Item $temp -Recurse -Force
$manifest = 'android/app/src/main/AndroidManifest.xml'
$s = Get-Content $manifest -Raw
$s = $s.Replace('<application', '<uses-permission android:name="android.permission.INTERNET" />' + "`n    " + '<uses-permission android:name="android.permission.CAMERA" />' + "`n    " + '<application')
$s = $s.Replace('android:label="estuda_mobile"', 'android:label="Estuda+"')
Set-Content $manifest $s -Encoding utf8
# Configuração exclusiva de desenvolvimento: tráfego HTTP do emulador Firebase.
$debug = 'android/app/src/debug/AndroidManifest.xml'
Set-Content $debug '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><application android:usesCleartextTraffic="true" /></manifest>' -Encoding utf8
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get falhou' }
