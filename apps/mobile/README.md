# FreshLife AI mobile

Flutter Android/iOS client for the shared FreshLife FastAPI service.

The launcher and native splash use the custom FreshLife leaf/chip scanner mark,
including Android 12+ launch screens and iOS assets. See
[branding source and regeneration](assets/branding/README.md). Install a rebuilt APK
and fully close/reopen the app to see native icon or splash changes; hot reload
does not update them.

See [the project README](../../README.md) for API setup, model training and configuration.

See [environment and mobile workflow](../../Docs/environment-and-mobile.md) for the
new storyboard screens and Gemini/Groq setup. Export public configuration from the
project root before running Flutter. Provider keys belong only in the root `.env`.

```powershell
flutter pub get
flutter run --dart-define-from-file=.env
```

For cable-free use, start `scripts/Start-HotspotBackend.ps1` from the project root,
join the laptop's Windows hotspot, and use `http://192.168.137.1:8000` in **Connect**.
This is the default in new builds; the address is saved after **Test & save**.
An updated APK must be installed to see new UI changes. Daily image uploads require
only Wi-Fi; USB is not required for backend connectivity.
See [portable hotspot testing](../../docs/hotspot-testing.md) for the one-time setup.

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

Use `flutter analyze` and `flutter test` for validation. iOS compilation and signing
require macOS/Xcode. Configure your own production signing credentials for releases.

For a real device upload check while USB forwarding is active:

```powershell
flutter test integration_test/upload_test.dart -d <device-id>
```

The integration fixture is a banana image copied from the project's existing dataset
example. It checks transport and result delivery, not independent model accuracy.
