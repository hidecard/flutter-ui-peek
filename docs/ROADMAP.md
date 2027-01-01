# Roadmap

Promise: a preview tool for daily Flutter UI work — see a screen in a
phone frame inside VS Code without opening an emulator. Not an
emulator replacement; final testing stays on a real phone.

## Done

- **M0 spike** — manual screen register, phone frame, device /
  light-dark / text-scale controls, Flutter Web. Measured: analyze
  clean, web build ok, first web-server launch ~43s on the test VM,
  reload recompile ~221ms but page refresh required.
- **M1a real-app proof** — same harness added to Mm Cut
  (Home / Editor / Diagnostics, in-memory sample library);
  analyze clean, `flutter build web -t lib/main_preview.dart` ok,
  no production code changes.

- **M1b VS Code extension** — in `extension/` (plain JS, no build
  step): Open Preview command starts the web server, screen list is
  read from the manual registry, webview shows the phone frame,
  saving a Dart file reloads + refreshes, `?screen=<name>` deep
  links a screen. Live on the Marketplace as `ArkarYan.flutter-ui-peek`
  (https://marketplace.visualstudio.com/items?itemName=ArkarYan.flutter-ui-peek).

## Next
- **M2** — screenshot export, multi-device grid, overflow highlight,
  sample-data states (empty / loading / error / full).
- **Later, maybe** — screen auto-detect, Burmese/complex-script text
  checks, Pro features. Only if the free tool is actually used.
  No monetization decision yet.

## Scope rules

1. Manual register first; auto-detect is a nice-to-have, never magic
   the user cannot see.
2. Limitations stated plainly in README and UI: native plugins need
   mocks, web-server reload needs refresh, real-phone final test.
3. Core loop before features: pick screen → preview → change
   device/theme/text scale → reload.
