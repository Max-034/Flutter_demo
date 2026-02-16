# Personal Gallery

A minimalistic, high-end Personal Gallery app built with Flutter and MobX.

## Features

- **Bento Box grid** on the home screen with mixed cell sizes
- **Dark & Light themes** (system-aware), neutral slate/white palette
- **Modern Skeuomorphism** (soft shadows) and **Glassmorphism** bottom nav
- **Hero animations** from grid to full-screen image view
- **Favorites** toggle with instant UI updates via MobX
- **Filter**: All / Favorites
- Dummy data from Unsplash (network images)

## Tech Stack

- Flutter (latest stable)
- State: **MobX** (`mobx`, `flutter_mobx`, `mobx_codegen`)
- Feature-first layout: `lib/features/gallery/...`

## Setup

1. **Create the Flutter project** (if you only have the `lib` and `pubspec`):

   ```bash
   cd personal_gallery
   flutter create . --project-name personal_gallery
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Generate MobX `.g.dart` files** (required before first run)

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

   Or with watch (regenerate on file changes):

   ```bash
   dart run build_runner watch --delete-conflicting-outputs
   ```

4. **Run the app**

   ```bash
   flutter run
   ```

## Project structure

```
lib/
├── main.dart
├── core/
│   └── theme/
│       └── app_theme.dart
└── features/
    └── gallery/
        ├── data/
        │   └── gallery_item.dart
        ├── domain/
        │   ├── gallery_store.dart      # MobX store
        │   └── gallery_store.g.dart    # generated
        └── presentation/
            ├── gallery_screen.dart
            ├── screens/
            │   └── image_detail_screen.dart
            └── widgets/
                ├── bento_grid.dart
                ├── bento_grid_item.dart
                └── glass_nav_bar.dart
```

## Android network (Unsplash)

If you use real Unsplash URLs over HTTP, ensure `android/app/src/main/AndroidManifest.xml` includes:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

(Usually added by default for Flutter apps.)
