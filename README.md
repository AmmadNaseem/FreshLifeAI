# FreshLife AI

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
├── docs/                   # Architecture and operating notes
├── AgriFreshNETDataset/     # Existing local dataset, excluded from version control
├── Docs/                   # Existing proposal and presentation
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

Open <http://localhost:4200>. The development proxy forwards `/api` to port 8000.
For production, serve the built `dist/freshlife/browser` behind a same-origin reverse
proxy forwarding `/api` to FastAPI. Configure exact CORS origins for separate hosts.

## Flutter mobile

Install Flutter stable and the Android SDK. iOS builds require macOS and Xcode.

```powershell
cd apps/mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

`10.0.2.2` points to the host from an Android emulator. For a physical device, start
the API on `0.0.0.0` in your trusted development network and pass the computer's LAN
address. Production devices must use an HTTPS API URL. Android debug builds permit
local HTTP only via the debug manifest. Set camera/photo permissions in iOS settings
when requested. Android image-picker activity recovery is included.
Release signing must be configured with your own Android keystore / Apple signing
identity; no release build is signed with debug credentials.

## Vision and training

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

## LangChain orchestration

The processing stages are LCEL `RunnableLambda` objects composed with `|`:
inspect → plan/preprocess/extract/classify → verify/report. The default bounded planner
invokes a LangChain `StructuredTool` using measured quality; no API key is needed.
For optional LLM planning, install `apps/api[openai]` or `apps/api[anthropic]`, configure
`FRESHLIFE_PLANNER_PROVIDER`, `FRESHLIFE_LLM_MODEL`, and the provider key in your local
environment. The LLM uses `ChatPromptTemplate` and Pydantic structured output; it only
selects denoising/contrast operations. It cannot generate freshness labels, override
confidence gates, or call arbitrary tools. No LangGraph or other agent framework is used.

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
flutter test
```

## Interpreting results

`verified` means configured probability, margin and mirrored-image consistency checks passed; it does not establish
biological freshness or safety. Low-quality inputs request a retake, and uncertain
predictions withhold storage guidance. Unsupported objects can still receive a high
closed-set score: open-set detection requires separate out-of-distribution validation.
Use only one clearly visible supported item per image.

Brown-pixel fraction and edge density are whole-image measurements and include the
background. They are not localized defect detections. General storage advice is
bundled and links to FoodKeeper; it is not a live USDA retrieval integration or a
remaining-shelf-life estimate. Do not use this application to decide food safety.

Photos are not written by the API. Report metadata is kept in browser/device local
storage with a clear-history action. Web JSON downloads and print-to-PDF are available;
mobile reports can be copied as JSON. There is no shared user account or cloud history.

See [architecture and deployment notes](docs/architecture.md) for scaling boundaries.

See [validation results and environment limitations](docs/validation.md) for the
completed checks and full-data classical baseline results.

See [project structure and SOLID boundaries](docs/project-structure.md) for module ownership and the storyboard flow.
