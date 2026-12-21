#!/bin/sh
set -e
cd "$(dirname "$0")/.."
qmllint contents/ui/*.qml
sh build.sh
unzip -t releases/io.github.chethan62.MacDock.plasmoid >/dev/null
echo "mac-dock: OK"
