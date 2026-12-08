#!/usr/bin/env bash
# Локальный релиз: scripts/release.sh 1.0.0  → тег v1.0.0, CI соберёт и опубликует релиз
set -euo pipefail
VER="${1:-1.0.0}"
git tag "v${VER}"
git push origin main --tags 2>/dev/null || git push --tags
echo "Тег v${VER} отправлен. Смотрите вкладку Actions."
