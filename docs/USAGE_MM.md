# Flutter UI Peek — အသုံးပြုနည်း အသေးစိတ်

Emulator မဖွင့်ဘဲ Flutter screen တွေကို VS Code ထဲမှာ phone frame
နဲ့ ကြည့်တဲ့ tool ပါ။ Install လုပ်နည်း၊ ပထမဆုံး run နည်း၊
control တစ်ခုချင်း၊ screen register လုပ်နည်း၊ ပြဿနာ ဖြေရှင်းနည်း
အကုန် ပါတယ်။

> အမှန်အတိုင်း: နေ့တိုင်း UI ပြင်ဖို့ preview tool ပါ၊ emulator
> အစားထိုး မဟုတ်ဘူး။ Flutter Web နဲ့ render လုပ်တယ်။ Native
> plugin screen တွေမှာ mock လိုတယ်၊ နောက်ဆုံး စစ်တာက ဖုန်းအစစ်
> မှာပဲ လုပ်ရမယ်။

## ၁။ Install လုပ်နည်း

VS Code → Extensions (`Ctrl+Shift+X`) → **Flutter UI Peek** ရှာ
(publisher **ArkarYan**) → Install နှိပ်ပါ။

Marketplace: https://marketplace.visualstudio.com/items?itemName=ArkarYan.flutter-ui-peek

လိုအပ်တာ: Flutter SDK ရှိပြီး PATH မှာ ရှိရမယ် (မရှိရင်
`flutterUiPeek.flutterPath` setting မှာ လမ်းကြောင်း ထည့်ပါ)။
App မှာ `web/` folder လိုတယ်:

```sh
flutter create --platforms=web .
```

## ၂။ ပထမဆုံး run နည်း (၂ မိနစ်)

1. Flutter project folder ကို VS Code မှာ ဖွင့်ပါ။
2. `Ctrl+Shift+P` → **Flutter UI Peek: Setup in This Project**
   နှိပ်ပါ။ File ၅ ခု ဆောက်ပေးမယ်၊ ရှိပြီးသားကို **လုံးဝ
   မဖျက်/မရေး**ဘူး:

   ```
   lib/main_preview.dart            preview entrypoint
   lib/preview/preview_registry.dart  screen list (ဒါကို ပြင်ရမယ်)
   lib/preview/download_png.dart    screenshot download (web)
   lib/preview/download_png_stub.dart
   lib/preview/download_png_web.dart
   ```

   Setup က `lib/main.dart` ကို ဖတ်ပြီး app widget
   (`runApp(const MyApp())`) ကို ရှာကာ **App (main.dart)** ကို
   ပထမဆုံး register လုပ်ပေးတယ် — app အစစ် တန်းပေါ်မယ်။
   Production `main.dart` ကို လုံးဝ မထိဘူး။
3. `Ctrl+Shift+P` → **Flutter UI Peek: Open Preview** နှိပ်ပါ။
   ပထမဆုံး start က Flutter Web compile လုပ်ရလို့ ~40s ကြာနိုင်တယ်၊
   panel မှာ ကြာချိန် ပြပေးတယ်။ နောက်ပိုင်း reload မြန်တယ်။
4. ဘယ်ဘက်မှာ screen ရွေးပါ။ Phone frame က code ဘေးမှာ
   ပေါ်လာမယ်၊ panel အရွယ်အတိုင်း **Fit zoom** နဲ့ auto သေးတယ်။

Dart file save လုပ်တိုင်း preview auto reload + refresh ဖြစ်တယ်။
**Flutter UI Peek: Stop Preview Server** နဲ့ ရပ်လို့ရတယ်
(panel ပိတ်ရင်လည်း ရပ်တယ်)။

## ၃။ Control တွေ

| Control | အလုပ်လုပ်ပုံ |
|---|---|
| Screen list | Register လုပ်ထားတဲ့ screen တွေ |
| Device | Redmi Note 13 Pro 393×873 · Small phone 360×640 · Pixel 412×915 · Tablet 800×1280 |
| Dark theme | Preview screen ကို light/dark ပြောင်း |
| Text scale | 0.8x–2.0x — စာလုံးကြီးရင် layout ပျက်တာ ကြိုတွေ့ဖို့ |
| Frame design | Punch-hole (Redmi/Pixel) · Dynamic Island (iPhone) · Notch · Minimal border · No frame |
| Frame color | Black · Titanium · Teal · White |
| Zoom | Fit (auto, default) ဒါမှမဟုတ် slider 30–120% |
| All devices | Screen တစ်ခုတည်းကို device ၄ မျိုးလုံးမှာ တစ်ပြိုင်နက် |
| Screenshot PNG | Frame ပါတဲ့ screen ကို PNG (2x) download |
| Hide controls (ညာဘက်အပေါ် icon) | Phone ပဲ မြင်ရ၊ ကျန်တာ အကုန် ဖျောက် |

Frame က အလှပဲ — screen က real device size အတိုင်းပဲ render
ဖြစ်လို့ zoom ဘယ်လောက်ဖြစ်ဖြစ် layout နံပါတ် မှန်တယ်။

**Overflow ရှာနည်း:** ဝါ/နက် အစင်းက နေရာမလောက်တဲ့ ဘက်ကို
ပြတယ်။ Small phone + text scale 2.0x နဲ့ စမ်းကြည့်ပါ။

## ၄။ Screen register လုပ်နည်း

`lib/preview/preview_registry.dart` ကို ပြင်ပါ။ Screen တစ်ခုကို
entry တစ်ခု၊ sample-data state တစ်ခုကိုလည်း entry တစ်ခု —
empty / loading / error / success က တစ်ချက်နှိပ်ရုံ အကွာမှာ:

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

စည်းကမ်းတွေ:

- **Manual register ပဲ၊ auto-detect မဟုတ်ဘူး။** တမင် ရိုးရိုးလေး
  ထားတာ: စာရင်းထဲက state တွေပဲ မြင်ရတယ်၊ empty state အပါအဝင်။
- Screen ကို **sample data / in-memory store** ပေးပါ၊ database
  အစစ်၊ network call အစစ် မပေးပါနဲ့။
- Comment ပိတ်ထားတဲ့ entry က screen list မှာ မပေါ်ဘူး။
- URL မှာ `?screen=<name>` နဲ့ screen တိုက်ရိုက် ဖွင့်လို့ရတယ်၊
  `?frame=dynamicIsland` နဲ့ frame ရွေးလို့ရတယ်။

## ၅။ Extension မပါဘဲ သုံးနည်း

Repo က `lib/main_preview.dart` + `lib/preview/` ကို app ထဲ
copy လုပ်ပြီး:

```sh
flutter run -d web-server -t lib/main_preview.dart --web-port 8080
```

http://localhost:8080 ဖွင့်ပါ၊ ဒါမှမဟုတ် VS Code Simple Browser
နဲ့ code ဘေးမှာ ထားကြည့်ပါ။

## ၆။ Settings

| Setting | Default | အဓိပ္ပာယ် |
|---|---|---|
| `flutterUiPeek.flutterPath` | `flutter` | Flutter executable လမ်းကြောင်း |
| `flutterUiPeek.port` | `0` (free port) | Web-server port |
| `flutterUiPeek.entrypoint` | `lib/main_preview.dart` | Preview entrypoint |

## ၇။ ပြဿနာ ဖြေရှင်းနည်း

- **"No main_preview.dart"** — **Setup in This Project** အရင် run ပါ။
- **`web/` folder မရှိဘူး** — `flutter create --platforms=web .` run ပါ။
- **Screen က `dart:io` / camera / Bluetooth / VPN core သုံးတယ်** —
  Flutter Web မှာ native plugin မ run ဘူး။ Mock/fake နဲ့ preview
  လုပ်ပါ၊ ဒါမှမဟုတ် UI-only version register လုပ်ပါ။
- **ပထမဆုံး start နှေးတယ်** — Flutter Web compile (~40s တစ်ခါ)။
  Reload က ~200ms ပဲ၊ ဒါပေမယ့် page refresh လိုတယ်၊ extension က
  လုပ်ပေးတယ်၊ preview state reset ဖြစ်တယ်။
- **Frame ပြတ်နေတယ်** — Zoom → **Fit** နှိပ်ပါ၊ ဒါမှမဟုတ်
  controls ဖျောက်ပါ။
- **Extension update ပြီးမှ App entry မပေါ်ဘူး** — Registry က
  Setup အဟောင်းနဲ့ ဆောက်ထားလို့ပါ။ အပိုင်း ၄ က ၂ ကြောင်း
  ထည့်ပါ၊ ဒါမှမဟုတ် `lib/preview/` ဖျက်ပြီး Setup ပြန် run ပါ။
- **မြန်မာစာ ပုံထဲမှာ လွဲနေတယ်** — App မှာ bundle လုပ်ထားတဲ့
  font ကို စစ်ပါ၊ preview က browser engine မှာ app font ကိုပဲ
  သုံးတယ်။

## ၈။ ကန့်သတ်ချက်အမှန်

- Emulator အစားထိုး မဟုတ်ဘူး၊ platform behavior ကွာတယ်။
- Native plugin မှာ mock လိုတယ်။
- Reload က page refresh ဖြစ်လို့ state reset ဖြစ်တယ်။
- နောက်ဆုံး စစ်တာ ဖုန်းအစစ်မှာပဲ။

Free + MIT ပါ။ Issue/feedback:
https://github.com/hidecard/flutter-ui-peek
