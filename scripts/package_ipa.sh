#!/usr/bin/env bash
# Собирает .ipa из уже скомпилированного Theos-бандла.
# Использование: scripts/package_ipa.sh [build_dir] [out_dir]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="ClassicRadar"
BUNDLE_ID="com.notch613.classicradar"
BUILD_DIR="${1:-.theos/obj}"
OUT_DIR="${2:-out}"

# FINALPACKAGE=1 кладёт бандл в .theos/obj, debug — в .theos/obj/debug.
if [ -f "$BUILD_DIR/$APP_NAME.app/$APP_NAME" ]; then
  APP="$BUILD_DIR/$APP_NAME.app"
elif [ -f "$BUILD_DIR/debug/$APP_NAME.app/$APP_NAME" ]; then
  APP="$BUILD_DIR/debug/$APP_NAME.app"
else
  echo "Не найден $APP_NAME.app в $BUILD_DIR — сначала выполните make" >&2
  exit 1
fi

STAGE="$OUT_DIR/Payload/$APP_NAME.app"
rm -rf "$OUT_DIR/Payload"
mkdir -p "$STAGE"

cp "$APP/$APP_NAME" "$STAGE/$APP_NAME"
printf 'APPL????' > "$STAGE/PkgInfo"

# Info.plist из Xcode-проекта содержит $(EXECUTABLE_NAME)/$(PRODUCT_BUNDLE_IDENTIFIER):
# подставляем значения, которые задавал project.yml.
sed -e "s/\$(EXECUTABLE_NAME)/$APP_NAME/g" \
    -e "s/\$(PRODUCT_BUNDLE_IDENTIFIER)/$BUNDLE_ID/g" \
    ClassicRadar/Info.plist > "$STAGE/Info.plist"

# Xcode добавляет эти ключи при сборке; без MinimumOSVersion установщик iOS
# не знает, что приложение рассчитано на 6.0.
python3 - "$STAGE/Info.plist" <<'PY'
import plistlib
import sys

path = sys.argv[1]
with open(path, 'rb') as f:
    info = plistlib.load(f)
info['MinimumOSVersion'] = '6.0'
info['UIDeviceFamily'] = [1, 2]  # iPhone + iPad, как TARGETED_DEVICE_FAMILY
with open(path, 'wb') as f:
    plistlib.dump(info, f)
PY

cp -R ClassicRadar/Base.lproj ClassicRadar/en.lproj ClassicRadar/ru.lproj "$STAGE/"
if [ -d ClassicRadar/Resources/Icons ]; then
  cp ClassicRadar/Resources/Icons/*.png "$STAGE/"
fi

# Ад-хок подпись: для джейлбрейка достаточно, Sideloadly/AltStore переподпишут сами.
if command -v ldid >/dev/null 2>&1; then
  ldid -S "$STAGE/$APP_NAME"
fi

rm -f "$OUT_DIR/$APP_NAME.ipa"
(cd "$OUT_DIR" && zip -qry "$APP_NAME.ipa" Payload)
echo "Готово: $OUT_DIR/$APP_NAME.ipa"
