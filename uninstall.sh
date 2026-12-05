#!/usr/bin/env bash
# Removes Botaniagent. Your saved data (~/.local/share/botaniagent) is kept; delete it by hand if you want.
set -u
kpackagetool6 -t Plasma/Applet -r org.botaniagent.widget
rm -f "$HOME"/.local/bin/botaniagent-*
echo "Removed. Your data folder is still there: ~/.local/share/botaniagent"
