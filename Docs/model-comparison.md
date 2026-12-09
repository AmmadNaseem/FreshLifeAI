# Local classical / DINOv3 / hybrid SVM comparison

Entry point:

```powershell
.venv\Scripts\python.exe -u -m freshlife.ml.benchmark --stage all --activate
```

For the classical baseline while gated weights are unavailable:

```powershell
.venv\Scripts\python.exe -u -m freshlife.ml.benchmark --stage classical
```

The full dataset is decoded with the same orientation, size, and format validation
as the API. Exact decoded duplicates are removed. Filenames stripped of augmentation
prefixes identify source groups. This convention cannot detect every transformed
duplicate; the validation report must not be represented as independent real-phone
accuracy or evidence of open-set rejection.

All three modes share a frozen manifest and disjoint source-group partitions. The
default split is approximately 60% training, 20% validation, and 20% test. Group-aware
calibration folds use only training data. The selection criterion is validation
macro-F1, with validation accuracy as the tie-breaker. Test scores are reported but
do not select the winner. Feature standardization is fitted within each calibration
training fold. DINOv3 is frozen; only the calibrated SVM is fitted.

The benchmark records accuracy, macro-F1, per-class precision/recall/F1, confusion
matrices, coverage and accepted accuracy. Acceptance includes image-quality,
confidence, margin, and mirrored-prediction consistency checks. The reported SVM
timing excludes decoding and feature extraction; it is not end-to-end API latency.

`artifacts/comparison/` holds the manifest, original/mirrored feature caches, separate
model bundles and metrics. Cached deep features are checked against the manifest
and model identity. Their input files are verified by SHA-256 before extraction.
Interrupted preparation restarts; completed feature caches can be reused. The
existing active model is not overwritten. `--activate` is permitted only after all
three modes finish and updates the backend model path/mode in `.env`. Restart the
backend afterward; web and mobile both use that shared backend.

## DINOv3 access

`facebook/dinov3-vits16-pretrain-lvd1689m` is gated. The Hugging Face account must have
approved access to that exact repository. Creating a token does not grant access
while the request is pending. A Read token from the approved account is sufficient
for downloading weights. Save `HF_TOKEN` locally in the root `.env`, not in chat or
in client configuration. Existing public-config export excludes credentials.

Configuration: `FRESHLIFE_DINO_MODEL`, `FRESHLIFE_DINO_REVISION`, `FRESHLIFE_DINO_BATCH_SIZE`,
`FRESHLIFE_DATASET_PATH`, `FRESHLIFE_IMAGE_SIZE`, `FRESHLIFE_SEED`,
`FRESHLIFE_TEST_FRACTION`, `FRESHLIFE_CV_FOLDS`, `FRESHLIFE_SVM_C`, and the existing
quality/confidence/margin/verification settings. Changing feature settings requires
an independent cache rather than silently mixing incompatible extractions.
The DINOv3 revision is pinned so training and serving cannot silently download
different pretrained weights. Changing it invalidates the deep-feature cache and
requires a compatible model bundle.
