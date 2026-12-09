# FreshLife AI mobile

Flutter Android/iOS client for the shared FreshLife FastAPI service.

See [the project README](../../README.md) for API setup, model training and configuration.

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

The default address is for an Android emulator. Physical devices require a reachable
LAN address in development and an HTTPS endpoint in production. Camera/gallery
permissions are configured; image selection, comparison, local report history and
copying report JSON share the same backend schemas as the web app.

Use `flutter analyze` and `flutter test` for validation. iOS compilation and signing
require macOS/Xcode. Configure your own production signing credentials for releases.
