# Flutter UI Peek — VS Code extension

Preview Flutter screens in a phone frame inside VS Code, **without an
emulator**.

Install: [VS Code Marketplace](https://marketplace.visualstudio.com/items?itemName=ArkarYan.flutter-ui-peek)

![Flutter UI Peek previewing the real Mm Cut app](https://raw.githubusercontent.com/hidecard/flutter-ui-peek/main/docs/images/preview-mm-cut.png)

## Use

1. Run **Flutter UI Peek: Setup in This Project** in your Flutter
   app — it generates `lib/main_preview.dart` and
   `lib/preview/preview_registry.dart` (never overwrites existing
   files). Register your screens by hand with sample data; register
   empty / loading / error / success as separate entries.
   Your production `main.dart` stays untouched. Your app needs a
   `web/` folder (`flutter create --platforms=web .`).
2. Run **Flutter UI Peek: Open Preview** from the Command Palette.
3. Pick a screen on the left; change device / light-dark / text scale
   in the preview. Saving a Dart file reloads and refreshes it.
4. **Flutter UI Peek: Stop Preview Server** stops the web server
   (closing the panel also stops it).

First start can take a while (Flutter Web compile, ~40s); the panel shows elapsed time while it starts. Native-plugin
screens need mocks — this is a preview tool, not an emulator
replacement, and final testing still belongs on a real phone.

## Settings

- `flutterUiPeek.flutterPath` — path to the flutter executable
- `flutterUiPeek.port` — web-server port (0 = free port)
- `flutterUiPeek.entrypoint` — preview entrypoint
  (default `lib/main_preview.dart`)

## Develop / package

Plain JavaScript, no build step.

```sh
cd extension
npx @vscode/vsce package   # produces flutter-ui-peek-0.2.0.vsix
code --install-extension flutter-ui-peek-0.2.0.vsix
```

MIT license.

**Full usage guide:** [English](https://github.com/hidecard/flutter-ui-peek/blob/main/docs/USAGE.md) · [မြန်မာ](https://github.com/hidecard/flutter-ui-peek/blob/main/docs/USAGE_MM.md)
