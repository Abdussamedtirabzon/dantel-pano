#!/bin/sh
# Gölgelendiricileri derler ve dantel-pano.plasmoid paketini üretir
cd "$(dirname "$0")" || exit 1
QSB=${QSB:-/usr/lib64/qt6/bin/qsb}
for s in vert frag; do "$QSB" --glsl "300 es,140,150" -o package/contents/ui/wave.$s.qsb shaders/wave.$s || exit 1; done
cd package && python3 -m zipfile -c ../dantel-pano.plasmoid metadata.json contents
