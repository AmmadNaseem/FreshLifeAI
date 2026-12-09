# Architecture and deployment

## Request path

Angular / Flutter → versioned multipart API → safe image decoding → image quality
assessment → LangChain preprocessing planner → adaptive OpenCV processing →
classical / DINOv3 / fused features → calibrated SVM → confidence and margin gate →
general storage guidance → typed assessment.

The HTTP boundary validates byte size, decoded dimensions, format and minimum image
size. Uploaded filenames are never used as filesystem paths. Inference runs in a
threadpool so CPU work does not block the API event loop. A configurable per-worker
semaphore bounds simultaneous inference (`FRESHLIFE_INFERENCE_CONCURRENCY`, default 2).
Images and feature arrays
are request-scoped; the classifier and optional frozen backbone are worker-scoped.

## Boundaries

- `core/config.py` and `core/bootstrap.py`: configuration and dependency composition.
- `domain/models.py` and `domain/ports.py`: validated data and small adapter contracts.
- `application/pipeline.py`: LCEL composition, verification, comparison and reports.
- `infrastructure/vision/`: OpenCV processing, inspectable previews and feature extraction.
- `infrastructure/agents/`: LangChain tool selection and prompt templates.
- `infrastructure/ml/` and `infrastructure/knowledge/`: classifier and storage adapters.
- `api/`: application factory, typed FastAPI dependencies, upload policy and versioned routes.
- `ml/training.py`: offline dataset loading, grouping, extraction and evaluation.
- `main.py` / `train.py`: stable entrypoints for existing run commands.
- Clients: present API results without reimplementing confidence policy.

The web client has a public landing route and a workspace shell with lazy-loaded
dashboard, analysis, comparison, reports and history features. Shared report/upload
components and dedicated history/export/health services keep presentation independent
of transport and browser storage. See [the detailed structure](project-structure.md).

## Scaling path

Deploy the API behind a reverse proxy with TLS, request-body limits, request timeout,
rate limits and bounded concurrent inference. The current API is synchronous per
request; use a bounded job queue and an authenticated polling/SSE API before serving
large concurrent workloads. A reverse proxy must cap request bodies because multipart
parsing occurs before endpoint-level byte validation. Each worker loads its own model;
size worker count to memory, especially for GPU use. Use one inference worker per
GPU allocation initially. Optional LLM calls send numerical quality measurements only.

For a shared history product, add authentication, authorization, relational metadata
and opt-in object storage with retention controls. The local research API intentionally
has no accounts, image persistence or public deployment configuration. Do not expose
it to an untrusted network without those deployment controls.

## Evidence and limitations

Model probabilities are estimated on group-separated calibration folds; thresholds
are configuration rather than a proven safety boundary. Filename grouping catches
`aug_<number>_original-name` variants, but can miss renamed derivatives or near-duplicate
captures. An independent manual duplicate audit and external test set are required
before research claims. The quick sample baseline is for integration, not final results.

Training preprocesses with the rule planner. Selecting the optional LLM planner changes
that distribution; evaluate the selected policy before comparing its accuracy with
the deterministic baseline. DINO features are extracted one image at a time for bounded
memory; full-dataset training can be slow. Add a versioned embedding cache and GPU
batching when profiling shows that offline extraction dominates iteration time.

The storyboard's sample confidences, brown-spot percentages, embedding plots and
shelf-life estimates are design illustrations. They are not copied into app results.
The proposal's LangGraph and Streamlit choices are superseded by the requested
LangChain-only orchestration and Angular/FastAPI/Flutter interfaces.
