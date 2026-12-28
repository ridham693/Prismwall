# PrismWall

Curated multi-style wallpaper sets, live mobile design studio, iOS-style lock screen customizer, and full gallery photo editor — built with Flutter.

- **Live Web App:** https://prismwall-gy3hhf5kia-as.a.run.app
- **Android APK Releases:** https://github.com/ridham693/Prismwall/releases/latest

## Features

- **2,134 Wallpapers (Minimal App Size)**
  - 12 bespoke 9:16 artworks across Minimalist, Abstract 3D, Anime, AMOLED/Cyber-Neon, Nature, and Botanical styles.
  - 18 deduplicated free-license / public-domain photographs & fine-art prints from Wikimedia Commons & NASA/ESA/STScI (including ukiyo-e, Monet, solar eclipse, iridescent macro, slot canyon, Tokyo night, volcano lava, and Taj Mahal sunrise).
  - 24 real perspective-projected interactive **3D wallpapers** across 6 scenes (*Cubes*, *Globe*, *Grid*, *Gyro*, *Crystal*, *Tunnel*) and 3 render styles (*Shaded*, *Wire*, *Glass*).
  - 1,000 original copyright-free anime-inspired wallpapers across 10 distinct mood sets (*Titan Horizon*, *Midnight Ledger*, *Cloud Shinobi*, *Grand Tide*, *Lantern Blade*, *Cursed Violet*, *Solar Ki*, *Wild Frontier*, *Brass Alchemy*, and *Shadow Monarch*).
  - 1,080 deterministic procedural wallpapers generated on-device across 10 general pattern styles and 24 palettes.
- **Interactive 3D Wallpaper Studio & Parallax**
  - Drag to orbit real 3D scenes in real time, switch render modes, palettes, zoom, glow, stars, and auto-spin — plus 3D touch parallax tilt on any wallpaper and crisp 1080×1920 PNG export.
- **Front Lock-Screen Clock, Time & Font Customizer**
  - 8 clock styles (including live **Analog** dial & **Neon** tube), 5 font families, **Live / 09:41 / Custom** time picker, 12h/24h, optional live seconds, size, opacity, alignment, effects (*Clean / Shadow / Glow / Glass*), date formats, custom greeting banner, lock widgets, and notch styles.
- **Full Gallery Photo Editor**
  - Import any photo from your gallery and customize it with 10 filter presets, 4×5 color grading (brightness, exposure, contrast, saturation, warmth, tint, fade), blur, dim, vignette, film grain, top scrim, color wash, tilt/flip controls, caption overlays, and 6 frame styles with live Before/After compare.
- **iOS-Style Lock Screen & Theme Studio**
  - 4 live app design themes (*Obsidian*, *AMOLED*, *Paper Studio*, *Botanical*), corner styles, grid densities, and clock tint controls.
- **Real Android Wallpaper Applying**
  - Native `MethodChannel` integration with Android's `WallpaperManager` supporting Home screen, Lock screen, and Pair Blur modes, plus saving rendered 1080×1920 PNGs to `Pictures/PrismWall`. *(iOS and Web browsers restrict direct system wallpaper changes and provide save/preview fallbacks.)*

## Android Downloads

Download the latest split-ABI APK from the [Releases](https://github.com/ridham693/Prismwall/releases/latest) page:

- `app-arm64-v8a-release.apk` — recommended for most modern Android phones
- `app-armeabi-v7a-release.apk` — older 32-bit ARM Android devices
- `app-x86_64-release.apk` — Android emulators and x86_64 tablets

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

## Attribution

Included photographic wallpapers (`assets/wallpapers/web_*.jpg`) are sourced from Wikimedia Commons and NASA/ESA/STScI under Public Domain, CC0, CC BY 2.0, or CC BY-SA 4.0 licenses.
