# Brand masters

Approved logo rasters for ApplyUni (Brand Book v2.0). Don't edit them in place. Never re-export
the logo from a PDF or a screenshot (brand book §11, §19).

| File                               | What it is                                                     |
| ---------------------------------- | -------------------------------------------------------------- |
| `applyuni_logo_fullcolour_1024.png` | Full-colour lockup (feather + navy wordmark), 1024×374, for light backgrounds. |
| `applyuni_logo_reverse_1024.png`    | Reverse lockup (feather in colour, white wordmark), 1024×374, for navy `#182841`. |
| `applyuni_feather_mark_560.png`     | Feather mark alone, 560×459, for icons and avatars.            |

`applyuni_logo_reverse_1024.png` was derived from the full-colour 1024 export by turning only the
wordmark's navy pixels white, as brand book §10 describes for the reverse version. Maro approved
it on 2026-10-23. Swap it for an official reverse export if one becomes available.

## Platform assets

The native splash screens, app icons and in-app logo were generated from these masters with a
local Pillow script (not a project dependency). Each master is cropped to its alpha bounds and
downscaled with Lanczos. Outputs:

- Android below 12 splash: `drawable-*/splash_logo.png`, the reverse lockup 200 dp wide
  (200–800 px), on `@color/splash_background`.
- Android 12+ splash: `drawable-*/splash_icon.png`, the feather on a transparent 288 dp canvas
  (288–1152 px), inside the 192 dp circle.
- Android adaptive icon: `mipmap-*/ic_launcher_foreground.png`, the feather on a transparent
  108 dp canvas (108–432 px), inside the 66 dp safe zone, over `@color/ic_launcher_background`.
- Android legacy icon: `mipmap-*/ic_launcher.png`, the feather on a navy rounded square, 48 dp
  (48–192 px).
- iOS app icon: `AppIcon.appiconset/*.png`, the feather on full-bleed navy, opaque RGB, 20–1024 px
  as listed in its `Contents.json`.
- iOS splash: `LaunchImage.imageset/LaunchImage{,@2x,@3x}.png`, the reverse lockup at
  200×69 pt (200/400/600 px), on a navy `LaunchScreen.storyboard`.
- Root NavBar logo: `assets/images/brand/{,2.0x/,3.0x/}applyuni_logo_fullcolour.png`, the
  full-colour lockup at 140×49 logical px (140/280/420 px), for the light NavBar.
