#!/usr/bin/env bash
# Botanigochi'yi kaldırır. Kayıtlı verin (~/.local/share/botanigochi) silinmez; istersen elle sil.
set -u
kpackagetool6 -t Plasma/Applet -r org.botanigochi.widget
rm -f "$HOME"/.local/bin/botanigochi-*
echo "Kaldırıldı. Veri klasörü duruyor: ~/.local/share/botanigochi"
