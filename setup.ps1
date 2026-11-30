# Gera a pasta android/ (só na primeira vez) e baixa as dependências.
# Uso (PowerShell, dentro da pasta do projeto):  .\setup.ps1
$ErrorActionPreference = "Stop"

if (-not (Test-Path "android")) {
    flutter create --platforms=android --org br.pessoal --project-name rdr2_checklist .
    $manifest = "android/app/src/main/AndroidManifest.xml"
    (Get-Content $manifest) -replace 'android:label="rdr2_checklist"', 'android:label="RDR2 100%"' |
        Set-Content $manifest -Encoding UTF8
}

flutter pub get
Write-Host ""
Write-Host "Pronto. Conecte o celular (depuracao USB ativa) e rode:  flutter run --release"
Write-Host "Ou gere o APK com:  flutter build apk --release"
