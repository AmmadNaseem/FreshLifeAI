# FreshLife AI mobile

Flutter Android/iOS client for the shared FreshLife FastAPI service.

The launcher and native splash use the custom FreshLife leaf/chip scanner mark,
including Android 12+ launch screens and iOS assets. See
[branding source and regeneration](assets/branding/README.md). Install a rebuilt APK
and fully close/reopen the app to see native icon or splash changes; hot reload
does not update them.

## Architecture

The app follows Flutter's recommended MVVM architecture, organised feature-first:

```text
lib/
  app/            FreshLifeApp, go_router routes, start-up session (splash / welcome / workspace)
  core/           config, theme, HTTP transport (ApiClient, ApiFailure), preferences
  shared/widgets/ reusable presentation widgets
  features/<name>/
    data/         repositories (and services) – the source of truth
    domain/       immutable freezed models for every API response
    ui/           ViewModel (Riverpod Notifier) + View (widgets that only render state)
```

Features: `workspace` (tab shell and Home), `assessment` (single-photo analysis and
report), `comparison`, `history`, `connection` (Settings / server address),
`onboarding`, `course_lab` and `capture` (live camera and gallery picker).
Riverpod provides dependency injection: tests override `apiClientProvider`,
`serverProbeFactoryProvider` or a repository provider instead of passing objects
through constructors.

Models and view states use `freezed`/`json_serializable`. The generated
`*.freezed.dart` and `*.g.dart` files are checked in; after changing a model run:

```powershell
dart run build_runner build
```

See [the project README](../../README.md) for API setup, model training and configuration.

See [the project manual](../../Docs/FreshLifeAI-Manual.md) (sections 1.9 and 3.4) for the
mobile workflow, screens and Gemini/Groq setup. Export public configuration from the
project root before running Flutter. Provider keys belong only in the root `.env`.

```powershell
flutter pub get
flutter run --dart-define-from-file=.env
```

For cable-free use, start `scripts/Start-HotspotBackend.ps1` from the project root,
join the laptop's Windows hotspot, and use the hotspot address
(`FRESHLIFE_MOBILE_API_BASE_URL` in the root `.env`) in **Connect**.
This is the default in new builds; the address is saved after **Test & save**.
An updated APK must be installed to see new UI changes. Daily image uploads require
only Wi-Fi; USB is not required for backend connectivity.
See [phone on the laptop hotspot](../../Docs/FreshLifeAI-Manual.md#110-phone-on-the-laptop-hotspot-no-cable) for the one-time setup.

For optional USB testing, enter `http://127.0.0.1:8000` in Settings and run
`adb reverse tcp:8000 tcp:8000`. For an emulator, enter `http://10.0.2.2:8000`, or pass
`--dart-define=API_BASE_URL=http://10.0.2.2:8000` when running Flutter.

For Wi-Fi, start FastAPI on `0.0.0.0` in a trusted development network and enter your
computer's LAN address in **Settings → Server connection**. The phone and computer must share a network,
and the firewall must allow the API port. Production endpoints must use HTTPS.

**Camera** opens a live preview with framing corners and a sweeping scan line.
Capture starts single-image analysis automatically. **Gallery** also analyzes the
selected image automatically; comparisons wait for both images and the Compare action.
The report is brought into view when complete. Camera permission is required; audio
is disabled. The visual sweep is framing guidance, not continuous freshness detection.
The camera is released when leaving the screen or putting the application in the background.

Connection, server validation and timeout failures are shown separately from local
history-save problems. Server settings are saved on the device only after a successful
health check. Images are still not retained by the API.

Runtime settings come from the API (`GET /api/v1/client-config`) on every start and
connection and are cached on the device (`ClientConfig`, `clientConfigProvider`), so a
change in the root `.env` needs an API restart, not a rebuild. `apps/mobile/.env`
(documented in `.env.example`, generated from the root `.env`) holds the default server
address and the first-launch bootstrap. There are no built-in fallbacks: the app stops at
startup and names any missing key. Pass `--dart-define-from-file=.env` to `flutter run`, `flutter build` and
`flutter test`, including in IDE run configurations.

Use `flutter analyze` and `flutter test --dart-define-from-file=.env` for validation. iOS compilation and signing
require macOS/Xcode. Configure your own production signing credentials for releases.

For a real device upload check while USB forwarding is active:

```powershell
flutter test integration_test/upload_test.dart -d <device-id> --dart-define-from-file=.env
```

The integration fixture is a banana image copied from the project's existing dataset
example. It checks transport and result delivery, not independent model accuracy.
