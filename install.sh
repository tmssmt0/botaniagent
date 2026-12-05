#!/usr/bin/env bash
# Installs Botaniagent. No sudo needed; it only writes inside your home folder.
set -euo pipefail
cd "$(dirname "$0")"
ID=org.botaniagent.widget
for k in claude python3 kpackagetool6; do
  command -v "$k" >/dev/null || { echo "Missing: $k (see the requirements in the README)"; exit 1; }
done
[ -x /usr/lib/qt6/bin/qml ] || echo "Warning: /usr/lib/qt6/bin/qml not found; the approval window may not work."
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/botaniagent"
install -m 755 bin/* "$HOME/.local/bin/"
install -m 644 share/onay.qml "$HOME/.local/share/botaniagent/onay.qml"
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q "$ID"; then
  kpackagetool6 -t Plasma/Applet -u plasmoid
else
  kpackagetool6 -t Plasma/Applet -i plasmoid
fi
echo "Done. Right-click the desktop → Add Widgets → Botaniagent."
echo "Before first use, run 'claude' once in a terminal and sign in."
