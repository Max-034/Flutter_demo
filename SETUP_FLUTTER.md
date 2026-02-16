# Flutter install karo (macOS)

## Option 1: Homebrew se (sabse aasaan)

Terminal kholo aur chalao:

```bash
brew install --cask flutter
```

Install ke baad **terminal band karke dubara kholo**, phir check karo:

```bash
flutter doctor
```

---

## Option 2: Manual install

1. **Download:** https://docs.flutter.dev/get-started/install/macos  
   Ya direct: https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_*.zip (Apple Silicon)  
   Ya: https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_*.zip (Intel)

2. **Extract** karke ek folder mein rakho, jaise `~/development/flutter` ya `~/flutter`

3. **PATH add karo** – `~/.zshrc` file kholo aur last mein ye add karo (apna path likho jahan extract kiya):

```bash
# Flutter
export PATH="$HOME/development/flutter/bin:$PATH"
```

Agar tumne `~/flutter` mein rakha hai to:

```bash
export PATH="$HOME/flutter/bin:$PATH"
```

4. **Save karo**, phir terminal mein:

```bash
source ~/.zshrc
flutter doctor
```

---

## Phir app chalana

Jab `flutter doctor` sahi se run ho jaye:

```bash
cd /Users/max/personal_gallery
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Agar pehli baar Flutter install hai to `flutter run` pe Xcode / Android Studio setup bhi batayega – woh steps follow karna padega.
