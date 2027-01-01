# Changelog

## 0.4.0 — 2027-01-01

- **Fit zoom by default**: the phone frame auto-scales to the panel
  (no more cut-off frame); Zoom slider 30–120% + Fit button.
- Hide/show controls button — preview only, nothing else on screen.
- Setup now detects your app widget from `lib/main.dart`
  (`runApp(const MyApp())`) and registers **App (main.dart)** first,
  so Open Preview shows your real app immediately.

## 0.3.0 — 2027-01-01

- Frame designs: punch-hole (Redmi/Pixel), Dynamic Island (iPhone),
  notch, minimal border, no frame — plus frame colors
  (black / titanium / teal / white). Frame is decoration only; the
  screen always renders at the real device size.

## 0.2.0 — 2027-01-01

- **Setup in This Project** command: generates the preview harness
  (5 files, never overwrites), warns when `web/` is missing.
- First-start elapsed-time status while Flutter Web compiles.
- Full sample states in the demo: sample / empty / loading / error /
  success, with Burmese text.
- Overflow explanation card (yellow/black stripes = the side that
  ran out of room).
- Commented-out registry entries no longer appear in the screen list.
- docs/DEMO.md demo script; README screenshot of the real Mm Cut app.

## 0.1.0 — 2027-01-01

- First release: Open Preview / Stop commands, screen list read from
  the manual registry, phone-frame preview beside your code,
  save-to-reload with auto-refresh, device sizes, all-devices grid,
  light/dark, text scale 0.8–2.0x, screenshot PNG export.
