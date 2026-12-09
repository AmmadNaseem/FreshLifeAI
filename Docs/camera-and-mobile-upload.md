# Live camera and mobile upload — 10 December 2026

## Camera experience

The Angular upload component now opens a native modal with an actual video preview,
FreshLife framing corners, sweep animation and a capture button. It requests video
only, stops tracks on close/navigation/backgrounding, and invalidates pending camera
requests when the dialog is closed. Capture produces a bounded-size JPEG for the
existing upload/quality/assessment flow. Permission, missing-camera and unavailable
camera errors have controlled messages. Browser capture requires HTTPS or localhost.

Flutter now uses the camera plugin with audio disabled. Its dedicated camera screen
shows the same green studio frame and sweep, handles permission failures, releases
the controller on inactivity/disposal and reinitializes it on resume. The overlay
respects reduced-motion settings. A captured photo or gallery selection starts
single-image analysis automatically. While that still image is being analyzed, its
overlay is labeled `ANALYZING PHOTO`, rather than suggesting a live camera feed.

The sweep is a framing animation. Freshness is assessed on the captured image; no
continuous object detection or live freshness score is claimed.

## Upload failure and recovery

The connected Samsung is a physical Android device. The previous source default,
`10.0.2.2:8000`, addresses the host from an emulator. The API was listening only on
the computer's loopback interface and no USB forwarding was configured.

The default is now `127.0.0.1:8000` for USB development, with `adb reverse tcp:8000
tcp:8000` configured for the connected device. The app also has **Connect / Server
connection** to test and save another address, including an emulator preset and
manually entered Wi-Fi server. Wi-Fi requires a reachable LAN listener and firewall
configuration; production endpoints use HTTPS. USB forwarding must be repeated after
reconnecting the phone.

The mobile client reports timeouts, unreachable servers, non-JSON replies and server
validation failures explicitly. Failed local history writes no longer turn a successful
assessment into a misleading upload failure. Completed results are scrolled into view.

## Verification

- 11 mobile unit/widget tests passed, including gallery selection → upload → displayed
  report, request fields/address, server errors, timeout, empty image validation,
  overlay animation disposal and reduced motion.
- Flutter analyzer: no issues found. Dart formatting check passed.
- The real upload integration test passed on the connected Samsung over USB, using
  a dataset fixture and the running FastAPI classifier. This tests transport/result
  delivery, not independent model accuracy.
- Angular production build passed; changed web files were formatted with Prettier.
- The normal ARM64 Android debug APK was rebuilt and installed successfully on the
  connected Samsung using an update install, preserving application data. It replaced
  the temporary integration-test build.
- Live camera permission and framing on physical hardware still need interactive
  checking by the user. iOS build and a fresh SonarQube scan were not run.

The device test does not record camera footage or read personal gallery images.
Its fixture comes from the existing local banana dataset example.
