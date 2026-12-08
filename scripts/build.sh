#!/usr/bin/env bash
# Локальная сборка ClassicRadar.ipa
# Использование: scripts/build.sh [--sdk <путь|имя SDK>] [--output <папка>] [--sign "<identity>"] [--archs "armv7 arm64"]
set -euo pipefail
SDK="iphoneos"; OUTPUT="build/ipa"; SIGN=""; ARCHS="armv7 armv7s arm64"
while [ $# -gt 0 ]; do
  case "$1" in
    --sdk) SDK="$2"; shift 2;;
    --output) OUTPUT="$2"; shift 2;;
    --sign) SIGN="$2"; shift 2;;
    --archs) ARCHS="$2"; shift 2;;
    -h|--help) sed -n '2,3p' "$0"; exit 0;;
    *) echo "Неизвестный аргумент: $1"; exit 1;;
  esac
done
cd "$(dirname "$0")/.."

scripts/gen_icons.sh
command -v xcodegen >/dev/null && xcodegen generate
[ -d ClassicRadar.xcodeproj ] || { echo "Нет ClassicRadar.xcodeproj (brew install xcodegen)"; exit 1; }

SIGN_ARGS=(CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO)
[ -n "$SIGN" ] && SIGN_ARGS=(CODE_SIGN_IDENTITY="$SIGN")

xcodebuild -project ClassicRadar.xcodeproj -scheme ClassicRadar -configuration Release \
  -sdk "$SDK" -derivedDataPath build ARCHS="$ARCHS" VALID_ARCHS="$ARCHS" ONLY_ACTIVE_ARCH=NO \
  IPHONEOS_DEPLOYMENT_TARGET=6.0 DEBUG_INFORMATION_FORMAT=dwarf-with-dsym "${SIGN_ARGS[@]}" build

APP="$(find build/Build/Products -name ClassicRadar.app -type d | head -1)"
[ -n "$APP" ] || { echo "ClassicRadar.app не найден"; exit 1; }
mkdir -p "$OUTPUT"; rm -rf "$OUTPUT/Payload"; mkdir -p "$OUTPUT/Payload"
cp -R "$APP" "$OUTPUT/Payload/"
( cd "$OUTPUT" && rm -f ClassicRadar.ipa && zip -qry ClassicRadar.ipa Payload )
DSYM="$(find build/Build/Products -name '*.dSYM' -type d | head -1 || true)"
[ -n "$DSYM" ] && ( cd "$(dirname "$DSYM")" && zip -qry "$OLDPWD/$OUTPUT/ClassicRadar.dSYM.zip" "$(basename "$DSYM")" )
echo "Готово: $OUTPUT/ClassicRadar.ipa"
