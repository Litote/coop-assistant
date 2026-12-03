# App icon

A wicker basket whose handle carries a sprout, on the app's green (`#2E7D32`).

The SVG files are the sources; the PNG files next to them are their 1024 px renderings
(e.g. `google-chrome --headless --screenshot` of a page showing the SVG at 1024 px).

| Source | Used for |
| --- | --- |
| `icon.svg` | rounded square: `web/favicon.png` (32 px), `web/icons/Icon-192.png`, `Icon-512.png` |
| `icon_full.svg` | full square, the platform rounds it: iOS, Android before 8, `web/icons/Icon-apple-180.png` |
| `icon_maskable.svg` | full square, basket within the 80 % safe circle: `web/icons/Icon-maskable-*.png` |
| `icon_foreground.svg` | transparent, basket within the 66/108 safe zone: Android adaptive icon foreground |

After changing them, render the PNG files again, then:

- Android and iOS: `dart run flutter_launcher_icons` (settings in `pubspec.yaml`). It also
  rewrites `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` in
  `ios/Runner.xcodeproj/project.pbxproj`: revert that file.
- Web: resize the PNG files to the sizes above.
