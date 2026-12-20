# FreshLife AI

https://freshlifeai.worldinformia.com/

A produce-quality research application with a FastAPI API, Angular web interface,
and Flutter Android/iOS client. Existing dataset and design documents remain in place.

## Layout

```text
FreshLifeAI/
├── apps/
│   ├── api/
│   │   ├── freshlife/        # api/, application/, domain/, core/, infrastructure/, ml/
│   │   ├── tests/           # Upload validation, abstention and API checks
│   │   └── pyproject.toml
│   ├── web/src/app/         # Angular core/, layout/, shared/, and lazy-loaded features/
│   └── mobile/lib/          # Flutter screens, API client and typed report adapter
├── artifacts/              # Trusted local model artifacts and evaluation metrics
├── AgriFreshNETDataset/     # Existing local dataset, excluded from version control
├── Docs/                   # Project manual (md/docx/pdf), proposal, slides, literature
└── Screens Flow/           # Existing design references
```

## API setup (PowerShell, from this directory)

Python 3.11+ and Node 20.19+ / 22.12+ are required; use an active supported Node LTS.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -e "apps/api[dev]"
Copy-Item .env.example .env
# A full-data classical artifact is already present locally. To rebuild it:
.\.venv\Scripts\python.exe -m freshlife.train --mode classical
.\.venv\Scripts\python.exe -m uvicorn freshlife.main:app --reload --host 127.0.0.1 --port 8000
```

OpenAPI: <http://127.0.0.1:8000/docs>. Health: <http://127.0.0.1:8000/api/v1/health>.
Restart the API after training; models are loaded once per worker. Without an artifact,
image quality still runs and classification returns `model_unavailable` explicitly.

## Angular web

```powershell
cd apps/web
npm install
npm start
```

`npm start` exports the public configuration from the root `.env`, then serves on
`FRESHLIFE_WEB_DEV_HOST:FRESHLIFE_WEB_DEV_PORT` (by default <http://127.0.0.1:4200>).
The development proxy forwards `/api` to `FRESHLIFE_WEB_PROXY_TARGET`. Runtime values
(API path, upload limit, history size, camera capture size and quality) are read from the
generated `public/config.json`; none are built into the bundle.
For production, serve the built `dist/freshlife/browser` behind a same-origin reverse
proxy forwarding `/api` to FastAPI. Configure exact CORS origins for separate hosts.

## Flutter mobile

Install Flutter stable and the Android SDK. iOS builds require macOS and Xcode.

```powershell
.\.venv\Scripts\python.exe scripts\export_client_config.py
cd apps/mobile
flutter pub get
flutter run --dart-define-from-file=.env
```

For portable cable-free testing, run `.\scripts\Start-HotspotBackend.ps1` from the
project root and join the laptop's Windows hotspot on the phone. The default mobile
address in new builds is `FRESHLIFE_MOBILE_API_BASE_URL` from the root `.env`.
Runtime mobile settings (timeouts, upload limit, photo size and quality, history size,
onboarding, scan animation, app name) come from the API at `GET /api/v1/client-config`
on every start and connection and are cached on the phone, so editing the root `.env`
and restarting the API updates installed apps without a rebuild. Every build-time key is
listed in `apps/mobile/.env.example`; the app refuses to start when a key is missing, so always pass `--dart-define-from-file=.env` (also in IDE run
configurations: Android Studio → Run → Edit Configurations → Additional run args).
The app's **Settings → Server connection** tests and saves the server address without rebuilding.
See [the project manual](Docs/FreshLifeAI-Manual.md) for environment configuration and the mobile app.
Build the updated Samsung APK with `.\scripts\Build-Mobile.ps1` from the project root.
See [hotspot testing and daily startup](Docs/FreshLifeAI-Manual.md#110-phone-on-the-laptop-hotspot-no-cable).
`10.0.2.2` points to the host from an Android emulator; enter its URL in Settings.
For Wi-Fi on a physical device, start
the API on `0.0.0.0` in your trusted development network and pass the computer's LAN
address. Production devices must use an HTTPS API URL. Android debug builds permit
local HTTP only via the debug manifest. Set camera/photo permissions in iOS settings
when requested. Android image-picker activity recovery is included.
Release signing must be configured with your own Android keystore / Apple signing
identity; no release build is signed with debug credentials.

The mobile camera and web **Open camera** button show a live preview with scanning
frame and sweep animation. Capture produces a photo for assessment; the animation
does not make freshness predictions. Web camera access requires HTTPS or localhost
and browser permission. Mobile gallery selection automatically starts single-image
analysis in a dedicated photo/report screen. See [mobile connection instructions](apps/mobile/README.md).

## Vision and training

The web and mobile apps include a **Classical vision course lab** covering the taught
enhancement, filtering, edge, corner, SIFT, HOG and two-frame optical-flow techniques.
See [course alignment, purposes and visual outputs](Docs/FreshLifeAI-Manual.md#44-classical-vision-course-lab).

The default baseline uses HSV histograms, uniform LBP texture and HOG gradients,
with standardized SVM features and group-separated sigmoid calibration. Training
uses the same deterministic preprocessing policy as inference. A held-out split
and calibration folds group augmentation filenames by original source; exact decoded
duplicates are removed globally. Metrics include accuracy, macro/per-class scores,
confusion matrix, abstention coverage and accuracy on accepted predictions.

For a fast training smoke test, use `--max-per-class 60 --output artifacts/sample.joblib`
so the small sample does not replace the full-data model. Small-sample confidence may
be too low to pass the reliability gate.

```powershell
# Install optional frozen foundation-model support (large downloads).
.\.venv\Scripts\python.exe -m pip install -e "apps/api[vision]"
# Accept the model license/access requirements on Hugging Face first.
.\.venv\Scripts\python.exe -m freshlife.train --mode hybrid --output artifacts/hybrid.joblib
# Set FRESHLIFE_FEATURE_MODE=hybrid and FRESHLIFE_MODEL_PATH=artifacts/hybrid.joblib.
```

DINOv3 uses `facebook/dinov3-vits16-pretrain-lvd1689m` via Hugging Face
`AutoImageProcessor` / `AutoModel`, with frozen CLS embeddings. `--mode dino` enables
deep features only; `--mode classical` enables the classical baseline. Train each
mode to separate artifact paths for ablation comparison. Model loading never accepts
an artifact path from an HTTP request. Only install trusted joblib artifacts.

## Merged public dataset

`scripts/build_merged_dataset.py` downloads public fresh/rotten fruit and vegetable
datasets (AgriFreshNET, FruitQ, FruitNet, the Mendeley fresh/rotten fruits set, VegQual
and three Kaggle sets), maps their labels to `<Freshness> <Produce>` folders
(Fresh, Semi fresh, Rotten), removes exact and near-duplicate pictures across sources,
leaves out classes below `FRESHLIFE_MERGE_MIN_IMAGES_PER_CLASS`, and writes
`manifest.csv` (source, licence, group, split), `summary.json` and `SOURCES.md` next to
the class folders. Sources and label words live in `scripts/merged_dataset/sources.json`;
settings are the `FRESHLIFE_MERGE_*` keys in `.env.example`.

```powershell
.\.venv\Scripts\python.exe -m pip install kagglehub   # only for the Kaggle sources
.\.venv\Scripts\python.exe scripts\build_merged_dataset.py --list
.\.venv\Scripts\python.exe scripts\build_merged_dataset.py            # download + merge
.\.venv\Scripts\python.exe scripts\build_merged_dataset.py --offline  # re-merge only
.\.venv\Scripts\python.exe -m pytest scripts\tests
```

Kaggle sources are skipped unless `KAGGLE_USERNAME` and `KAGGLE_KEY` are set in `.env`.
Check each licence in `SOURCES.md` before sharing the merged images.

## LangGraph agent

`POST /api/v1/assessments` runs an explicit LangGraph `StateGraph`
(`freshlife/application/pipeline.py`) whose nodes reach every adapter through a domain port:

```
inspect → produce_gate ─(not produce)→ stop (422)
        → quality ─(retake)→ finalize
        → plan → preprocess → classify ─(no model)→ finalize
        → verify ─(uncertain, attempts left)→ plan  (different preprocessing)
                 ─(verified or out of attempts)→ select → advise → finalize
```

When verification is uncertain the agent re-plans with a preprocessing variant it has
not tried, up to `FRESHLIFE_AGENT_MAX_ATTEMPTS` passes (1-4). The first verified pass
is reported; otherwise the most confident uncertain one. Every pass is returned in
`agent_trace` (plan, prediction, outcome, failed checks, selected), so the clients show
what the agent tried. The planner is an LLM (Gemini or Groq, configured in the private
root `.env`, install `apps/api[cloud]`) called through `ChatPromptTemplate` and
`with_structured_output`; it sees the plans already tried. Local rules are the
disclosed fallback when keys are missing or the provider fails; set
`FRESHLIFE_PLANNER_FALLBACK_ENABLED=false` to fail instead. The LLM only selects
denoising/contrast operations: it cannot produce freshness labels, override the
confidence gates, or call arbitrary tools.

## Blurred and badly exposed photos

Focus and brightness are measured on the produce, separated from a plain background
(the spoilage map's background thresholds), so a sharp item on a white background is
not mistaken for a blurred or overexposed photo. Focus uses the Crete-Roffet blur
effect (0 sharp, 1 blurred) plus an exposure-normalised Laplacian variance.

- Mild to moderate blur (`FRESHLIFE_BLUR_EFFECT_THRESHOLD` to
  `FRESHLIFE_BLUR_EFFECT_UNRECOVERABLE`) and exposure outside
  `FRESHLIFE_MIN/MAX_BRIGHTNESS` go to the planner, which can choose unsharp masking,
  Wiener or Richardson-Lucy deconvolution (`FRESHLIFE_SHARPEN_METHODS`) and gamma
  correction. When the result is uncertain the agent re-plans with the next method.
- Each attempt's quality is re-measured after preprocessing and listed in `agent_trace`.
- A retake is requested only for blur or exposure beyond the extreme bounds, or when
  every recovery attempt stays uncertain.

Measure the effect on held-out images blurred at several strengths:

```powershell
.\.venv\Scripts\python.exe -m freshlife.ml.blur_benchmark --manifest artifacts/comparison-dinov2-small/manifest.json
```

It compares no recovery, a single pass and the agent loop (accepted rate, accuracy,
rotten called fresh) and writes `artifacts/blur_benchmark.json` and `.md`.

## Grounded storage advice

`apps/api/knowledge/produce_storage.json` is a versioned knowledge base with one entry
per classifier class, read through the `StorageKnowledge` port. Shelf-life values are
copied from the USDA FSIS FoodKeeper data set (version 128), storage temperatures and
ethylene groups from FAO's recommended-storage table (after USDA Agriculture
Handbook 668), and rotten-produce handling from USDA FSIS "Molds on Food". Every
value names its source, and the response lists the citations used. Advice depends on
the predicted freshness: Fresh gives storage place, shelf life, ideal temperature and
keep-apart notes; Semi-fresh says to use it first; Rotten gives safety and disposal
steps instead of storage. With `FRESHLIFE_ADVICE_WRITER=llm` the planner provider
rewords the summary from those facts only; a reply that adds a number not in the
knowledge base, or fails, is replaced by the template wording.

## Validation

```powershell
.\.venv\Scripts\python.exe -m pytest apps/api/tests -q
.\.venv\Scripts\python.exe -m ruff check apps/api
cd apps/web
npm run format:check
npm run build
cd ../mobile
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --dart-define-from-file=.env
```

## Interpreting results

`verified` means configured probability, margin and mirrored-image consistency checks passed; it does not establish
biological freshness or safety. Low-quality inputs request a retake, and uncertain
predictions withhold storage guidance. Unsupported objects can still receive a high
closed-set score: open-set detection requires separate out-of-distribution validation.
Use only one clearly visible supported item per image.

Brown-pixel fraction and edge density are whole-image measurements and include the
background. They are not localized defect detections. Storage advice comes from the bundled,
versioned knowledge base; it is not a live USDA lookup or a remaining-shelf-life
estimate for this particular item. Do not use this application to decide food safety.

Photos are not written by the API. Report metadata is kept in browser/device local
storage with a clear-history action. Web JSON downloads and print-to-PDF are available;
mobile reports can be copied as readable text. There is no shared user account or cloud history.

See [architecture and technologies](Docs/FreshLifeAI-Manual.md#3-architecture-and-technologies) for the API, web and mobile structure.

See [model results and validation](Docs/FreshLifeAI-Manual.md#5-model-results-and-validation) for the
completed checks and model comparison.

The full manual (how to run everything, problem, architecture, end-to-end flow, results and
troubleshooting) is [Docs/FreshLifeAI-Manual.md](Docs/FreshLifeAI-Manual.md), also exported as
[Word](Docs/FreshLifeAI-Manual.docx) and [PDF](Docs/FreshLifeAI-Manual.pdf).
