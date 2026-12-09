# Changelog

## [1.0.2] - 2026-12-09
### Fixed
- iOS 6.1.3 (iPhone 4S): hardening of the launch path. `CRButton` no longer re-triggers its own layout on every pass (title colour / font / background are only set when they actually change); theme application at launch is wrapped so a cosmetic failure cannot kill the app.
### Added
- Built-in crash reporter (`CRCrashLog`): saves the exception / signal backtrace and the launch steps to `Documents/`, and on the next start shows a "Crash report" alert with a **Copy** button (also saved as `Documents/last_crash_report.txt`).

## [1.0.1] - 2026-12-08
### Fixed
- Краш при запуске на iOS 6: `CRButton` создавался через `+[UIButton buttonWithType:]`, который возвращает не подкласс, а обычный `UIButton`; вызов `isFAB` падал с `unrecognized selector`. Теперь кнопки создаются через `initWithFrame:`.
- iOS 6: не вызываем `tintColor` у произвольного `UIView` (свойство появилось в iOS 7).
- iOS 6: для заголовков навбара/таббара используем `UITextAttribute*` вместо ключей `NSAttributedString`.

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
