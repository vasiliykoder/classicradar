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
```bash
brew install xcodegen imagemagick
xcodegen generate            # creates ClassicRadar.xcodeproj from project.yml
scripts/build.sh --sdk iphoneos --output build/ipa
```
> **Important / Важно:** modern Xcode (14+) dropped armv7 and deployment targets below iOS 11. For a reliable iOS 6–10 build use Xcode 8.3.3 / 9.4.1 on macOS 10.12–10.13 (e.g. self-hosted runner). The CI workflow tries Xcode 15 + the community iOS 10.3 SDK; the armv7 variant is marked experimental, the arm64-only variant is the fallback.

## Install the .ipa / Установка
Download `ClassicRadar-*.ipa` from [Releases](../../releases) and sideload with **Sideloadly**, **AltStore** or **Cydia Impactor** (Apple ID required, apps expire after 7 days with a free account). On jailbroken devices install via Filza / `appinst`.

## Credits
- **Разработчик / Developer: Telegram [@notch613](https://t.me/notch613)** — https://t.me/notch613
- Flight data: OpenSky Network.

## License
MIT — see [LICENSE](LICENSE).
