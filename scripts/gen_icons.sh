#!/usr/bin/env bash
# Генерация иконок и launch-картинок из logo.png через ImageMagick.
# Использование: scripts/gen_icons.sh [logo.png] [out_dir]
set -euo pipefail
LOGO="${1:-logo.png}"
OUT="${2:-ClassicRadar/Resources/Icons}"
IM="$(command -v magick || command -v convert || true)"
[ -n "$IM" ] || { echo "ImageMagick не найден (brew install imagemagick)"; exit 1; }
mkdir -p "$OUT"

# Если logo.png нет — рисуем его (радар + самолёт)
if [ ! -f "$LOGO" ]; then
  echo "logo.png не найден — генерирую через make_logo.sh"
  "$(dirname "$0")/make_logo.sh" "$LOGO"
fi

# mk <имя> <размер> <gloss: 1|0>
# gloss=1 — запечённый блик и скруглённые углы (iOS 6, UIPrerenderedIcon),
# gloss=0 — плоский квадрат (iOS 7+, систему скругляет сама).
mk() {
  local name="$1" s="$2" gloss="$3" r=$(( $2 * 18 / 100 ))
  if [ "$gloss" = "1" ]; then
    "$IM" "$LOGO" -resize "${s}x${s}!" \
      \( -size "${s}x$((s/2))" gradient:'#FFFFFF90-#FFFFFF20' \) -gravity north -compose over -composite \
      \( -size "${s}x${s}" xc:none -fill white -draw "roundrectangle 0,0,$((s-1)),$((s-1)),$r,$r" \) \
      -alpha set -compose DstIn -composite "$OUT/$name.png"
  else
    "$IM" "$LOGO" -resize "${s}x${s}!" -alpha remove -alpha off "$OUT/$name.png"
  fi
  # Дубликат без блика — для iOS 7+ (суффикс -no-gloss)
  "$IM" "$LOGO" -resize "${s}x${s}!" -alpha remove -alpha off "$OUT/$name-no-gloss.png"
}

# iPhone/iPad iOS 6 (с бликом)
mk Icon 57 1;            mk Icon@2x 114 1
mk Icon-72 72 1;         mk Icon-72@2x 144 1
mk Icon-Small-50 50 1;   mk Icon-Small-50@2x 100 1
# iOS 7+ (без блика)
mk Icon-60@2x 120 0;     mk Icon-60@3x 180 0
mk Icon-76 76 0;         mk Icon-76@2x 152 0
mk Icon-40 40 0;         mk Icon-40@2x 80 0;   mk Icon-40@3x 120 0
mk Icon-29 29 0;         mk Icon-29@2x 58 0;   mk Icon-29@3x 87 0

# Launch-картинки (портрет): градиент, кольца радара, скруглённый логотип и название
launch() {
  local name="$1" w="$2" h="$3" l=$(( $2 / 3 )) cx=$(( $2 / 2 )) cy=$(( $3 * 45 / 100 ))
  local r=$(( l * 22 / 100 )) fs=$(( $2 / 14 ))
  "$IM" "$LOGO" -resize "${l}x${l}!" \
    \( -size "${l}x${l}" xc:none -fill white -draw "roundrectangle 0,0,$((l-1)),$((l-1)),$r,$r" \) \
    -alpha set -compose DstIn -composite "$TMP_LOGO" 2>/dev/null || true
  "$IM" -size "${w}x${h}" gradient:'#14468C-#050F22' \
    -fill none -stroke '#8CC4FF22' -strokewidth 2 \
    -draw "circle $cx,$cy $cx,$((cy - w * 35 / 100))" -draw "circle $cx,$cy $cx,$((cy - w * 55 / 100))" -draw "circle $cx,$cy $cx,$((cy - w * 75 / 100))" \
    "$TMP_LOGO" -gravity center -geometry "+0-$(( h * 5 / 100 ))" -compose over -composite \
    -stroke none -fill '#FFFFFFE6' -pointsize "$fs" -gravity south -annotate "+0+$(( h * 18 / 100 ))" "ClassicRadar" \
    "$OUT/$name.png" 2>/dev/null || "$IM" -size "${w}x${h}" gradient:'#14468C-#050F22' "$TMP_LOGO" -gravity center -composite "$OUT/$name.png"
}
TMP_LOGO="$(mktemp -t crlogo.XXXXXX).png"
launch Default 320 480
launch Default@2x 640 960
launch Default-568h@2x 640 1136
launch Default-667h@2x 750 1334
launch Default-736h@3x 1242 2208
rm -f "$TMP_LOGO"
echo "Готово: $(ls "$OUT" | wc -l) файлов в $OUT"
