# Release artwork — Apply Uni 1.0 (spec 010)

Store and launch artwork, made from the brand masters in `../brand/` (feather mark and the full-colour and reverse lockups) with a Pillow script, plus an HTML render for the feature graphic. Built by Claude on 2026-12-15. Review them before release; the brand masters themselves were not changed.

Decisions (Maro, 2026-12-15): navy icon as today; white launch screen with the full-colour logo; Play feature graphic with logo, tagline and two phones, in EN and AR; extra Android monochrome, iOS dark/tinted and Play 512 icons.

## App icon

| File | Size | Format | Use |
|---|---|---|---|
| `app-icon/ios/AppIcon-1024.png` | 1024×1024 | RGB, **no alpha** | App Store / iOS app icon (Any appearance). Feather on full-bleed navy `#182841`, 56% wide, same as the icon the app ships today. No rounded corners: iOS applies the mask. |
| `app-icon/ios/AppIcon-1024-dark.png` | 1024×1024 | RGBA, transparent background | iOS 18 Dark appearance. The system draws its dark background behind it. |
| `app-icon/ios/AppIcon-1024-tinted.png` | 1024×1024 | RGB, grayscale on black | iOS 18 Tinted appearance. The system tints the grey levels. |
| `app-icon/play/play-icon-512.png` | 512×512 | 32-bit PNG, opaque | Play Console high-res icon. Full square, no rounded corners or shadow: Play applies its own mask. |

## Android adaptive icon

432×432 px = 108 dp at xxxhdpi. The feather is 46% of the canvas, so it fits inside the 66 dp safe circle on every launcher mask. The `_1024` files are larger masters with the same layout, for generating other densities.

| File | What it is |
|---|---|
| `app-icon/android/ic_launcher_foreground.png` (+ `_1024`) | Foreground layer: the feather on transparent. |
| `app-icon/android/ic_launcher_background.png` | Background layer: solid navy `#182841`. In code, keep using the colour `@color/ic_launcher_background` instead of the PNG. |
| `app-icon/android/ic_launcher_monochrome.png` (+ `_1024`) | Monochrome layer for Android 13+ themed icons: a white feather silhouette on transparent. Add it to `mipmap-anydpi-v26/ic_launcher.xml` as `<monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>`. |

`previews/icon-previews.png` shows them masked: iOS, iOS dark, iOS tinted, Android circle and Android themed.

## Launch / splash

White background (`#FFFFFF`) with the full-colour logo. **This changes the current navy launch screen**: when the app adopts it, update `splash_background` (Android), the `LaunchScreen.storyboard` background (iOS) and the splash images, and check that the Welcome screen (white) follows without a flash.

| File | Size | Use |
|---|---|---|
| `splash/splash-logo.png`, `@2x`, `@3x` | 200 / 400 / 600 px wide | iOS `LaunchImage` (200 pt wide, centred). |
| `splash/splash-logo-800.png` | 800 px wide | Android below 12: 200 dp wide at xxxhdpi; scale down for lower densities. |
| `splash/android12-splash-icon.png` | 1152×1152 | Android 12+ splash icon: 288 dp canvas at xxxhdpi, feather inside the 192 dp circle (the wordmark would be clipped there, so 12+ shows the feather only). `windowSplashScreenBackground` = white. |
| `splash/preview-*.png` | phone sizes | How each launch screen looks. Not for use in the app. |

Dark mode: the launch screen stays white (the navy wordmark needs a light background). If a dark launch screen is wanted later, use `../brand/applyuni_logo_reverse_1024.png` on navy.

## Play feature graphic

| File | Size | Format |
|---|---|---|
| `feature-graphic/feature-graphic-en.png` | 1024×500 | 24-bit PNG, no alpha |
| `feature-graphic/feature-graphic-ar.png` | 1024×500 | 24-bit PNG, no alpha |

Navy with a raspberry glow, the reverse logo, and the tagline:
- EN: “Find your programme. Apply with a counsellor by your side.” / “Malaysian universities and programmes in one app.”
- AR: “اختر برنامجك وقدّم ومستشارك معك.” / “جامعات ماليزيا وبرامجها في تطبيق واحد.”

The phones show P.1 (programme details) and MA.2 (application details) from the design exports, with demo data only. Use the EN graphic on the en-US listing and the AR graphic on the ar listing (`fastlane/metadata/android/<locale>/images/featureGraphic.png`). If the screens change before release, the graphic needs re-rendering.
