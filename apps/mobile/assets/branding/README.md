# FreshLife launch branding

`freshlife-mark.png` is the original transparent artwork generated with the built-in
image-generation tool. The launcher, native splash, and Flutter loading view use the
same leaf/chip/scanner identity on the app's forest-green background.

Regenerate platform resources from `apps/mobile`:

```powershell
flutter pub get
dart run tool/prepare_brand_assets.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

`flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` are the source of
platform branding configuration. Native resources are committed so normal builds
do not require regeneration. The splash generator is pinned to 2.4.7 because 2.4.8
requires a newer `meta` version than the installed Flutter SDK permits.

The preparation tool only scales/pads and composites the original artwork; it does
not redraw the mark. Android adaptive icons and Android 12 splash images have extra
safe space for launcher masking. iOS icons have an opaque background. The Flutter
loading view lasts only while local settings initialize; no artificial startup delay
is added. Native changes require installing a rebuilt APK and cold-launching it.

## Original generation prompt

Use case: logo-brand. Create a polished mobile app brand mark for FreshLife AI, an intelligent fruit and vegetable quality scanner. Asset type: one square 1024x1024 foreground logo, truly transparent background. Subject: a bold, elegant pair of luminous lime-green leaves whose negative space suggests a tiny AI microchip/scan sensor, enclosed by four restrained scanner corner brackets and two small circuit nodes. Minimal geometric, vector-like silhouette, premium futuristic botanical aesthetic. Palette lime #CEFA84, emerald #53D99A, subtle ivory highlight. Designed to sit on very dark forest-green #071C18. Center all meaningful artwork within the middle 60% of the canvas, leaving generous transparent safe margins for Android adaptive icon masks. Crisp smooth edges, simple shapes legible at 48px. A little dimensional light is fine but no sprawling glow. No text, letters, numbers, words, gradients in the background, phone mockup, border tile, Flutter logo, or watermark. Deliver just the isolated original leaf-and-AI scanner symbol with transparency.
