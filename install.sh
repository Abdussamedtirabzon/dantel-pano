#!/bin/sh
cd "$(dirname "$0")" || exit 1
kpackagetool6 --type Plasma/Applet --upgrade package || kpackagetool6 --type Plasma/Applet --install package
systemctl --user restart plasma-plasmashell
