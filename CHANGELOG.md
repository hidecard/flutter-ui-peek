# Changelog

## 0.7.0 — 2027-01-02

- **Every page, no setup**: Open Preview auto-detects all
  `*Screen` / `*Page` widgets in `lib/` (no required constructor
  args) and lists them beside App (main.dart). Registry is
  re-generated each open; remove the GENERATED line to keep edits.
  Pages needing required data are skipped — register those by hand
  with sample data.

## 0.6.0 — 2027-01-02

- **Live Server style**: status bar **Peek** button (one click),
  optional `flutterUiPeek.autoOpen` to open the preview when a
  Flutter project folder opens. Save a Dart file and the preview
  reloads automatically, like Live Server.

## 0.5.0 — 2027-01-02

- **One command**: **Open Preview** now does everything — generates
  preview files if missing (never overwrites), registers
  App (main.dart), creates `web/` if absent, then opens the preview.
  Setup command still exists but is no longer required.
- Simpler panel: duplicate screen sidebar removed; controls live
  in the preview only.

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
