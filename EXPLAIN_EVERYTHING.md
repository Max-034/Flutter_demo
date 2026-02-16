# Personal Gallery App — Line-by-Line Walkthrough

A beginner-friendly, world-class explanation of every important idea in this Flutter + MobX app. No prior Flutter, Dart, or MobX knowledge assumed.

---

## Part 1: The Big Picture — Why This Folder Structure?

```
lib/
├── main.dart                          ← App entry point
├── core/
│   └── theme/
│       └── app_theme.dart             ← Shared look & feel
└── features/
    └── gallery/
        ├── data/
        │   └── gallery_item.dart      ← Plain data model
        ├── domain/
        │   ├── gallery_store.dart     ← Business logic (MobX)
        │   └── gallery_store.g.dart   ← Generated; don’t edit
        └── presentation/
            ├── gallery_screen.dart    ← Main screen
            ├── screens/
            │   └── image_detail_screen.dart
            └── widgets/
                ├── bento_grid.dart
                ├── bento_grid_item.dart
                └── glass_nav_bar.dart
```

**Why separate like this?**

- **Feature-first:** Everything for “gallery” lives under `features/gallery/`. Adding “settings” or “profile” means new folders, not one giant `lib/` mess.
- **data / domain / presentation:**  
  - **data** = what something *is* (e.g. id, url, title). No logic.  
  - **domain** = rules and state (e.g. “list of images”, “filter”, “toggle favorite”). This is the “brain”.  
  - **presentation** = what the user sees and taps (screens and widgets). This is the “face”.
- **core:** Things used by many features (e.g. theme). Not tied to one feature.

**Analogy:** Think of a restaurant. **Data** = ingredients (tomato, cheese). **Domain** = kitchen rules (“when order comes in, mark it favorite”). **Presentation** = dining room and menu (what the customer sees and taps). The waiter (Flutter + MobX) carries orders to the kitchen and brings back updated dishes.

---

## Part 2: File-by-File Breakdown

---

### 2.1 — `main.dart`

```dart
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/gallery/presentation/gallery_screen.dart';
import 'features/gallery/domain/gallery_store.dart';
```

**What are imports?**  
They mean: “In this file, I will use code that lives in another file.”  
- `flutter/material.dart` = Flutter’s UI building blocks (buttons, layouts, etc.).  
- The other three = our own files: theme, main screen, and the store (logic).

```dart
void main() {
  final galleryStore = GalleryStore();
  runApp(PersonalGalleryApp(galleryStore: galleryStore));
}
```

- **`main()`** — The single entry point. When you run the app, Dart runs `main()` first.  
- **`final galleryStore = GalleryStore();`** — Create *one* store (the “brain”) here. We pass it down so the whole app shares the same list and favorites.  
- **`runApp(...)`** — Tells Flutter: “This widget is the root of the app; draw it.”

```dart
class PersonalGalleryApp extends StatelessWidget {
  const PersonalGalleryApp({super.key, required this.galleryStore});

  final GalleryStore galleryStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Gallery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: GalleryScreen(store: galleryStore),
    );
  }
}
```

- **`extends StatelessWidget`** — This is a widget that doesn’t change its own state over time; Flutter only rebuilds it when the parent passes new data.  
- **`super.key`** — Flutter uses keys to tell widgets apart when the widget tree changes.  
- **`required this.galleryStore`** — The app *must* receive a `GalleryStore` when it’s created; we pass it from `main()`.  
- **`Widget build(BuildContext context)`** — “When Flutter asks you to paint yourself, return this widget tree.” `context` gives access to theme, screen size, navigation, etc.  
- **`MaterialApp`** — Root that sets navigation, theme, and the first screen.  
- **`theme` / `darkTheme` / `themeMode: ThemeMode.system`** — Light theme, dark theme, and “follow device setting” so the app respects system dark/light mode.  
- **`home: GalleryScreen(store: galleryStore)`** — The first screen is the gallery, and we give it the same store we created in `main()`.

---

### 2.2 — `gallery_item.dart` (Data Model)

```dart
class GalleryItem {
  const GalleryItem({
    required this.id,
    required this.url,
    required this.title,
    this.isFavorite = false,
  });

  final String id;
  final String url;
  final String title;
  final bool isFavorite;
```

- **`const GalleryItem(...)`** — A constructor that creates a compile-time constant; good for immutable data.  
- **`required this.id`** — Caller *must* pass `id`; it’s stored in the field `this.id`. Same for `url` and `title`.  
- **`this.isFavorite = false`** — Optional; if not passed, it’s `false`.  
- **`final`** — After the object is created, these fields can’t be changed. So we don’t edit an item in place; we create a *new* item (e.g. with `copyWith`).

```dart
  GalleryItem copyWith({
    String? id,
    String? url,
    String? title,
    bool? isFavorite,
  }) {
    return GalleryItem(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
```

- **`copyWith`** — “Give me a new `GalleryItem` that is a copy of this one, but with these fields changed.”  
- **`id ?? this.id`** — “Use `id` if the caller passed it; otherwise keep `this.id`.” So we can do `item.copyWith(isFavorite: true)` and get a new item with only `isFavorite` changed.  
We use this in the store when toggling favorite: we don’t mutate the old object; we replace it in the list with a new one.

---

### 2.3 — `gallery_store.dart` (MobX Store)

```dart
import 'package:mobx/mobx.dart';

import '../data/gallery_item.dart';

part 'gallery_store.g.dart';

enum GalleryFilter { all, favorites }

class GalleryStore = GalleryStoreBase with _$GalleryStore;

abstract class GalleryStoreBase with Store {
```

- **`part 'gallery_store.g.dart';`** — This file is *part* of `gallery_store.dart`. The `.g.dart` file is generated and contains the “reactive” wiring (atoms, actions). You never edit `.g.dart` by hand.  
- **`enum GalleryFilter`** — Two named options: `GalleryFilter.all` and `GalleryFilter.favorites`. Safer than using raw strings.  
- **`class GalleryStore = GalleryStoreBase with _$GalleryStore`** — We define the *behavior* in `GalleryStoreBase`; the generated `_$GalleryStore` mixin adds the reactive machinery. So `GalleryStore` = base + generated code.  
- **`abstract class GalleryStoreBase with Store`** — “Store” is the MobX mixin that gives us observables and actions. “Abstract” means we’re not instantiating `GalleryStoreBase` directly; we use `GalleryStore`.

**What does the underscore (`_`) mean?**  
In Dart, names starting with `_` are *private* to the library (the file). So `_$GalleryStore` and `_initialImages` are implementation details; other files can’t use them. The code generator chooses `_$` so its mixin doesn’t clash with your names.

---

#### MobX: `@observable`

```dart
  @observable
  ObservableList<GalleryItem> images = ObservableList<GalleryItem>.of(
    _initialImages,
  );

  @observable
  GalleryFilter filter = GalleryFilter.all;
```

- **`@observable`** — Tells MobX: “When this value changes, notify everyone who is *reading* it (e.g. the UI).” So when we update `images` or `filter`, the UI that depends on them can rebuild.  
- **`ObservableList`** — A list that MobX can track. When we replace an element (e.g. in `toggleFavorite`), MobX sees the change and notifies observers.

**Analogy:** The observable is like a shared whiteboard. When the kitchen (store) changes what’s on the whiteboard, every waiter (widget) who’s “watching” that whiteboard gets the update.

---

#### MobX: `@computed`

```dart
  @computed
  List<GalleryItem> get displayedImages {
    if (filter == GalleryFilter.favorites) {
      return images.where((i) => i.isFavorite).toList();
    }
    return images.toList();
  }

  @computed
  int get favoritesCount => images.where((i) => i.isFavorite).length;
```

- **`@computed`** — “This value is *derived* from other observables.” MobX remembers the result and only recomputes when `images` or `filter` (or whatever it reads) changes.  
- **`displayedImages`** — If filter is “favorites”, return only favorite images; otherwise return all. The UI reads `store.displayedImages` and always gets the right list.  
- **`favoritesCount`** — Number of favorite images. Used in the nav bar (“Favorites (3)”).

So: **observable** = raw state; **computed** = derived state. No need to manually “update” `displayedImages` when you change `images` or `filter`; MobX does it.

---

#### MobX: `@action`

```dart
  @action
  void toggleFavorite(String id) {
    final index = images.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final item = images[index];
    images[index] = item.copyWith(isFavorite: !item.isFavorite);
  }

  @action
  void setFilter(GalleryFilter value) {
    filter = value;
  }
```

- **`@action`** — “This function *changes* observable state.” MobX batches these changes and then notifies observers once, so the UI doesn’t flicker with multiple updates.  
- **`toggleFavorite`** — Find the image by `id`, flip `isFavorite` using `copyWith`, and put the new item back in the list. The list is observable, so the UI updates.  
- **`setFilter`** — Just set `filter` to “all” or “favorites”. Because `displayedImages` and the nav bar depend on `filter`, they recompute/rebuild automatically.

**Rule of thumb:** Anything that *writes* to an `@observable` should be in an `@action`.

---

### 2.4 — `gallery_store.g.dart` (Generated — Don’t Edit)

```dart
mixin _$GalleryStoreBase on Store {
  late final _$imagesAtom = Atom(name: 'GalleryStoreBase.images');

  @override
  ObservableList<GalleryItem> get images {
    _$imagesAtom.reportRead();
    return super.images;
  }

  @override
  set images(ObservableList<GalleryItem> value) {
    _$imagesAtom.reportWrite(value, super.images, () {
      super.images = value;
    });
  }
  // ... similar for filter, displayedImages, favoritesCount, and actions
}
```

- **What it does:** For each `@observable`, the generator creates an **Atom** (a “trackable cell”). When you *read* `images`, it calls `reportRead()` so MobX knows “this widget depends on `images`.” When you *write* (in an action), it calls `reportWrite()` and then updates the value. Same idea for computed values and actions.  
- **Why not edit it?** Running `dart run build_runner build` will overwrite this file. Any manual change would be lost. You only edit `gallery_store.dart`; the generator writes `.g.dart`.

---

### 2.5 — `gallery_screen.dart` (Main Screen)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../data/gallery_item.dart';
import '../domain/gallery_store.dart';
import 'screens/image_detail_screen.dart';
import 'widgets/bento_grid.dart';
import 'widgets/glass_nav_bar.dart';
```

- **`flutter_mobx`** — Gives us the **`Observer`** widget, which rebuilds when any observable it reads inside `builder` changes.

```dart
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            title: const Text('Gallery', ...),
          ),
        ],
        body: Observer(
          builder: (_) {
            final items = store.displayedImages;
            final filterLabel =
                store.filter == GalleryFilter.favorites ? 'favorites' : 'all';
            return Column(
              children: [
                Expanded(
                  child: items.isEmpty ? ... : BentoGrid(
                    items: items,
                    store: store,
                    onItemTap: (GalleryItem item) => _openDetail(context, item),
                  ),
                ),
                GlassNavBar(
                  currentFilter: filterLabel,
                  favoritesCount: store.favoritesCount,
                  onFilterChanged: (value) { store.setFilter(...); },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
```

- **`Scaffold`** — A standard “page” layout: optional app bar, body, bottom nav, etc. Here we only use `body`.  
- **`NestedScrollView`** — Lets the app bar and the list scroll together (e.g. app bar shrinks when you scroll).  
- **`SliverAppBar`** — App bar that can expand/collapse. “Gallery” title at the top.  
- **`Observer(builder: (_) { ... })`** — **This is the “magic” link.** Inside `builder`, we read `store.displayedImages`, `store.filter`, and `store.favoritesCount`. MobX records that this Observer depends on those observables. When any of them change (e.g. you tap Favorite or change the filter), MobX tells Flutter to re-run this `builder`, and the UI updates. So the *view* (this screen) “talks” to the *store* by reading it; the store doesn’t know about the UI.  
- **`Column`** — Stack children vertically: grid on top, glass nav bar at bottom.  
- **`Expanded`** — “Take all remaining space.” So the grid gets the space above the nav bar.  
- **`BentoGrid`** — Our custom widget that lays out images in a bento-style grid; it receives `items`, `store`, and `onItemTap`.  
- **`GlassNavBar`** — Bottom bar with “All” and “Favorites (n)”; `onFilterChanged` calls `store.setFilter(...)`, which is an `@action`, so the store updates and the Observer rebuilds.

```dart
  void _openDetail(BuildContext context, GalleryItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ImageDetailScreen(item: item, store: store),
      ),
    );
  }
```

- **`Navigator.of(context).push(...)`** — “Push a new route on top of this one.” So we go to the image detail screen.  
- **`MaterialPageRoute`** — Standard full-screen page transition.  
- **`_openDetail`** — The leading `_` makes it private to this file. It’s just a helper.

---

### 2.6 — Flutter Widgets in Plain English

- **`Scaffold`** — The skeleton of a screen (app bar, body, bottom bar, drawers).  
- **`Observer`** — “Rebuild this subtree whenever the MobX observables you read inside here change.”  
- **`Column` / `Row`** — Arrange children in a line (vertical or horizontal).  
- **`Expanded`** — “I’m a child of Column/Row; give me all leftover space.”  
- **`BentoGrid`** — Our grid of mixed-size cells; it uses `Wrap` and fixed sizes to approximate a bento layout.  
- **`Hero`** (in `BentoGridItem` and `ImageDetailScreen`) — “This widget and another widget with the same `tag` are the same ‘thing’ in two places.” Flutter animates the transition (e.g. the small image “flies” to the big one when you open detail). So we use `tag: 'gallery_${item.id}'` on both the grid tile and the full-screen image.

---

### 2.7 — `bento_grid_item.dart` — Favorite Button and Observer

```dart
return Hero(
  tag: 'gallery_${item.id}',
  child: Material(
    child: InkWell(
      onTap: onTap,
      ...
      child: Container(
        ...
        child: Stack(
          children: [
            CachedNetworkImage(imageUrl: item.url, ...),
            Positioned(
              top: 10, right: 10,
              child: Observer(
                builder: (_) {
                  final fav = store.isFavorite(item.id);
                  return ... Icon(
                    fav ? Icons.favorite : Icons.favorite_border,
                    ...
                  );
                },
              ),
            ),
            ...
          ],
        ),
      ),
    ),
  ),
);
```

- **`Hero(tag: 'gallery_${item.id}', ...)`** — Same tag as in `ImageDetailScreen`, so Flutter runs a shared-element animation between grid and detail.  
- **`Observer(builder: (_) { final fav = store.isFavorite(item.id); ... })`** — Every time we read `store.isFavorite(item.id)`, we’re indirectly reading the `images` list (because `isFavorite` looks up the item in the list). So when `toggleFavorite` changes that list, this Observer rebuilds and the heart icon updates (filled vs outline) immediately.  
- **`InkWell(onTap: onTap)`** — Tapping the card opens the detail screen. The heart has its own tap that calls `store.toggleFavorite(item.id)`.

So: **Store (logic)** holds `images` and `toggleFavorite`. **View (UI)** uses **Observer** to read that state. When the user taps Favorite, we call `store.toggleFavorite(id)` → store updates `images` → MobX notifies every Observer that read that state → those widgets rebuild → the heart and the filter count update. No manual “refresh UI” call; MobX ties the two together.

---

## Part 3: The “Magic” Link — How Store and View Talk

1. **View reads the store**  
   In `Observer(builder: (_) { ... store.displayedImages ... store.favoritesCount ... })` and in `Observer(builder: (_) { ... store.isFavorite(item.id) ... })`, we only *read* the store.

2. **MobX tracks those reads**  
   When the generated code runs (e.g. when you access `store.displayedImages`), it calls things like `reportRead()`. So MobX knows: “This Observer depends on `displayedImages` (and thus on `images` and `filter`).”

3. **User does something**  
   You tap “Favorite” → code runs `store.toggleFavorite(id)` → that’s an `@action` → it updates `images`.

4. **MobX notifies**  
   After the action finishes, MobX tells every Observer that depends on `images` (or on computed values that use `images`): “Something you read changed.”

5. **Flutter rebuilds**  
   Those Observers’ `builder` functions run again. They read the store again, get the new data, and Flutter paints the updated UI (heart filled, count updated, list filtered if needed).

So the link is: **View reads Store inside Observer → Store is updated via actions → MobX notifies Observer → View rebuilds.** The store never holds a reference to the UI; the UI subscribes to the store by reading it inside Observer.

---

## Part 4: Code Generation — What Is `.g.dart` and Why Not Edit It?

- **What it is:** `gallery_store.g.dart` is produced by **mobx_codegen** (run with `dart run build_runner build`). It contains the “reactive” implementation: Atoms for observables, wrappers for computed values, and action wrappers that notify MobX when you change state.

- **Why we need it:** In Dart, `@observable`, `@computed`, and `@action` are just annotations. The generator reads your store and writes the actual code that does `reportRead()` / `reportWrite()` and batches updates. Without this file, MobX wouldn’t know what to track.

- **Why we don’t edit it:** The next time you run `build_runner`, it will overwrite `.g.dart`. So you only edit `gallery_store.dart`; the generator keeps `.g.dart` in sync. If you need different behavior, change the store and re-run the generator.

---

## Quick Reference

| Concept | Meaning |
|--------|--------|
| **Observable** | State that MobX tracks; when it changes, observers rebuild. |
| **Computed** | Value derived from observables; cached and recomputed when dependencies change. |
| **Action** | Function that changes observables; batches updates and notifies observers. |
| **Observer** | Widget that rebuilds when any observable it reads changes. |
| **Hero** | Shared-element animation between two screens using the same `tag`. |
| **Scaffold** | Standard screen layout (app bar, body, etc.). |
| **build(context)** | “Describe your widget tree for this context.” Flutter calls it when the widget needs to be drawn or redrawn. |

Use this doc next to the code: open a file, find the snippet here, and read the “why” and “how” for each part. That’s how you go from “it works” to “I understand every line.”
