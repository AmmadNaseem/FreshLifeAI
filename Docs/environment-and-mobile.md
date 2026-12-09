# Environment configuration and mobile workflow

The root `.env` is the private source of runtime settings. `.env.example` lists
every supported setting. `freshlife/core/config.py` validates values and provides
development defaults. Environment variables override file values. Relative model
and dataset paths resolve from the project root. Layout and trained feature
definitions remain code rather than environment settings.

## Provider setup

The LangChain cloud extra is installed using:

```powershell
.venv\Scripts\python.exe -m pip install -e "apps/api[cloud]"
```

Add credentials locally to the root `.env`, choosing one provider:

```dotenv
FRESHLIFE_PLANNER_PROVIDER=groq
FRESHLIFE_GROQ_MODEL=openai/gpt-oss-20b
GROQ_API_KEY=<your key>
```

Or:

```dotenv
FRESHLIFE_PLANNER_PROVIDER=gemini
FRESHLIFE_GEMINI_MODEL=gemini-3.1-flash-lite
GEMINI_API_KEY=<your key>
```

Restart the backend after changes. Choose a model available to your free-tier
account; quotas and billing are provider-controlled. The app never automatically
switches to a paid provider. Check [Groq limits](https://console.groq.com/docs/rate-limits)
and [Gemini pricing](https://ai.google.dev/gemini-api/docs/pricing).

Both use LangChain's OpenAI-compatible chat wrapper and Pydantic structured output
within the existing LCEL pipeline. Only image-quality measurements go to the cloud
planner. The local SVM still handles produce/freshness classification. No other
orchestration framework is introduced.

`FRESHLIFE_PLANNER_FALLBACK_ENABLED=true` keeps uploads working when credentials
are missing or the provider fails. The report identifies `rules_fallback` rather
than pretending a cloud model ran. Set false to fail instead. Health exposes the
requested provider and key presence, never credentials. Actual cloud inference
requires valid keys and cannot be verified without them.

## Public configuration and mobile build

```powershell
.venv\Scripts\python.exe scripts\export_client_config.py
```

An explicit allowlist generates `apps/mobile/.env`, `apps/web/public/config.json`,
and the Angular proxy. No credentials are exported. Environment files and generated
web JSON are ignored by Git. Never pass the private root `.env` into Flutter.

```powershell
Set-Location apps\mobile
flutter run --dart-define-from-file=.env
```

From the root, `scripts/Build-Mobile.ps1` exports settings and builds the Samsung
ARM64 debug APK at `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
Install the updated APK to see new screens. Existing settings/history survive a
normal update. Camera/Gallery then work over Wi-Fi without USB forwarding.

Regenerate and rebuild clients after public configuration changes. Mobile Settings
overrides the default server without rebuilding. Angular start/build exports public
configuration automatically. The firewall helper reads host/port/subnet from the
root environment; rerun it as Administrator when changing network scope.

## Mobile storyboard

Three welcome pages lead to a Home dashboard with Camera, Gallery, Compare, and
History. Live capture retains scanner framing. Photos upload automatically into
an analysis view, followed by real quality measurements, produce/freshness,
confidence, planner provenance, completed steps, and storage guidance. Progress
is indeterminate until the result arrives; verification is never fabricated.
Uncertain results offer retake/gallery recovery. Comparisons abstain when
unreliable. Reports save to device History and can be copied as readable text.

Settings accepts an IP/URL and tests it before saving. Connect the phone to the
laptop hotspot, enter the server address, then Test & save. See
[hotspot testing](hotspot-testing.md).

Code is separated into `core/config`, `core/theme`, `controllers`, `repositories`,
`services`, `models`, `screens`, and reusable `widgets`. Network and persistence
dependencies are injectable. Example percentages and storage durations in the
storyboard are design references, not hardcoded predictions.
