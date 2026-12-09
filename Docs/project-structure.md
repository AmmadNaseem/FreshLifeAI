# FreshLife AI structure and coding boundaries

This is a modular monolith: one deployable API with explicit internal boundaries,
one Angular web application, and one Flutter mobile application. Distributed services
or repository layers are not added without a persistence or scaling requirement.

```text
apps/api/freshlife/
├── api/
│   ├── app.py                   # Application factory, middleware, lifespan
│   ├── dependencies.py          # Typed FastAPI dependency providers
│   ├── uploads.py               # Multipart transport and concurrency policy
│   └── v1/routes.py             # Versioned HTTP endpoints
├── application/pipeline.py      # Assessment use case and LCEL workflow
├── domain/
│   ├── models.py                # Validated request-independent result models
│   └── ports.py                 # Predictor, planner, processor and storage contracts
├── core/
│   ├── config.py                # Environment-backed configuration
│   └── bootstrap.py             # Concrete dependency composition
├── infrastructure/
│   ├── agents/                  # LangChain planner and prompt templates
│   ├── knowledge/               # General storage guidance adapter
│   ├── ml/                      # Trusted model artifact adapter
│   └── vision/                  # OpenCV inspection, processing and feature extraction
├── ml/training.py               # Offline dataset training and evaluation
├── main.py                      # Stable ASGI entrypoint
└── train.py                     # Stable training CLI entrypoint

apps/web/src/
├── app/
│   ├── core/
│   │   ├── api/                 # Typed HTTP calls
│   │   ├── models/              # API contracts
│   │   └── services/            # History, exports, system health, error mapping
│   ├── layout/                  # Workspace navigation and shell
│   ├── shared/components/       # Icons, image upload and report presentation
│   ├── features/
│   │   ├── landing/
│   │   ├── dashboard/
│   │   ├── analysis/            # Staged views and analysis state/use cases
│   │   ├── comparison/
│   │   ├── reports/
│   │   └── history/
│   └── app.routes.ts            # Lazy-loaded feature routes
└── styles/                      # Tokens, shared controls, feature styles, responsive rules
```

## SOLID in this code

- **Single responsibility:** HTTP handling, orchestration, inference, inspection,
  training, persistence in browser storage, and presentation have separate owners.
- **Open/closed:** a new classifier or planner can implement a domain contract and
  be selected at the composition root without modifying the workflow.
- **Liskov substitution:** implementations return the same validated prediction/plan
  types; absent models and uncertain predictions follow explicit result contracts.
- **Interface segregation:** prediction, planning, image processing and storage are
  separate small contracts, rather than one broad vision/provider interface.
- **Dependency inversion:** application orchestration depends on the domain ports;
  it does not import FastAPI, joblib, OpenCV or concrete infrastructure adapters.
  The composition root owns those choices. An architecture test enforces imports.

Routes remain transport-specific. Feature state does not live in the root web component.
Models are loaded at API startup, not once per request. Upload limits and bounded
concurrency remain shared transport policies. Existing mobile API paths and response
shapes are preserved; the new `/api/v1/inspections` endpoint adds preview-only data.
Previews are not stored in browser report history or sent to the mobile client.

## Storyboard implementation

The landing page leads to the workspace dashboard. Analysis follows upload → image
quality → bounded planning → visual feature inspection → classification → verification.
Real OpenCV output supplies HSV/Lab, LBP texture, Canny edges, brown-color mask and
normalized HSV histograms. DINOv3's screen explicitly reflects the active model mode;
it does not invent embeddings, PCA coordinates, nearest neighbors or confidence values.
Comparison, recovery, report export and browser-local history use the real API results.

The active model remains the previously trained classical artifact. This refactor
changes architecture and UI without retraining or changing classification features.
