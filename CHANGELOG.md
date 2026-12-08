# Changelog

## [1.0.0] - 2026-12-08
### Added
- Live aircraft map (OpenSky Network, anonymous), icons rotated by heading, callout with callsign / altitude / speed / aircraft category.
- Sortable aircraft list (altitude / speed / callsign).
- Fully customizable UI: Classic (iOS 6), Flat (iOS 7), Material presets + 12 parameters, live preview, instant redraw.
- About screen with developer link (Telegram @notch613).
- RU / EN localization, ImageMagick icon generator, GitHub Actions build and release pipeline.
### Build
- CI собирает `.ipa` через Theos на Linux: armv7 + arm64, deployment target iOS 6.0, base SDK 10.3.
- `scripts/patch_sdk.sh` дополняет `.tbd`-стаб SDK недостающими armv7-символами Objective-C (`objc_msgSend_stret`).
