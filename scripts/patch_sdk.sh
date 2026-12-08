#!/usr/bin/env bash
# Патчит iPhoneOS10.3.sdk из theos/sdks: в его libobjc.A.tbd нет
# armv7-символов objc_msgSend_stret / objc_msgSendSuper_stret и т.п.
# Без них линковка armv7 падает с "undefined _objc_msgSend_stret".
# Скрипт идемпотентен: повторный запуск ничего не меняет.
set -euo pipefail

THEOS="${THEOS:?THEOS не задан (например: make THEOS=~/theos)}"
TBD="$THEOS/sdks/iPhoneOS10.3.sdk/usr/lib/libobjc.A.tbd"

if [ ! -f "$TBD" ]; then
  echo "patch_sdk: $TBD не найден, пропускаю" >&2
  exit 0
fi

python3 - "$TBD" <<'PY'
import re
import sys

path = sys.argv[1]
text = open(path).read()

missing = [
    '_objc_msgSend_stret', '_objc_msgSend_stret_debug',
    '_objc_msgSendSuper_stret', '_objc_msgSendSuper2_stret',
    '_objc_msgSendSuper2_stret_debug', '_objc_msgLookup_stret',
    '_objc_msgLookupSuper2_stret', '__objc_msgForward_stret',
    '_class_getMethodImplementation_stret', '_method_invoke_stret',
    '_object_getMethodImplementation_stret',
]

if '_objc_msgSend_stret' in text:
    print('patch_sdk: stret-символы уже есть')
else:
    text = re.sub(r'symbols:\s*\[',
                  'symbols: [ ' + ', '.join(missing) + ', ',
                  text, count=1)
    open(path, 'w').write(text)
    print('patch_sdk: добавлены stret-символы для armv7')
PY
