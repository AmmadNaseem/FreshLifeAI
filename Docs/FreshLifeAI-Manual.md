# FreshLife AI — Project Manual

FreshLife AI tells you, from one photo, which fruit or vegetable you are holding, whether it is
**Fresh**, **Semi-fresh** or **Rotten**, where on the item the spoilage is, and how to store or
handle it. It is a computer-vision course project with three apps that share one backend:

- **API**: FastAPI + LangGraph agent + OpenCV / scikit-learn / PyTorch (`apps/api`)
- **Web**: Angular (`apps/web`)
- **Mobile**: Flutter for Android and iOS (`apps/mobile`)

This manual replaces the separate notes that used to live in `Docs/` (architecture, project
structure, environment and mobile, camera upload, hotspot testing, course lab, model comparison
and validation). Everything still accurate from them is folded in here.

## Contents

1. [Run everything locally on Windows](#1-run-everything-locally-on-windows)
2. [Problem statement](#2-problem-statement)
3. [Architecture and technologies](#3-architecture-and-technologies)
4. [How it works end to end](#4-how-it-works-end-to-end)
5. [Model results and validation](#5-model-results-and-validation)
6. [Configuration reference](#6-configuration-reference)
7. [Troubleshooting](#7-troubleshooting)
8. [Limitations and responsible use](#8-limitations-and-responsible-use)

---

## 1. Run everything locally on Windows

All commands are PowerShell, run from the project root
(`...\ComputerVision\Project\FreshLifeAI`) unless a step says otherwise.

### 1.1 Prerequisites

| Tool | Version | Used for |
| --- | --- | --- |
| Python | 3.11 or newer | API, training, notebooks |
| Node.js | 20.19+ or 22.12+ (an active LTS) | Angular web app |
| Flutter SDK (stable) | Dart SDK ^3.13 | Mobile app |
| Android Studio + Android SDK | current | Building / installing the Android APK |
| Ollama (optional) | current | Local vision model fallback (`qwen3-vl:4b`) |
| NVIDIA GPU + CUDA PyTorch (optional) | — | Faster DINOv2, CLIP and heatmap; CPU also works |

iOS builds need macOS and Xcode; everything else runs on Windows.

### 1.2 Python environment and API install

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -e "apps/api[dev,cloud,vision]"
```

The extras are:

| Extra | Installs | Needed for |
| --- | --- | --- |
| *(base)* | FastAPI, uvicorn, OpenCV, scikit-learn, scikit-image, LangChain core, LangGraph | Always |
| `dev` | pytest, httpx, ruff | Tests and lint |
| `cloud` | langchain-openai (OpenAI-compatible client) | Groq / Gemini / Ollama planner and vision model |
| `vision` | torch, transformers, huggingface-hub | DINOv2 features, CLIP gate, RAG embeddings |
| `notebook` | Jupyter kernel, matplotlib, pandas | Training notebooks in `notebooks/` |

The deployed model is a **hybrid** (classical + DINOv2) model, so `vision` is required to run it.

### 1.3 Configuration (`.env`)

```powershell
Copy-Item .env.example .env
```

Then edit `.env`. Every key in `.env.example` is required (only API keys and `HF_TOKEN` may be
empty); the API refuses to start and names each missing or invalid key. Nothing is hard-coded in
the apps: URLs, ports, thresholds, timeouts and model names all come from `.env`.

Values to set for the current deployed model (copied from
`artifacts/comparison-dinov2-small/tuning/deployment.env`):

```dotenv
FRESHLIFE_FEATURE_MODE=hybrid
FRESHLIFE_MODEL_PATH=artifacts/comparison-dinov2-small/tuning/best.joblib
FRESHLIFE_DINO_MODEL=facebook/dinov2-small
FRESHLIFE_DINO_REVISION=ed25f3a31f01632728cabb09d1542f84ab7b0056
```

> `.env.example` still lists the older DINOv3 model name. DINOv3 is gated on Hugging Face and is
> **not** used by the deployed model; DINOv2-small is public and needs no token.

API keys (fill in `.env` only, never commit them):

```dotenv
GROQ_API_KEY=...        # planner (free tier is enough)
GEMINI_API_KEY=...      # vision model for unknown produce
OLLAMA_API_KEY=ollama   # any non-empty value; Ollama ignores it
```

Without keys the app still works: the planner falls back to local rules
(`FRESHLIFE_PLANNER_FALLBACK_ENABLED=true`, reported as `rules_fallback`) and the unknown-produce
branch abstains instead of estimating.

### 1.4 Ollama and the local vision model (optional, recommended)

Ollama is the local fallback when the cloud vision model is overloaded (for example HTTP 503) or
has no quota. The photo never leaves the laptop.

```powershell
ollama pull qwen3-vl:4b
ollama list
```

In `.env`:

```dotenv
FRESHLIFE_VISION_PROVIDER=gemini
FRESHLIFE_VISION_MODEL=gemini-3.1-flash-lite
FRESHLIFE_VISION_FALLBACK_PROVIDER=ollama
FRESHLIFE_VISION_FALLBACK_MODEL=qwen3-vl:4b
FRESHLIFE_OLLAMA_BASE_URL=http://localhost:11434/v1
```

Set `FRESHLIFE_VISION_PROVIDER=ollama` to use only the local model.

### 1.5 Build the RAG storage-advice index (once)

The storage advice for produce outside the trained classes is retrieved from an embedded index
of the FoodKeeper, FAO and FSIS sources in `apps/api/knowledge/sources/`:

```powershell
.\.venv\Scripts\python.exe -m freshlife.ml.knowledge_index
```

This writes `artifacts/rag/storage_index.json` using the pinned local embedding model
`BAAI/bge-small-en-v1.5`. Rebuild it only when the source files or embedding settings change.

### 1.6 Start the backend and web app (one command)

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-Dev.ps1
```

`Start-Dev.ps1`:

1. Exports the public client configuration (`apps/mobile/.env`, `apps/web/public/config.json`,
   Angular proxy) from the root `.env` — no secrets are exported.
2. Opens a window running `Start-HotspotBackend.ps1` (turns on the Windows hotspot, then serves the
   API on `127.0.0.1:8000` **and** `192.168.137.1:8000`).
3. Opens a window running the Angular dev server (`npm install` on first run, then `npm start`).

It prints the addresses:

- API docs (PC): <http://127.0.0.1:8000/docs>
- Health: <http://127.0.0.1:8000/api/v1/health>
- Web app: <http://127.0.0.1:4200>
- Phone: `http://192.168.137.1:8000` (join the laptop hotspot)

Use `-NoWeb` to start only the backend. Close the windows (or Ctrl+C) to stop.

### 1.7 Backend only

```powershell
.\scripts\Start-HotspotBackend.ps1
```

or, without the hotspot (PC and web only):

```powershell
.\.venv\Scripts\python.exe -m uvicorn freshlife.main:app --reload --host 127.0.0.1 --port 8000
```

`python -m freshlife.local_server` is the entrypoint the hotspot script uses. It binds only
`FRESHLIFE_LOCAL_HOST` and `FRESHLIFE_HOTSPOT_HOST`, so the API is not exposed on other network
adapters. Starting it again while FreshLife is already running reports **already running**.

Models load once per worker at start-up: **restart the API after changing `.env` or retraining.**

### 1.8 Web app (Angular)

```powershell
Set-Location apps\web
npm install
npm start
```

`npm start` exports the public config and serves on `FRESHLIFE_WEB_DEV_HOST:FRESHLIFE_WEB_DEV_PORT`
(default <http://127.0.0.1:4200>), proxying `/api` to `FRESHLIFE_WEB_PROXY_TARGET`. Runtime values
(API path, upload limit, history size, camera size/quality) are read from `public/config.json` at
runtime, not compiled into the bundle.

Production build: `npm run build`, then serve `dist/freshlife/browser` behind a same-origin reverse
proxy that forwards `/api` to FastAPI (or set exact `FRESHLIFE_CORS_ORIGINS`).

The browser camera needs HTTPS or `localhost` and the user's permission.

### 1.9 Mobile app (Flutter)

Run on a connected device or emulator:

```powershell
.\.venv\Scripts\python.exe scripts\export_client_config.py
Set-Location apps\mobile
flutter pub get
flutter run --dart-define-from-file=.env
```

Always pass `--dart-define-from-file=.env` (also in IDE run configurations: Android Studio → Run →
Edit Configurations → Additional run args). The app refuses to start when a build-time key is
missing; every key is listed in `apps/mobile/.env.example`. Never pass the private root `.env` to
Flutter.

Build the Android APK (ARM64 debug) from the project root:

```powershell
.\scripts\Build-Mobile.ps1
```

Output: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`. Install it with
`flutter install` or `adb install -r <apk>`; an update install keeps settings and history.

Only the default server address is built into the app. All other mobile settings (timeouts, upload
limit, photo size/quality, history size, onboarding, scan animation, app name) are downloaded from
`GET /api/v1/client-config` on every start and cached, so editing `.env` and restarting the API
updates installed apps without a rebuild.

Release signing must use your own Android keystore / Apple identity; debug credentials are never
used for release builds. Android debug builds allow local HTTP; production must use HTTPS.

### 1.10 Phone on the laptop hotspot (no cable)

1. On the laptop: `.\scripts\Start-HotspotBackend.ps1` (or `Start-Dev.ps1`).
2. On the phone: join the laptop's Windows Mobile hotspot.
3. In the app: **Settings → Server connection**, choose the **Laptop hotspot** preset or enter
   `http://192.168.137.1:8000`, then **Test & save**.
4. Check from the phone's browser if needed: `http://192.168.137.1:8000/api/v1/health`.

One-time firewall rule on a new laptop (Administrator PowerShell):

```powershell
.\scripts\Set-HotspotFirewall.ps1
```

It allows TCP `FRESHLIFE_API_PORT` only to `FRESHLIFE_HOTSPOT_HOST` from
`FRESHLIFE_HOTSPOT_SUBNET` (default `192.168.137.1` from `192.168.137.0/24`). Rerun it if you
change these values.

The helper turns off Windows' automatic hotspot shutoff so the address stays available; turn the
hotspot off yourself when finished. No router, VPN or port forwarding is needed. If Android reports
"no Internet", choose **Stay connected**.

Other presets in the connection dialog:

| Preset | Address | Notes |
| --- | --- | --- |
| Laptop hotspot | `http://192.168.137.1:8000` | Default in new builds |
| USB / localhost | `http://127.0.0.1:8000` | Run `adb reverse tcp:8000 tcp:8000` after each reconnect |
| Android emulator | `http://10.0.2.2:8000` | Emulator's alias for the host PC |
| Manual | any URL | Other Wi-Fi: the API must listen on that LAN address and the firewall must allow it |

### 1.11 Tests and checks

```powershell
.\.venv\Scripts\python.exe -m pytest apps/api/tests -q
.\.venv\Scripts\python.exe -m ruff check apps/api
.\.venv\Scripts\python.exe -m ruff format --check apps/api

Set-Location apps\web
npm run format:check
npm run build

Set-Location ..\mobile
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --dart-define-from-file=.env
```

The backend suite has 175 tests (upload validation, agent graph, blur recovery, produce gate,
open-set, RAG, spoilage map, planner, config, architecture boundaries, local server, tuning).

### 1.12 Training and research (optional)

The trained models are already in `artifacts/`. To reproduce them:

```powershell
.\.venv\Scripts\python.exe -m pip install -e "apps/api[vision,notebook]"
.\.venv\Scripts\python.exe scripts\run_training_notebook.py
```

This runs `notebooks/model_comparison.ipynb` (classical, DINOv2-small and hybrid SVMs) and writes
to `artifacts/comparison-dinov2-small/`. Other entry points:

| Command | Purpose |
| --- | --- |
| `python -m freshlife.train --mode classical` | Train a single mode (`classical`, `dino`, `hybrid`); use `--output` for a separate artifact and `--max-per-class 60` for a smoke test |
| `python -m freshlife.ml.benchmark --stage all` | Classical / DINO / hybrid comparison on frozen splits (`--activate` writes the winner to `.env`) |
| `python -m freshlife.ml.tuning` | Hyper-parameter search that produced `tuning/best.joblib` |
| `python -m freshlife.ml.open_set --features artifacts/comparison-dinov2-small --unknown artifacts/open_set/unknown` | Calibrate open-set thresholds |
| `python -m freshlife.ml.unknown_eval` | Evaluate the unknown-produce branch |
| `python -m freshlife.ml.blur_benchmark --manifest artifacts/comparison-dinov2-small/manifest.json` | Blur recovery benchmark |
| `python -m freshlife.ml.colour_check` | Calibrate the discolouration limit for Fresh |
| `python -m freshlife.ml.crop_experiment` | Compare `centre` vs `produce` model-input crop |
| `python -m freshlife.ml.knowledge_index` | Build the RAG index |

Research notebooks (`notebooks/research_0*.ipynb`) are experiments only and do not change the app.
Only load trusted `.joblib` artifacts; the API never accepts a model path from a request.

---

## 2. Problem statement

Households, small shops and markets throw away large amounts of fruit and vegetables, partly
because people cannot judge freshness consistently and do not know how to store each item. Visual
inspection is subjective, and generic "best before" rules ignore the state of the actual item.

FreshLife AI addresses this with a photo-based assistant that:

1. Recognises the produce and grades it as **Fresh / Semi-fresh / Rotten** (8 trained kinds:
   banana, bitter melon, cucumber, eggplant, orange, papaya, pineapple, tomato — 24 joint classes,
   trained on the AgriFreshNET dataset).
2. Refuses to guess when it is unsure: it abstains, asks for a retake, or says the item is outside
   what it was trained on, instead of returning a confident wrong label.
3. Shows **where** it sees spoilage (heatmap and outlined spots), so the result can be checked.
4. Gives **cited** storage, shelf-life and safety advice from USDA FoodKeeper, FAO and USDA FSIS.
5. Recovers blurred or badly exposed phone photos automatically before asking for a retake.
6. Demonstrates the classical computer-vision techniques taught in the course (course lab).

It is a research and teaching tool, not a food-safety device (see section 8).

---

## 3. Architecture and technologies

### 3.1 System overview

```text
 ┌───────────────┐   ┌────────────────┐
 │ Angular web   │   │ Flutter mobile │
 │ (browser)     │   │ (Android/iOS)  │
 └──────┬────────┘   └───────┬────────┘
        │ /api/v1 (multipart, JSON)
        ▼                    ▼
 ┌─────────────────────────────────────────────────────────┐
 │ FastAPI  (apps/api/freshlife)                           │
 │  api/  →  application/ (LangGraph agent, policies)      │
 │            │  domain/ports                              │
 │            ▼                                            │
 │  infrastructure/: vision (OpenCV, CLIP, DINOv2),        │
 │   ml (SVM), agents (LLM planner, vision model, writer), │
 │   knowledge (JSON KB, RAG index)                        │
 └───────┬──────────────────────┬──────────────────────────┘
         │                      │
   artifacts/ (models,     Groq / Gemini (cloud LLMs)
   RAG index, stats)       Ollama qwen3-vl:4b (local)
```

One deployable API (a modular monolith), one web app, one mobile app. Images are processed in
memory and never written to disk by the API. Reports are stored only on the device/browser.

### 3.2 API — hexagonal architecture (ports and adapters)

```text
apps/api/freshlife/
├── api/                    # Driving adapter: FastAPI
│   ├── app.py              # App factory, middleware, lifespan (models load once)
│   ├── dependencies.py     # Typed dependency providers
│   ├── uploads.py          # Upload policy: size, pixels, format, bounded concurrency
│   └── v1/routes.py, client_config.py
├── application/            # Use cases, no framework imports
│   ├── pipeline.py         # LangGraph agent (StateGraph)
│   ├── policy.py, verification.py, open_set.py, identify.py
│   ├── advice.py, retrieval_advice.py, explain.py, produce.py, inspection.py
├── domain/
│   ├── models.py           # Pydantic result models (Assessment, Prediction, ...)
│   ├── ports.py            # Predictor, Planner, ImageProcessor, ProduceGate, VisionDescriber,
│   │                       # SpoilageExplainer, StorageRetriever, ... contracts
│   └── planning.py
├── core/
│   ├── config.py           # pydantic-settings, validates every .env key
│   └── bootstrap.py        # Composition root: picks the concrete adapters
├── infrastructure/         # Driven adapters
│   ├── vision/             # OpenCV processing, restoration, features, CLIP gate,
│   │                       # open-set scorers, spoilage map, course lab, inspector
│   ├── ml/classifier.py    # Trusted joblib SVM bundle
│   ├── agents/             # LLM planner, vision describer, advice writer, prompts
│   └── knowledge/          # JSON knowledge base, RAG corpus and index, vocabulary
├── ml/                     # Offline training, benchmarks, calibration, index build
├── main.py                 # ASGI entrypoint (freshlife.main:app)
├── local_server.py         # Hotspot + loopback server
└── train.py                # Training CLI
```

Rules (enforced by `tests/test_architecture.py`): `application` and `domain` never import FastAPI,
joblib, OpenCV or concrete adapters; they depend only on ports. The composition root owns the
choices, so a new classifier, planner or LLM provider is added by writing an adapter, not by
changing the workflow. Inference runs in a threadpool, bounded per worker by
`FRESHLIFE_INFERENCE_CONCURRENCY`.

**Endpoints** (`/api/v1`, OpenAPI at `/docs`):

| Method | Path | Purpose |
| --- | --- | --- |
| POST | `/assessments` | Full agent assessment of one photo (`file`) |
| POST | `/comparisons` | Assess and rank several photos |
| POST | `/inspections` | Preview-only OpenCV inspection (HSV/Lab, LBP, edges, masks, histograms) |
| POST | `/course-lab` | Classical CV demonstrations (`file`, optional `second` frame) |
| GET | `/health` | Model readiness, mode, providers configured (never secrets) |
| GET | `/client-config` | Public runtime settings for the mobile app |

### 3.3 Web — Angular standalone, feature-first, signal stores

```text
apps/web/src/app/
├── core/          # api/ (ApiService — all HTTP goes through it), models/, services/
│                  # (history, export, health, error mapping)
├── layout/        # Workspace shell and navigation
├── shared/        # components/ (upload, camera, report, icons), state/
├── features/      # landing, dashboard, analysis, comparison, reports, history, course-lab
└── app.routes.ts  # Lazy-loaded standalone feature routes
```

Standalone components (Angular 21), signal-based stores per feature, no NgModules. The web app
offers a public landing page and a workspace with dashboard, analysis (staged views of each agent
step), comparison, reports (JSON download, print-to-PDF), browser-local history and the
**Vision course lab**. The **Open camera** dialog shows a live preview with framing corners and a
sweep animation, captures a bounded-size JPEG and stops the camera on close.

### 3.4 Mobile — Flutter MVVM, feature-first, Riverpod

```text
apps/mobile/lib/
├── app/             # FreshLifeApp, go_router routes, start-up session
├── core/            # config, theme, network (ApiClient, ApiFailure), storage (preferences)
├── shared/widgets/  # Reusable presentation widgets
└── features/<name>/
    ├── data/        # Repositories (source of truth) and services
    ├── domain/      # Immutable freezed models for every API response
    └── ui/          # ViewModel (Riverpod Notifier) + View (renders state only)
```

Features: `onboarding` (three welcome pages), `workspace` (Home with Camera, Gallery, Compare,
History), `capture` (live camera and gallery picker), `assessment` (analysis and report,
spoilage-map card, **share as PDF**), `comparison`, `history`, `connection` (server address),
`course_lab`. Riverpod provides dependency injection, so tests override `apiClientProvider` or
repository providers. The live camera uses the `camera` plugin with audio off, respects
reduced-motion, releases the camera when inactive and re-initialises on resume.

### 3.5 Technologies

| Area | Technology |
| --- | --- |
| API | Python 3.11+, FastAPI, uvicorn, pydantic / pydantic-settings, python-multipart |
| Agent | LangGraph `StateGraph`, LangChain core (`ChatPromptTemplate`, `with_structured_output`) |
| LLM providers | Groq (`openai/gpt-oss-20b`, planner), Gemini (`gemini-3.1-flash-lite`, vision), Ollama (`qwen3-vl:4b`, local vision fallback); OpenAI / Anthropic optional |
| Classical CV | OpenCV, scikit-image: HSV histograms, uniform LBP, HOG, CLAHE, unsharp mask, Wiener and Richardson–Lucy deconvolution, gamma |
| Deep features | PyTorch + Hugging Face Transformers: DINOv2-small (frozen CLS embedding), CLIP ViT-B/32 |
| Classifier | scikit-learn SVM with standardisation and group-aware sigmoid calibration |
| Retrieval | BAAI `bge-small-en-v1.5` embeddings, cosine search over FoodKeeper / FAO / FSIS passages |
| Web | Angular 21 standalone components, signals, RxJS, Prettier |
| Mobile | Flutter / Dart 3.13, Riverpod 3, go_router, freezed, `camera`, `image_picker`, `pdf`, `share_plus` |
| Data | AgriFreshNET (14,120 images after de-duplication, 24 classes); Fruits-360 style photos for unknown-produce calibration |
| Tooling | pytest, ruff, Jupyter, PowerShell scripts, SonarQube (optional) |

---

## 4. How it works end to end

### 4.1 The agent graph

`POST /api/v1/assessments` runs a LangGraph state machine (`application/pipeline.py`):

```text
inspect → produce_gate ──(not produce)──────────────────────────────→ stop (HTTP 422)
        → quality ──(unrecoverable blur/exposure)───────────────────→ finalize (retake)
        → plan → preprocess
        → open_set (first pass) ──(unknown kind)→ identify → explain → advise_estimate → finalize
                                 ──(trained kind)→ classify ──(no model)→ finalize
                                                   → verify ──(uncertain, needs recovery,
                                                   │          attempts left)→ plan (new variant)
                                                   └─(done)→ select → explain
                                                             ──(verified)→ advise → finalize
                                                             ──(uncertain)→ finalize
```

Every node reaches its adapter through a domain port. Every pass is returned in `agent_trace`
(plan, prediction, outcome, failed checks, quality after preprocessing, selected), so both apps can
show exactly what the agent tried.

### 4.2 Step by step

1. **Upload and decode.** The API checks byte size (`FRESHLIFE_MAX_UPLOAD_BYTES`), decoded pixel
   count, format and minimum size, fixes EXIF orientation, and never uses the uploaded filename as a
   path. Web and mobile shrink photos before upload (`*_PHOTO_MAX_WIDTH`, `*_PHOTO_QUALITY`).

2. **Produce gate (CLIP).** CLIP ViT-B/32 decides whether the photo shows a fruit or vegetable
   at all (`FRESHLIFE_PRODUCE_GATE_THRESHOLD`). A laptop, face or screen is rejected with HTTP 422
   before any further work. If CLIP cannot load, `FRESHLIFE_PRODUCE_GATE_FAIL_OPEN` lets photos
   through.

3. **Image quality check.** Focus and brightness are measured **on the produce**, separated from a
   plain background, so a sharp item on a white cloth is not mistaken for overexposed. Focus uses
   the Crete–Roffet blur effect (0 sharp → 1 blurred) plus exposure-normalised Laplacian variance;
   noise and contrast are measured too.
   - Blur between `FRESHLIFE_BLUR_EFFECT_THRESHOLD` (0.55) and `..._UNRECOVERABLE` (0.85), or
     brightness outside `FRESHLIFE_MIN/MAX_BRIGHTNESS`, is sent to the planner for recovery.
   - Only blur or exposure beyond the extreme bounds asks for a retake immediately.

4. **Planner (LLM, with rule fallback).** The planner sees only numeric quality measurements, never
   the photo. Through `ChatPromptTemplate` + `with_structured_output` it picks denoising, contrast
   (CLAHE), sharpening (`unsharp_mask`, `wiener`, `richardson_lucy`) and gamma correction. On a
   retry it is shown the plans already tried and must choose a new one; the code enforces that.
   The LLM cannot produce labels, change thresholds or call tools. Missing keys or provider errors
   fall back to deterministic rules, labelled `rules_fallback` in the report.

5. **Preprocessing.** OpenCV / scikit-image apply the plan. Quality is re-measured afterwards so
   the trace shows what sharpening or exposure correction changed.

6. **Open-set check (first pass).** The SVM only knows 8 kinds and would call an apple a tomato.
   Two signals decide whether the item is one of the trained kinds:
   - CLIP probability of the trained produce names against a wider vocabulary
     (`apps/api/knowledge/produce_vocabulary.json`), and
   - Mahalanobis distance of the DINOv2 embedding from the nearest training class
     (`artifacts/open_set/dino_mahalanobis.npz`).
   `FRESHLIFE_OPEN_SET_RULE` combines them (`either`, `both`, `clip`, `ood`).

7. **Features and classification (trained kinds).** The hybrid feature vector (2,350 values) joins
   classical features — HSV colour histograms, uniform LBP texture, HOG gradients — with the frozen
   DINOv2-small CLS embedding (384 values). A standardised, calibrated SVM gives probabilities for
   the 24 produce/freshness classes.

8. **Verification and abstention.** A result is **verified** only when all checks pass:
   - top probability ≥ `FRESHLIFE_CONFIDENCE_THRESHOLD` (0.65),
   - margin to the runner-up ≥ `FRESHLIFE_MARGIN_THRESHOLD` (0.12),
   - the mirrored photo gives the same answer (`FRESHLIFE_VERIFY_FLIP`),
   - image quality is acceptable,
   - a Fresh result is not more than `FRESHLIFE_FRESH_MAX_DISCOLOURED_PERCENT` discoloured on the
     spoilage map.
   Otherwise the result is **uncertain**, storage advice is withheld and the user is offered a
   retake or gallery choice.

9. **Recovery loop.** With `FRESHLIFE_AGENT_RETRY_SCOPE=recovery`, the agent re-plans only when the
   photo actually needed recovery (blur or exposure), up to `FRESHLIFE_AGENT_MAX_ATTEMPTS` passes.
   A sharp photo keeps its first, unaltered result (re-planning sharp photos lowered accuracy in the
   blur benchmark). The first verified pass is reported; otherwise the most confident uncertain one.

10. **Unknown-produce branch (open-set "no").** `identify` combines CLIP's top
    `FRESHLIFE_ESTIMATE_TOP_K` names over the open vocabulary with a vision language model
    (Gemini, falling back to local Ollama `qwen3-vl:4b`) that names the item and judges freshness.
    The two must agree: the vision model's name must be among CLIP's candidates with at least
    `FRESHLIFE_ESTIMATE_CLIP_MIN_PROBABILITY`, and its confidence must reach
    `FRESHLIFE_ESTIMATE_VISION_MIN_CONFIDENCE`. Neighbouring freshness levels resolve to the more
    cautious one; Fresh vs Rotten gives no freshness. The result is labelled **Estimated**, never
    verified, and the agent abstains when the sources disagree.

11. **Spoilage map (explain).** For trained kinds, an **occlusion-sensitivity heatmap**: a
    `WINDOW`×`WINDOW` occluder slides over a `GRID`×`GRID` grid (default 6, window 2 → 25 extra
    classifier calls, about 0.4–0.7 s on a laptop GPU). Each covered area is painted with the item's
    healthy median colour and the photo is re-scored; the drop in the log-odds of
    "Semi-fresh or Rotten" is the evidence for those cells. Separately, a LAB colour analysis
    outlines spots that are darker, greyer (mould) or more wrinkled than the item and reports the
    affected-area percentage. Unknown items get the colour outlines only. A map failure never fails
    the assessment.

12. **Storage advice.**
    - *Verified trained kinds:* from the versioned knowledge base
      `apps/api/knowledge/produce_storage.json` — shelf life from USDA FSIS FoodKeeper (v128),
      temperatures and ethylene groups from the FAO storage table (after USDA Handbook 668), mould
      handling from USDA FSIS "Molds on Food". Fresh → where to store, shelf life, temperature,
      keep-apart notes. Semi-fresh → use it first. Rotten → safety and disposal steps.
    - *Estimated unknown items:* **RAG** — passages are retrieved from the embedded FoodKeeper / FAO
      / FSIS index by the estimated name; a passage must actually name the item, so a near neighbour
      is never cited as the item itself.
    - Every fact is cited. With `FRESHLIFE_ADVICE_WRITER=llm` the planner LLM rewords the facts; a
      reply that adds a number not in the sources is discarded for the template wording.

13. **Finalize and present.** The typed `Assessment` (status, produce, freshness, confidence,
    checks, quality, plan provenance, agent trace, spoilage map, advice, citations, notes) is
    returned. The web app shows staged views and can export JSON or print to PDF. The mobile app
    shows the report, saves it to on-device History and can **share the report as a PDF** (built
    with the `pdf` package, shared through the system share sheet via `share_plus`).

### 4.3 Comparison

`POST /api/v1/comparisons` assesses several photos and ranks them; it abstains when results are not
reliable instead of ranking guesses.

### 4.4 Classical vision course lab

Web: **Workspace → Vision course lab** (`/workspace/course-lab`). Mobile: **Home → Explore classical
vision techniques**. API: `POST /api/v1/course-lab` with `file` and an optional later frame `second`.

| Course topic | What the lab shows |
| --- | --- |
| Image acquisition / digital images | EXIF-corrected resized image, dimensions, grayscale |
| Enhancement | Global histogram equalisation and CLAHE |
| Spatial filtering | Mean, Gaussian and median filters |
| Gradients, Sobel / Prewitt | Sobel x / y, gradient magnitude, Prewitt magnitude |
| LoG | Laplacian-of-Gaussian response and zero crossings |
| Canny | Thin binary edge map |
| Frequency domain | Log Fourier spectrum, Gaussian low-pass and high-pass |
| Interest points / Harris | Shi–Tomasi points; Harris corner-response regions |
| SIFT | Keypoints with scale and orientation, descriptor count |
| HOG | Oriented-gradient visualisation (also used by the classifier) |
| Optical flow | Dense Farnebäck colour map and sparse Lucas–Kanade arrows (needs the second frame) |

Workload limits: `FRESHLIFE_COURSE_PREVIEW_SIZE`, `FRESHLIFE_COURSE_MAX_KEYPOINTS`,
`FRESHLIFE_COURSE_FREQUENCY_SIGMA`. The lab is educational: it does not feed the classifier, a
missing second frame gives an explicit message rather than invented motion, and its previews are not
calibrated defect maps.

---

## 5. Model results and validation

### 5.1 Data and protocol

- Dataset: AgriFreshNET, **14,120 images** after decode checks and exact-duplicate removal, **24
  classes** (8 produce × 3 freshness levels).
- Splits by **source group** (augmentation prefixes such as `aug_<n>_` stripped from filenames), so
  variants of one photo never cross splits: train 8,471 / validation 2,824 / test 2,825
  (≈ 60 / 20 / 20). Calibration folds use training data only.
- Model selection by validation macro-F1; test scores are reported but never used to choose.
- **Coverage** = share of test photos that pass the confidence and margin gates; **accepted
  accuracy** = accuracy on those.

### 5.2 Classifier comparison (test set)

| Model | Features | Test accuracy | Test macro-F1 | Coverage | Accepted accuracy |
| --- | ---: | ---: | ---: | ---: | ---: |
| Classical SVM (HSV + LBP + HOG) | 1,966 | 81.81% | 0.816 | 12.8% | 93.4% |
| DINOv2-small + SVM | 384 | 94.87% | 0.949 | 70.6% | 96.5% |
| Hybrid SVM (original) | 2,350 | 91.12% | 0.906 | 53.7% | 97.0% |
| **Hybrid SVM (tuned, deployed)** | 2,350 | **95.12%** | **0.951** | **70.0%** | **97.7%** |

The tuned hybrid (`artifacts/comparison-dinov2-small/tuning/best.joblib`) had the best
cross-validated and validation macro-F1 (0.950) and is the deployed model. Confusion matrices,
per-class F1 and comparison charts are in `artifacts/comparison-dinov2-small/` and
`.../tuning/`.

### 5.3 Open-set calibration

Target: keep 98% of held-out supported photos (`artifacts/open_set/calibration.md`).

| Rule | Trained kinds kept | Other produce detected |
| --- | ---: | ---: |
| CLIP only | 95.8% | 38.1% |
| DINOv2 Mahalanobis only (`ood`) | 96.2% | 100.0% |
| either | 92.2% | 100.0% |
| both | 99.8% | 38.1% |

Unknown-produce evaluation (108 photos of 36 untrained kinds, `artifacts/open_set/unknown_eval.md`):
99.1% routed to the estimate branch, **0% wrongly verified as a trained kind**; the agent abstained
on 98.2% of them, so the estimate branch is deliberately conservative.

### 5.4 Blur recovery benchmark

From `artifacts/blur_benchmark.md` (held-out photos blurred at increasing Gaussian sigma):

| Config | Sigma 0 accepted / acc. | Sigma 1.5 accepted / acc. | Sigma 3.0 accepted / acc. |
| --- | --- | --- | --- |
| No recovery | 84.2% / 98.0% | 83.3% / 98.0% | 80.8% / 96.9% |
| Agent loop (recovery scope) | 84.2% / 98.0% | **89.2%** / 97.2% | **82.5%** / 97.0% |
| Agent, always retry | 90.8% / 94.5% | 91.7% / 96.4% | 82.5% / 97.0% |

No configuration called a rotten item fresh among accepted results. Retrying only when recovery is
needed keeps sharp-photo accuracy and accepts more blurred photos, which is why
`FRESHLIFE_AGENT_RETRY_SCOPE=recovery` is the default.

### 5.5 Colour-consistency check

`artifacts/colour_check.md` reports the discoloured share per class on test photos; the check is
there to catch obviously browned "Fresh" predictions. Pineapple and bitter melon naturally show a
high share, so keep the limit permissive or recalibrate with `python -m freshlife.ml.colour_check`.

### 5.6 Engineering checks

- Backend: 175 pytest tests, ruff lint and format.
- Web: Angular production build and Prettier check; production dependency audit had no known
  vulnerabilities at the time of the check.
- Mobile: `flutter analyze`, Dart format, unit and widget tests (gallery → upload → report,
  timeouts, server errors, empty images, overlay disposal, reduced motion). A real upload test passed
  on a Samsung phone over USB, and capture and gallery were confirmed over the laptop hotspot.
- Not run: iOS build, release signing, a fresh SonarQube scan.

---

## 6. Configuration reference

`.env.example` documents every key with comments. The groups are:

| Group | Main keys |
| --- | --- |
| API server | `FRESHLIFE_LOCAL_HOST`, `FRESHLIFE_HOTSPOT_HOST`, `FRESHLIFE_HOTSPOT_SUBNET`, `FRESHLIFE_API_PORT`, `FRESHLIFE_CORS_ORIGINS`, `FRESHLIFE_INFERENCE_CONCURRENCY`, `FRESHLIFE_MAX_UPLOAD_BYTES`, `FRESHLIFE_MAX_PIXELS` |
| Classifier | `FRESHLIFE_FEATURE_MODE`, `FRESHLIFE_MODEL_PATH`, `FRESHLIFE_CONFIDENCE_THRESHOLD`, `FRESHLIFE_MARGIN_THRESHOLD`, `FRESHLIFE_VERIFY_FLIP`, `FRESHLIFE_MODEL_INPUT_CROP` |
| Produce gate | `FRESHLIFE_PRODUCE_GATE`, `..._MODEL`, `..._THRESHOLD`, `..._FAIL_OPEN` |
| Image quality and recovery | `FRESHLIFE_BLUR_EFFECT_*`, `FRESHLIFE_*_BRIGHTNESS`, `FRESHLIFE_SHARPEN_METHODS`, `FRESHLIFE_UNSHARP_*`, `FRESHLIFE_DECONVOLUTION_*`, `FRESHLIFE_EXPOSURE_GAMMA` |
| Spoilage map | `FRESHLIFE_SPOILAGE_MAP_*` (grid, window, heat scale, alpha, background and discolouration thresholds) |
| Open set and estimates | `FRESHLIFE_OPEN_SET_*`, `FRESHLIFE_ESTIMATE_*`, `FRESHLIFE_VISION_*`, `FRESHLIFE_RAG_*` |
| Planner and agent | `FRESHLIFE_PLANNER_PROVIDER`, `FRESHLIFE_GROQ_*`, `FRESHLIFE_GEMINI_*`, `FRESHLIFE_OLLAMA_*`, `FRESHLIFE_LLM_*`, `FRESHLIFE_AGENT_MAX_ATTEMPTS`, `FRESHLIFE_AGENT_RETRY_SCOPE`, `FRESHLIFE_ADVICE_WRITER`, `FRESHLIFE_KNOWLEDGE_PATH` |
| Training | `FRESHLIFE_DINO_MODEL`, `FRESHLIFE_DINO_REVISION`, `FRESHLIFE_DATASET_PATH`, `FRESHLIFE_SEED`, `FRESHLIFE_TEST_FRACTION`, `FRESHLIFE_SVM_C`, `FRESHLIFE_CV_FOLDS` |
| Mobile client (exported) | `FRESHLIFE_MOBILE_*` |
| Web client (exported) | `FRESHLIFE_WEB_*` |
| Secrets | `GROQ_API_KEY`, `GEMINI_API_KEY`, `OLLAMA_API_KEY`, `HF_TOKEN` (optional) |

Only the mobile and web groups ever leave the backend (`scripts/export_client_config.py` uses an
explicit allowlist). Generated client files and `.env` are git-ignored.

How a change takes effect:

- **API**: restart it.
- **Web**: `npm start` re-exports; or run `scripts/export_client_config.py` and reload the page.
- **Mobile**: restart the API; the app downloads new settings on next start/connection. Only a new
  default server address needs a rebuild.

---

## 7. Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| API exits at start naming keys | A key from `.env.example` is missing or invalid in `.env`; add it. |
| Health shows the model not ready / `model_unavailable` | `FRESHLIFE_MODEL_PATH` is wrong or the `vision` extra is missing for hybrid mode. Fix the path, install `apps/api[vision]`, restart. |
| Every photo returns 422 "not produce" | CLIP gate threshold too strict or the photo shows no produce; lower `FRESHLIFE_PRODUCE_GATE_THRESHOLD` or set `FRESHLIFE_PRODUCE_GATE=off` to test. |
| Report says `rules_fallback` | No planner key or the provider failed. Add `GROQ_API_KEY` (or switch provider) and restart. |
| Unknown items always abstain | No vision key, Gemini overloaded and Ollama not running. Start Ollama and `ollama pull qwen3-vl:4b`, or add `GEMINI_API_KEY`. |
| Unknown items get no storage advice | RAG index missing; run `python -m freshlife.ml.knowledge_index`. |
| Phone times out | Phone not on the laptop hotspot, laptop slept, or hotspot turned off. Stop the backend (Ctrl+C), run `.\scripts\Enable-Hotspot.ps1 -Restart` then `.\scripts\Start-HotspotBackend.ps1`, reconnect, and open `http://192.168.137.1:8000/api/v1/health` on the phone. |
| "Already running" / port 8000 busy | Another backend is running. Use its window, or stop it there and start again. Do not run two copies on one port. |
| USB testing stopped working | Re-run `adb reverse tcp:8000 tcp:8000` after every reconnect. |
| Emulator cannot reach the API | Use `http://10.0.2.2:8000` in Settings. |
| Flutter app refuses to start | Missing build-time key: run `scripts/export_client_config.py` and pass `--dart-define-from-file=.env`. |
| New screens or icons not visible on the phone | Rebuild with `.\scripts\Build-Mobile.ps1` and reinstall; fully close and reopen for icon/splash changes. |
| Web camera does not open | Use `localhost`/`127.0.0.1` or HTTPS and allow camera permission. |
| Results unchanged after retraining | Models load once; restart the API. |
| Slow first request | CLIP, DINOv2 and the embedding model load and warm up; later requests are faster. A GPU helps the heatmap most. |
| Disk full on C: during builds | Point pip temp/cache and Gradle caches to another drive (the project uses `.cache/` on E:, git-ignored). |

---

## 8. Limitations and responsible use

- **Verified** means the configured probability, margin, mirrored-image, quality and colour checks
  passed. It does not prove biological freshness or food safety. Do not use this app to decide
  whether food is safe to eat.
- Accuracy figures are on the AgriFreshNET test split. Filename grouping cannot catch every renamed
  or near-duplicate image, and results on new real-world phone photos may be lower.
- Estimated results for untrained produce are never verified and the branch abstains often by
  design.
- Storage advice comes from bundled, versioned sources; it is not a live USDA lookup or a remaining
  shelf-life prediction for this specific item.
- The heatmap shows what changed the classifier's score and the colour outlines show discoloured
  regions; neither is a calibrated defect detector.
- Use one clearly visible item per photo on a plain background for best results.
- Privacy: the API does not store photos. History lives in browser/device storage with a clear
  action. Only numeric quality measurements go to the cloud planner; the photo goes to a cloud
  vision model only for untrained produce, and only if a cloud vision provider is configured (use
  Ollama to keep it local).
- The local research API has no accounts or authentication. Do not expose it to an untrusted
  network without TLS, authentication, rate limits and a reverse proxy that caps request bodies.
