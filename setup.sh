#!/usr/bin/env bash
# Gera a pasta android/ (só na primeira vez) e baixa as dependências.
# Uso (Linux/macOS, dentro da pasta do projeto):  ./setup.sh
set -euo pipefail

if [ ! -d android ]; then
  flutter create --platforms=android --org br.pessoal --project-name rdr2_checklist .
  sed -i.bak 's/android:label="rdr2_checklist"/android:label="RDR2 100%"/' android/app/src/main/AndroidManifest.xml
  rm -f android/app/src/main/AndroidManifest.xml.bak
fi

flutter pub get
echo
echo "Pronto. Conecte o celular (depuração USB ativa) e rode:  flutter run --release"
echo "Ou gere o APK com:  flutter build apk --release"
