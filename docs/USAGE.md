# Flutter UI Peek — usage guide

Preview your Flutter screens in a phone frame inside VS Code,
without an emulator. This guide covers install, first run, every
control, registering screens, and troubleshooting.

> Honest scope: a preview tool for daily UI work, **not** an
> emulator replacement. Rendering is Flutter Web. Native plugins
> need mocks, and final testing still belongs on a real phone.

## 1. Install

VS Code → Extensions (`Ctrl+Shift+X`) → search **Flutter UI Peek**
(publisher **ArkarYan**) → Install.

Marketplace: https://marketplace.visualstudio.com/items?itemName=ArkarYan.flutter-ui-peek

Requirements: Flutter SDK installed and on PATH (or set
`flutterUiPeek.flutterPath`), and your app needs a `web/` folder:

```sh
flutter create --platforms=web .
```

## 2. First run (2 minutes)

1. Open your Flutter project folder in VS Code.
2. `Ctrl+Shift+P` → **Flutter UI Peek: Open Preview** — one command: it generates the preview files if missing, registers App (main.dart), creates `web/` if absent, and opens the preview. (Setup command still exists if you want files only.)
   It creates 5 files and **never overwrites** existing ones:

   ```
   lib/main_preview.dart            preview entrypoint
   lib/preview/preview_registry.dart  your screen list (edit this)
   lib/preview/download_png.dart    screenshot download (web)
   lib/preview/download_png_stub.dart
   lib/preview/download_png_web.dart
   ```

   Setup also reads `lib/main.dart`, finds your app widget
   (`runApp(const MyApp())`), and registers **App (main.dart)**
   first — so your real app shows immediately. Your production
   `main.dart` is never touched.
3. `Ctrl+Shift+P` → **Flutter UI Peek: Open Preview**.
   First start compiles Flutter Web and can take ~40s; the panel
   shows elapsed seconds while it starts. Later reloads are fast.
4. Pick a screen on the left. The phone frame appears beside your
   code, auto-scaled (**Fit zoom**) to the panel.

Saving any Dart file reloads and refreshes the preview
automatically. **Flutter UI Peek: Stop Preview Server** stops it
(closing the panel also stops it).

## 3. Controls

| Control | What it does |
|---|---|
| Screen list | Your registered screens, read from `preview_registry.dart` |
| Device | Redmi Note 13 Pro 393×873 · Small phone 360×640 · Pixel 412×915 · Tablet 800×1280 |
| Dark theme | Light/dark for the previewed screen |
| Text scale | 0.8x–2.0x — find large-font layout breaks early |
| Frame design | Punch-hole (Redmi/Pixel) · Dynamic Island (iPhone) · Notch · Minimal border · No frame |
| Frame color | Black · Titanium · Teal · White |
| Zoom | Fit (auto, default) or slider 30–120% |
| All devices | Same screen in all 4 device frames at once |
| Screenshot PNG | Downloads the framed screen as PNG (2x) |
| Hide controls (top-right icon) | Phone only, nothing else on screen |

The frame is decoration only — the screen always renders at the
real device size, so layout numbers stay true at any zoom.

**Overflow hunting:** yellow/black stripes mark the edge that ran
out of room (debug preview). Try Small phone + text scale 2.0x.

## 4. Register your screens

Edit `lib/preview/preview_registry.dart`. One entry per screen,
and one entry per sample-data state — empty, loading, error and
success are one tap apart:

```dart
import '../main.dart';
import 'screens/home_screen.dart';

const previewRegistry = <PreviewEntry>[
  PreviewEntry('App (main.dart)', _app),
  PreviewEntry('Home (sample data)', _home),
  PreviewEntry('Home (empty)', _homeEmpty),
  PreviewEntry('Home (loading)', _homeLoading),
  PreviewEntry('Home (error)', _homeError),
  PreviewEntry('Settings', _settings),
];

Widget _app(BuildContext context) => const MyApp();
Widget _home(BuildContext context) =>
    HomeScreen(items: sampleItems);
Widget _homeEmpty(BuildContext context) =>
    const HomeScreen(items: []);
```

Rules that keep it predictable:

- **Manual register, no auto-detect.** Boring on purpose: you see
  exactly the states you listed, including the empty state nobody
  screenshots.
- Give screens **sample data / in-memory stores**, not real
  databases or network calls.
- Commented-out entries do not appear in the screen list.
- Deep-link a screen with `?screen=<name>` in the preview URL;
  frame with `?frame=dynamicIsland` (punchHole / dynamicIsland /
  notch / minimal / none).

## 5. Without the extension

Copy `lib/main_preview.dart` + `lib/preview/` from this repo into
your app, then:

```sh
flutter run -d web-server -t lib/main_preview.dart --web-port 8080
```

Open http://localhost:8080, or VS Code Simple Browser beside code.

## 6. Settings

| Setting | Default | Meaning |
|---|---|---|
| `flutterUiPeek.flutterPath` | `flutter` | Path to the flutter executable |
| `flutterUiPeek.port` | `0` (free port) | Web-server port |
| `flutterUiPeek.entrypoint` | `lib/main_preview.dart` | Preview entrypoint |

## 7. Troubleshooting

- **"No main_preview.dart"** — run **Setup in This Project** first.
- **No `web/` folder** — run `flutter create --platforms=web .`
- **Screen uses `dart:io` / camera / Bluetooth / VPN core** —
  Flutter Web cannot run native plugins. Preview that screen with
  a mock/fake implementation, or register a UI-only version.
- **First start slow** — Flutter Web compile (~40s once). Reloads
  recompile in ~200ms but need a page refresh; the extension does
  the refresh for you, and preview state resets.
- **Frame cut off** — Zoom → **Fit**, or hide controls.
- **App entry missing after updating the extension** — your
  registry was created by an older Setup. Add the two lines from
  section 4, or delete `lib/preview/` and run Setup again.
- **Burmese/complex-script text looks off in a screenshot** —
  check the font your app bundles; the preview uses your app's
  fonts in the browser engine.

## 8. Honest limits

- Not an emulator replacement; platform behaviour differs.
- Native plugins need mocks.
- Reload refreshes the page; state resets.
- Final testing belongs on a real phone.

Free and MIT. Issues and feedback:
https://github.com/hidecard/flutter-ui-peek
