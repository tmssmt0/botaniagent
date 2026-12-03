#!/usr/bin/env bash
# Botanigochi kurulumu — sudo gerektirmez, sadece kendi ev klasörüne yazar.
set -euo pipefail
cd "$(dirname "$0")"
ID=org.botanigochi.widget
for k in claude python3 kpackagetool6; do
  command -v "$k" >/dev/null || { echo "Eksik: $k (README'deki gereksinimlere bak)"; exit 1; }
done
[ -x /usr/lib/qt6/bin/qml ] || echo "Uyarı: /usr/lib/qt6/bin/qml yok; onay penceresi çalışmayabilir."
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/botanigochi"
install -m 755 bin/* "$HOME/.local/bin/"
install -m 644 share/onay.qml "$HOME/.local/share/botanigochi/onay.qml"
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q "$ID"; then
  kpackagetool6 -t Plasma/Applet -u plasmoid
else
  kpackagetool6 -t Plasma/Applet -i plasmoid
fi
echo "Tamam. Masaüstüne sağ tık → Pano/Widget ekle → Botanigochi."
echo "İlk kullanımdan önce terminalde bir kez 'claude' çalıştırıp giriş yap."
