# FreshLife model training

Open [model_comparison.ipynb](model_comparison.ipynb) in Jupyter or VS Code and select
the project's `.venv` Python interpreter. Install optional dependencies from the
project root if needed:

```powershell
.venv\Scripts\python.exe -m pip install -e "apps/api[vision,notebook]"
.venv\Scripts\python.exe scripts/run_training_notebook.py
```

Completed local run (14,120 images, 24 classes; train 8,471 / validation 2,824 /
test 2,825):

| Model | Validation macro-F1 | Test accuracy | Test macro-F1 |
| --- | ---: | ---: | ---: |
| Classical SVM | 0.8136 | 81.81% | 0.8158 |
| DINOv2-small + SVM | **0.9283** | **94.87%** | **0.9485** |
| Classical + DINOv2-small hybrid SVM | 0.9162 | 91.12% | 0.9056 |

DINOv2-small + SVM was selected by validation macro-F1. The notebook also
successfully reloads every bundle and performs a real multipart image upload
against an isolated FastAPI instance with the winning model. These dataset
results do not establish performance on new real-world phone photos.

The runner executes with the same Python interpreter and saves notebook outputs
after each cell. Run all cells to train classical SVM, frozen DINOv2-small + SVM,
and classical + DINOv2-small hybrid SVM. The notebook includes dataset counts,
comparison charts, per-class F1, and joint/produce/freshness confusion matrices.

Copy `training.env.example` to `training.env` for overrides. Root `.env` supplies
the remaining shared preprocessing settings. No Hugging Face token or access
approval is needed for this public DINOv2 model. Keep credentials out of notebooks.

Artifacts are written to `artifacts/comparison-dinov2-small/`:

- `manifest.json`: deduplicated image list, hashes, source groups and frozen splits.
- `classical.npz`, `dino.npz`: original/mirrored feature matrices.
- `dino.partial.npy`, `dino.progress.json`: resumable per-batch feature checkpoint.
- `backbone/`: pretrained DINOv2-small weights and processor configuration.
- `classical.joblib`, `dino.joblib`, `hybrid.joblib`: trained SVM bundles, saved
  atomically immediately after fitting and before evaluation.
- `*.metrics.json`, `comparison.json`, `comparison.csv`, `*.png`: actual results.
- `deployment.env`: configuration values for later activation in the shared API.
- `backend_smoke_test.json`, `package_versions.json`: API check and environment provenance.

The SVM bundle contains fitted scalers, support vectors, and calibrators. DINOv2
is frozen rather than fine-tuned. SVM fitting has no epoch checkpoints; an
interruption during fitting reruns that variant. Completed feature batches and
completed models remain saved. Compatible completed runs are reused.

Use a new output directory if changing the dataset, feature settings or split.
The cached manifest checks settings, and deep extraction verifies source hashes.
Known augmentation families stay in the same partition; filename grouping does
not identify every possible transformed duplicate. Selection uses validation
macro-F1 only. The held-out test set is not a tuning set.

The notebook verifies that reloaded bundles use the same features as runtime.
It does not modify the active API `.env`. For later deployment, copy all four
values from `deployment.env` into the root `.env` and restart the backend. Both
clients then use the same backend model without rebuilding. Preserve the pinned
backbone revision. Only load joblib files produced locally or from trusted sources.

## Appended tuning experiment

The additional experiment starts at cell index 22, after all original learning
cells. It preserves their source, outputs, and original model artifacts. Run only
the extension in a fresh kernel with:

```powershell
.venv\Scripts\python.exe scripts/run_training_notebook.py --start-cell 22
```

Copy `tuning.env.example` to `tuning.env` for search overrides. The default search
uses nine reproducible C/gamma candidates per variant, three stratified
group-disjoint training folds, and three parallel workers. Hybrid candidates
cover classical feature weights 0.05, 0.2 and 1.0, applied after block-wise
standardization, with DINO weight fixed at 1.0. This is a bounded search rather
than an exhaustive grid. Scaling and calibration never use validation/test data.

Each completed candidate is saved under `artifacts/comparison-dinov2-small/tuning/`.
Each variant's CV winner is calibrated and saved as `<mode>.joblib` before
evaluation. Compatible checkpoints resume automatically. The extension compares
all original/tuned variants by validation macro-F1 and saves a separate
`best.joblib`, `comparison.json`, `comparison.csv`, charts, confusion matrices,
and `deployment.env`. An original model remains the champion if tuning does not
improve validation performance. Test scores never determine the winner.

The final cells reload every tuned bundle through the backend classifier and
upload a held-out image to an isolated FastAPI instance using the champion.
The live API `.env` is unchanged. Since prior test results have been inspected,
these incremental comparisons are exploratory; independent phone photos are
needed for a fresh final evaluation.

Completed tuning selected **hybrid C=100, gamma=0.001, classical weight=0.2,
DINO weight=1.0**. Validation macro-F1 improved to **0.9503**; held-out test
accuracy was **95.12%** and test macro-F1 **0.9505**. The original hybrid scored
91.12% test accuracy and the original DINOv2 model 94.87%. Classical and DINOv2
searches retained C=10/gamma=scale and reproduced their original scores.
The selected bundle is `tuning/best.joblib`; its isolated API upload check
returned a verified report. It has not replaced the active backend model.

## Research notebooks (paper experiments)

These notebooks are research only: they never change the app, its `.env` or its models.
Results go to `artifacts/research/`. Only a result that beats the current model gets ported
into the app later. All use the **same frozen leak-free split** as above, and need no dataset
download (AgriFreshNET and `Datasets/FruQ-DB` are already local). Settings come from
`research.env.example`; copy it to `research.env` to override values.

| Notebook | What it does |
| --- | --- |
| `research_01_teacher.ipynb` | Frozen DINOv2 small/base/large, CLS vs CLS+mean pooling, flip TTA, ± classical block; picks a teacher by validation macro-F1; reports 24-class and 3-level scores vs Han et al. (0.962); saves out-of-fold teacher scores. |
| `research_02_distill.ipynb` | Distils the teacher into MobileNetV3-Large and EfficientNet-Lite0 (with an `alpha=0` no-distillation ablation); measures params, GMACs and latency next to AlexNet (Amin et al.) and EfficientNet-B0 (Han et al.); optional int8 ONNX export. |
| `research_03_ablations.ipynb` | Feature groups, random vs leak-free split, backbone size and TTA, data efficiency. |
| `research_04_cross_dataset.ipynb` | AgriFreshNET ↔ FruQ-DB at the 3-level scale, plus a random vs grouped split audit inside FruQ-DB. |

Run in order (02–04 read notebook 01's outputs):

```powershell
.venv\Scripts\python.exe scripts/run_training_notebook.py --notebook notebooks/research_01_teacher.ipynb
```

The int8 step of notebook 02 needs ONNX Runtime, which is not installed by default:

```powershell
.venv\Scripts\python.exe -m pip install onnx onnxscript onnxruntime
```

Student and backbone weights (DINOv2, MobileNetV3, EfficientNet-Lite0) are downloaded from
Hugging Face on first use; AlexNet and EfficientNet-B0 are built without weights for cost only.
