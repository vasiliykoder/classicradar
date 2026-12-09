# ClassicRadar

<p align="center"><img src="docs/logo.png" width="128" alt="ClassicRadar"></p>

[![Build](https://github.com/vasiliykoder/classicradar/actions/workflows/build.yml/badge.svg)](https://github.com/vasiliykoder/classicradar/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![iOS 6–10](https://img.shields.io/badge/iOS-6.0%E2%80%9310.x-lightgrey)

**EN:** Real-time aircraft tracker in the style of FlightRadar24 for legacy iOS (6–10), written in Objective-C with a fully customizable UI.
**RU:** Трекер самолётов в реальном времени в стиле FlightRadar24 для старых iOS (6–10) на Objective-C с полностью настраиваемым интерфейсом.

## Screenshots / Скриншоты
| Classic (iOS 6) | Flat (iOS 7) | Material |
|---|---|---|
| _placeholder: glossy blue bars, striped list_ | _placeholder: flat `#007AFF`_ | _placeholder: FAB, elevation, snackbar_ |

| Map / Карта | List / Список | Settings + live preview |
|---|---|---|
| _placeholder_ | _placeholder_ | _placeholder_ |

## Features / Возможности
- MapKit map, plane icons drawn with `UIBezierPath` and rotated by heading; refresh every 8 s; callout: callsign, altitude, speed, aircraft category.
- Data: [OpenSky Network](https://opensky-network.org) anonymous API (`NSURLSession` on iOS 7+, `NSURLConnection` fallback on iOS 6). Only the visible map area is requested.
- Sortable list (altitude / speed / callsign).
- Presets **Classic / Flat / Material** + 12 independent parameters (accent, background, font, button shape, border, shadows, blur, tab icons, animations, map style, row height, layout). Any change is applied instantly and marks the preset as *Custom*; **Reset to preset** restores it.
- RU / EN localization, portrait only.

## Supported devices / Устройства
iOS 6.0 – 10.x, armv7 / armv7s / arm64 (iPhone, iPad). Base SDK 10.3, deployment target 6.0.

## Icons / Иконки
`scripts/make_logo.sh` рисует `logo.png` (радар + самолёт) через ImageMagick; `scripts/gen_icons.sh` делает из него все размеры иконок (iOS 6 — с бликом и скруглением, iOS 7+ — плоские, плюс `-no-gloss`) и launch-экраны с названием. Чтобы заменить логотип, просто положите свой `logo.png` 1024×1024.

## Build / Сборка
Основная сборка — [Theos](https://theos.dev) (Linux и macOS), сразу **armv7 + arm64**, deployment target 6.0:

```bash
# один раз: Theos, тулчейн и iOS 10.3 SDK — https://theos.dev/docs/installation
export THEOS=~/theos

scripts/gen_icons.sh
make THEOS="$THEOS" FINALPACKAGE=1
scripts/package_ipa.sh .theos/obj out   # -> out/ClassicRadar.ipa
```

Скрипт `scripts/patch_sdk.sh` (вызывается из `make`) добавляет в `.tbd`-стаб SDK недостающие armv7-символы `objc_msgSend_stret`. CI на `ubuntu-latest` делает ровно то же самое и прикладывает IPA к артефактам и релизу.

> Старый Xcode-путь (`project.yml` + `scripts/build.sh`) оставлен для macOS со старым Xcode 8.3.3 / 9.4.1. Современный Xcode не умеет armv7 и deployment target ниже iOS 11.

## Install the .ipa / Установка
Download `ClassicRadar-*.ipa` from [Releases](../../releases) and sideload with **Sideloadly**, **AltStore** or **Cydia Impactor** (Apple ID required, apps expire after 7 days with a free account). On jailbroken devices install via Filza / `appinst`.

**iOS 6 / джейлбрейк:** приложение подписано ad-hoc (`ldid`). Чтобы iOS 6 разрешила его запуск, установите **AppSync Unified** (репозиторий `cydia.akemi.ai`) и затем поставьте IPA через Filza или `appinst ClassicRadar.ipa`. Без AppSync система убивает процесс сразу после запуска — это ограничение подписи, а не краш приложения. Если ставите через Sideloadly/Cydia Impactor с вашим Apple ID, отдельный AppSync не нужен, но старые версии iOS поддерживаются не всеми современными утилитами.

**Если приложение всё же упало:** при следующем запуске оно покажет отчёт с кнопкой **Copy** и сохранит его в `Documents/last_crash_report.txt` — пришлите этот текст разработчику.

## Credits
- **Разработчик / Developer: Telegram [@notch613](https://t.me/notch613)** — https://t.me/notch613
- Flight data: OpenSky Network.

## License
MIT — see [LICENSE](LICENSE).
