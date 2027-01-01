# Flutter UI Peek — မြန်မာ

Emulator မဖွင့်ဘဲ Flutter screen တွေကို phone frame ထဲမှာ ကြည့်လို့ရတဲ့
preview tool ပါ။ နေ့တိုင်း UI ပြင်တဲ့အခါ VS Code ဘေးမှာ ထားကြည့်ဖို့ပါ။

Screen တွေကို sample data နဲ့ လက်နဲ့ register လုပ်ရတယ်။ ပြီးရင်
screen ရွေး၊ device အရွယ်ရွေး၊ light/dark ပြောင်း၊ စာလုံးအရွယ်
0.8x–2.0x ပြောင်းပြီး Flutter Web နဲ့ ချက်ချင်း မြင်ရတယ်။

**အမှန်အတိုင်း:** ဒါက emulator အစားထိုး မဟုတ်ဘူး။ Native plugin
သုံးတဲ့ screen တွေမှာ mock လုပ်ရမယ်။ နောက်ဆုံးစစ်တာက ဖုန်းအစစ်မှာပဲ
လုပ်ရမယ်။ ပထမဆုံး စတက်တာ ကြာနိုင်တယ်၊ reload လုပ်ရင် page refresh
လိုတယ်။

## စမ်းနည်း

```sh
flutter pub get
flutter run -d web-server -t lib/main_preview.dart --web-port 8080
```

Browser မှာ http://localhost:8080 ဖွင့်ပါ။ VS Code ထဲမှာပဲ မြင်ချင်ရင်
`Ctrl+Shift+P` → **Simple Browser: Show** → `http://localhost:8080`။

## ကိုယ့် app မှာ သုံးနည်း

`lib/main_preview.dart` နဲ့ `lib/preview/preview_registry.dart` ကို
ကူးထည့်ပြီး registry ထဲမှာ ကိုယ့် screen တွေကို sample data နဲ့
မှတ်ပါ။ Production `main.dart` ကို မထိရဘူး။ App မှာ `web/` folder
ရှိရမယ် (`flutter create --platforms=web .`)။

အသေးစိတ်ကို [README.md](README.md) မှာ ဖတ်ပါ။ License: MIT။
