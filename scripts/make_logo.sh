#!/usr/bin/env bash
# Рисует logo.png (1024x1024) через ImageMagick: радар с лучом, метками и самолётом.
# Использование: scripts/make_logo.sh [out.png]
set -euo pipefail
OUT="${1:-logo.png}"
IM="$(command -v magick || command -v convert || true)"
[ -n "$IM" ] || { echo "ImageMagick не найден"; exit 1; }
PLANE="$(python3 - <<'PY'
pts=[(20,2),(23,10),(23,16),(38,24),(38,28),(23,24),(23,32),(28,36),(28,38),(20,36),(12,38),(12,36),(17,32),(17,24),(2,28),(2,24),(17,16),(17,10)]
print(" ".join("%d,%d"%((x-20)*12,(y-20)*12) for x,y in pts))
PY
)"
TMP="$(mktemp -d)"
# 1. Фон: радиальный градиент + кольца + перекрестие
"$IM" -size 1024x1024 radial-gradient:'#2B78D6-#06142B' \
  -fill none -stroke '#8CC4FF40' -strokewidth 5 \
  -draw "circle 512,512 512,130" -draw "circle 512,512 512,250" -draw "circle 512,512 512,370" \
  -stroke '#8CC4FF28' -strokewidth 3 \
  -draw "line 512,90 512,934" -draw "line 90,512 934,512" \
  "$TMP/bg.png"
# 2. Луч радара (двумя клиньями для затухания) + яркая кромка
"$IM" "$TMP/bg.png" -stroke none \
  -fill '#5CE1FF22' -draw "path 'M 512,512 L 213,298 A 368,368 0 0 1 512,144 Z'" \
  -fill '#5CE1FF3C' -draw "path 'M 512,512 L 512,144 A 368,368 0 0 1 760,213 Z'" \
  -stroke '#9FF4FF' -strokewidth 5 -draw "line 512,512 760,213" \
  "$TMP/sweep.png"
# 3. Метки целей со свечением
"$IM" -size 1024x1024 xc:none -fill '#7CF0FF' -stroke none \
  -draw "circle 760,300 760,314" -draw "circle 270,350 270,360" -draw "circle 300,720 300,731" -draw "circle 740,740 740,749" \
  \( +clone -blur 0x14 \) -compose screen -composite "$TMP/blips.png"
# 4. Самолёт: тень + белый силуэт с контуром
"$IM" -size 1024x1024 xc:none -fill black -draw "translate 522,532 rotate 40 polygon $PLANE" \
  -blur 0x16 -channel A -evaluate multiply 0.55 +channel "$TMP/shadow.png"
"$IM" -size 1024x1024 xc:none -fill white -stroke '#B9D9FF' -strokewidth 6 \
  -draw "translate 512,512 rotate 40 polygon $PLANE" "$TMP/plane.png"
# 5. Сборка + светлая «стеклянная» кромка по краю
"$IM" "$TMP/sweep.png" "$TMP/blips.png" -composite "$TMP/shadow.png" -composite "$TMP/plane.png" -composite \
  -alpha off "$OUT"
rm -rf "$TMP"
echo "Логотип: $OUT"
