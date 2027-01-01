# PrismWall

Curated multi-style wallpaper sets, interactive 3D studio, smart color-harmony discovery, lock-screen clock customizer, and full gallery photo editor — built with Flutter.

- **Current Version:** `v2.0.0` (`2.0.0+5`)
- **Live Web App:** https://prismwall-gy3hhf5kia-as.a.run.app
- **Android APK Releases:** https://github.com/ridham693/Prismwall/releases/latest

## Features (v2.0.0)

- **2,134 Wallpapers (Minimal App Size)**
  - 12 bespoke 9:16 artworks across Minimalist, Abstract 3D, Anime, AMOLED/Cyber-Neon, Nature, and Botanical styles.
  - 18 deduplicated free-license / public-domain photographs & fine-art prints from Wikimedia Commons & NASA/ESA/STScI.
  - 24 real perspective-projected interactive **3D wallpapers** across 6 scenes (*Cubes*, *Globe*, *Grid*, *Gyro*, *Crystal*, *Tunnel*) and 3 render styles (*Shaded*, *Wire*, *Glass*).
  - 1,000 original copyright-free anime-inspired wallpapers across 10 mood sets (*Titan Horizon*, *Midnight Ledger*, *Cloud Shinobi*, *Grand Tide*, *Lantern Blade*, *Cursed Violet*, *Solar Ki*, *Wild Frontier*, *Brass Alchemy*, and *Shadow Monarch*).
  - 1,080 deterministic procedural wallpapers generated on-device across 10 general pattern styles and 24 palettes.
- **Smart Discovery, Collections & Persistence**
  - **Daily Pick** curated deterministically each day + on-device **For You · Smart Match** recommendations derived from your favorites and RGB color harmony.
  - Search by title, category, mood, or **hex color code** (e.g. `#D68C5C`).
  - User-created **Collections** (create, rename, delete, add/remove wallpapers), **Downloads** history, **Recently Previewed** strip, and **Favorites**.
  - Full local persistence via `shared_preferences` (theme, clock, onboarding status, favorites, sets, collections, downloads, custom procedural/3D designs) plus private Android file storage for edited gallery photos.
- **Modern UI, Onboarding & Performance**
  - 3-page skippable first-launch onboarding tour (replayable anytime from Studio).
  - Lazily virtualized 2-column staggered masonry grid (`SliverList.builder`), thumbnail `cacheWidth` decode bounds, memoized filters/recommendations, and reduced GPU blur overhead.
  - Shared design primitives across Preview, Studio, Sets, and Saved in 4 live themes (*Obsidian*, *AMOLED*, *Paper Studio*, *Botanical*).
- **Interactive 3D Wallpaper Studio & Parallax**
  - Drag to orbit real 3D scenes in real time, switch render modes, palettes, zoom, glow, stars, and auto-spin — plus clean parallax previews isolated outside `RepaintBoundary` so exports are never distorted.
- **Front Lock-Screen Clock, Time & Font Customizer**
  - 8 clock styles (including live **Analog** dial & **Neon** tube), 5 font families, **Live / 09:41 / Custom** time picker, 12h/24h, optional live seconds, size, opacity, alignment, effects (*Clean / Shadow / Glow / Glass*), live device date formats, custom greeting banner, lock widgets, and notch styles.
  - *Honest OS note:* System lock-screen clocks, widgets, and notches are drawn by Android/iOS OS — PrismWall previews them live so you can frame and export wallpapers underneath with ideal contrast.
- **Full Gallery Photo Editor**
  - Import any photo from your gallery with **Undo/Redo** history, 10 filter presets, 4×5 color grading (brightness, exposure, contrast, saturation, warmth, tint, fade), blur, dim, vignette, film grain, top scrim, color wash, tilt/flip controls, captions, 6 frame styles, live Before/After compare, full front-clock sync, and direct **Export / Share PNG**.
- **Native Android Wallpaper, Share & Auto-Rotate**
  - Zero-dependency Kotlin `MethodChannel` integration with Android's `WallpaperManager` (Home, Lock, Pair Blur Home), `MediaStore` (`Pictures/PrismWall`), `FileProvider` share sheet (`Intent.ACTION_SEND`), and real **`JobScheduler` background auto-rotation** (`Off` / `Every Hour` / `Daily` + `Rotate Now` + Home/Lock/Both target).
  - Bounded `BitmapFactory` decoding (`inSampleSize`) and guaranteed `recycle()` cleanup.
  - *Platform notes:* Web offers real browser Blob PNG downloads. iOS restricts third-party apps from changing wallpapers or scheduling background wallpaper jobs, so PrismWall provides export/preview fallbacks with clear guidance.

## Android Downloads

Download the latest split-ABI APK from the [Releases](https://github.com/ridham693/Prismwall/releases/latest) page:

- `app-arm64-v8a-release.apk` — recommended for most modern Android phones
- `app-armeabi-v7a-release.apk` — older 32-bit ARM Android devices
- `app-x86_64-release.apk` — Android emulators and x86_64 tablets

## Release Notes — v2.0.0 (`2.0.0+5`)

- Added full local state persistence (`shared_preferences`) and Android private storage for edited gallery photos.
- Replaced simulated auto-rotate options with real Android `JobScheduler` hourly/daily rotation + instant `Rotate Now` button and target selector.
- Added real browser Blob PNG downloads on Web and native Android `FileProvider` sharing.
- Fixed export distortion caused by parallax `Transform` inside `RepaintBoundary`, applied quick tune edits (`vignette`/`warmth`/`saturation`) consistently during offscreen export/apply, aligned Photo Editor offset coordinates, and replaced hardcoded dates with live device dates.
- Added 3-page skippable onboarding, Daily Pick, Smart Match color-harmony recommendations, hex color search, Collections CRUD, Downloads tab, Photo Editor Undo/Redo + full clock sync + Export/Share, and `Replay Welcome Tour`.
- Improved performance with lazy virtualized masonry scrolling, `cacheWidth` thumbnail decoding, memoized catalog queries, and removed per-card `BackdropFilter`.
- Hardened Android manifest (`allowBackup="false"`, `maxSdkVersion="28"` storage permission, `enableOnBackInvokedCallback="true"`, `FileProvider`), ProGuard keep rules, and env-based release signing fallback.
- Expanded automated unit & widget test coverage.

## Development

```bash
flutter pub get
flutter analyze
flutter test

# Build split-ABI Android release APKs
flutter build apk --release --split-per-abi

# Build web release bundle
flutter build web --release
```

### Android Release Signing (Optional)

By default, CI and local release builds fall back to the debug signing config so anyone can compile and test safely. For Play Store / production signing, set `PRISMWALL_KEYSTORE_PATH`, `PRISMWALL_KEYSTORE_PASSWORD`, `PRISMWALL_KEY_ALIAS`, and `PRISMWALL_KEY_PASSWORD` in the environment (or provide `android/key.properties`).

## Attribution

Included photographic wallpapers (`assets/wallpapers/web_*.jpg`) are sourced from Wikimedia Commons and NASA/ESA/STScI under Public Domain, CC0, CC BY 2.0, or CC BY-SA 4.0 licenses.
