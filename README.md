# Flutter UI Peek

Preview your Flutter screens in a phone frame **without an emulator** —
for daily UI work in VS Code or the browser.

Zero-setup auto-detect finds your screens (v0.7) — or register them by hand with sample data — then pick a screen, device
size, light/dark theme and text scale, and see it render instantly
through Flutter Web. No emulator boot, no Android Studio, no phone
cable for every layout tweak.

> **Honest scope:** this is a preview tool, not an emulator
> replacement. Native-plugin screens need mocks, and final testing
> still belongs on a real phone.

[မြန်မာလို ဖတ်ရန်](README_MM.md)

![Flutter UI Peek previewing the real Mm Cut app](docs/images/preview-mm-cut.png)

*Real app, not a mockup: Mm Cut's Home screen in the phone frame,
screen register on the left.*

## Quick start (this repo)

```sh
flutter pub get
flutter run -d web-server -t lib/main_preview.dart --web-port 8080
```

Open http://localhost:8080 — or in VS Code: `Ctrl+Shift+P` →
**Simple Browser: Show** → `http://localhost:8080`, so the preview
sits beside your code.

## Use it in your own app

Easiest: install the extension and run **Flutter UI Peek: Setup in
This Project** — it generates the preview files (never overwrites
existing ones) and opens the registry for you. Or copy them by hand
(your production `main.dart` stays untouched):

```
lib/
  main.dart                 <- your real app, unchanged
  main_preview.dart         <- preview entrypoint (copy from this repo)
  preview/
    preview_registry.dart   <- you edit this: register your screens
```

Register screens manually with sample data:

```dart
const previewRegistry = <PreviewEntry>[
  PreviewEntry('Home (sample data)', _home),
  PreviewEntry('Home (empty)', _homeEmpty),
  PreviewEntry('Home (loading)', _homeLoading),
  PreviewEntry('Home (error)', _homeError),
  PreviewEntry('Settings', _settings),
];

Widget _home(BuildContext context) => HomeScreen(
  library: InMemoryProjectLibraryStore([/* sample entries */]),
);
```

Then run the preview entrypoint:

```sh
flutter run -d web-server -t lib/main_preview.dart --web-port 8080
```

Your app needs a `web/` folder (`flutter create --platforms=web .`)
and previewed screens must compile for Flutter Web — see Limitations.

## What you get

- **Zero-setup auto-detect (v0.7)** — screens are detected for you; manual register with sample data still works.
  Nothing hidden.
- **Device sizes** — small phone, Redmi Note 13 Pro, Pixel, tablet.
- **Light / dark** toggle and **text scale** 0.8x–2.0x, so large-font
  layout breaks show up before your users find them.
- **Phone frame** with real `MediaQuery` size, text scaler and
  brightness inside the frame.
- **All-devices grid** — one screen in every device frame at once.
- **Screenshot PNG** button — downloads the framed screen as PNG
  (web preview). Overflow shows as yellow/black stripes.
- **Sample-data states** — register empty / loading / error / success
  as separate entries; the demo does this with Burmese screens, so
  complex-script text is part of the demo from day one.

## Limitations, stated plainly

- **Not an emulator.** Rendering is Flutter Web in a browser engine.
  Layout matches closely; platform behaviour does not.
- **Native plugins** (camera, Bluetooth, VPN cores, `dart:io`,
  `dart:ffi`) do not run in Flutter Web. Preview those screens with
  mocks / fake state, and say so in your registry names.
- **First start is slow.** On our test VM the first web-server launch
  took ~43s to connect; reloads after that recompiled in ~221ms.
- **Web-server reload needs a page refresh** ("Page requires
  refresh"), unlike in-place emulator hot reload. State resets on
  refresh. The VS Code extension refreshes its webview for you and
  shows elapsed time while the first start compiles.
- **Final testing on a real phone** is still required before release.

## Proven on a real app

The same harness was added to [Mm Cut](https://github.com/hidecard/mm-cut)
(a CapCut-like Flutter video editor) as `lib/main_preview.dart` +
`lib/preview/preview_registry.dart`, registering its real Home,
Editor and Diagnostics screens with an in-memory sample library.
`flutter analyze` was clean and `flutter build web
-t lib/main_preview.dart` succeeded with no production code changes.

## VS Code extension

The extension lives in [`extension/`](extension/): run
**Flutter UI Peek: Setup in This Project** to generate the preview
files, then **Flutter UI Peek: Open Preview** and it starts the web server,
lists your registered screens, shows the phone frame beside your
code, and refreshes the preview when you save a Dart file.
Install it from the [VS Code Marketplace](https://marketplace.visualstudio.com/items?itemName=ArkarYan.flutter-ui-peek)
(`ArkarYan.flutter-ui-peek`), or package it yourself with
`npx @vscode/vsce package` inside `extension/`.

## Roadmap

- [x] M0: manual register + phone frame + device/theme/text-scale
- [x] M1a: proven on a real app (Mm Cut)
- [x] M1b: VS Code extension — screen list, webview frame,
      auto-refresh on save (in `extension/`, on the Marketplace as
      `ArkarYan.flutter-ui-peek`)
- [x] M2: screenshot PNG export, all-devices grid, overflow stripes
      (debug preview), sample-data states via registry entries
- [x] v0.7: zero-setup screen auto-detect

See [docs/ROADMAP.md](docs/ROADMAP.md).

## License

MIT — see [LICENSE](LICENSE).

**Full usage guide:** [English](docs/USAGE.md) · [မြန်မာ](docs/USAGE_MM.md)
