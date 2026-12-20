#!/bin/sh
set -e
cd "$(dirname "$0")"
ID=io.github.chethan62.MacDock
if kpackagetool6 -t Plasma/Applet -s "$ID" >/dev/null 2>&1; then
    kpackagetool6 -t Plasma/Applet -u .
    echo "Updated.  systemctl --user restart plasma-plasmashell"
else
    kpackagetool6 -t Plasma/Applet -i .
    echo "Installed. Add via right-click panel > Add Widgets > Magic Dock."
fi
