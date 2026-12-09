# Validation record — 9 December 2026

## Storyboard UI and architecture update

- Backend reorganized into API, application, domain, composition and infrastructure
  layers. Existing assessment/comparison endpoints and training/ASGI entrypoints remain.
- 16 focused backend tests passed, including the inspection endpoint, preview shape,
  upload size enforcement and application/domain import boundaries.
- Python Ruff lint and formatting passed. Angular production build passed without
  compiler warnings after the final changes; all changed web files use Prettier.
- Chrome verification covered the public landing page, dashboard, sample selection,
  quality measurement, adaptive plan, real OpenCV visualizations, classification,
  verification, local report creation and the report at mobile width without overflow.
- The API still uses the existing full-data classical model. DINOv3 remains explicitly
  inactive in that configuration. No model retraining was needed for this update.
- Flutter source and transport contracts were unchanged; device testing and a new
  SonarQube scan were not performed for this update.

The earlier implementation and model-training checks follow below.

## Backend

- 13 focused pytest checks passed, including upload validation, blur recovery,
  missing-model behavior, confidence/margin abstention, mirrored-image disagreement,
  comparison ranking and HTTP response validation.
- Ruff lint and formatting checks passed for all 13 Python files.
- A real banana dataset image completed the multipart API path with HTTP 200.
  The sample model returned an uncertain assessment, as expected from its low score.
- After restarting with the full-data artifact, an image request through the Angular
  `/api` proxy returned HTTP 200 with a verified Banana/Fresh result, including the
  mirrored-image consistency check. This is an integration check, not a holdout sample.

## Classical model

Full-dataset training produced `artifacts/classifier.joblib` and the adjacent
`classifier.metrics.json` evaluation report. The pipeline retained 14,120 images
after exact-duplicate and decode filtering, across all 24 joint classes.

- Held-out classification accuracy: **85.84%**.
- Probability/margin acceptance coverage: **47.56%**.
- Accuracy on probability/margin-accepted holdout predictions: **95.31%**.
- Training / holdout images: **11,296 / 2,824**.
- Source-group overlap between train and holdout: **0**.

These are dataset results, not a food-safety or out-of-distribution guarantee.
The reported coverage measures probability and margin thresholds; runtime also
checks a mirrored image and may therefore accept fewer inputs. Filename grouping
cannot identify every renamed or visually similar derivative.

An earlier 60-images-per-class integration model scored 66.67% with 0% acceptance
coverage. The full-data artifact replaces that model; restart an already running
API to load the replacement. DINOv3/hybrid training and external-domain evaluation
have not been executed.

## Angular

- Production build passed (approximately 184 kB initial bundle, 54 kB estimated transfer).
- Changed files were formatted with the project Prettier configuration.
- Final direct Prettier check passed for all configured web files.
- Production dependency audit reported zero known vulnerabilities.
- The running application was visually inspected in Chrome; analysis, comparison
  and history navigation worked. A browser upload test was not completed after
  disk exhaustion stopped the browser tooling.

## Flutter

- Static analysis: no issues found.
- Widget test: passed after relocating compiler temporary files to E:.
- Android ARM64 debug APK: `apps/mobile/build/app/outputs/apk/debug/app-debug.apk`.
  Gradle `assembleDebug` passed with the Android Studio JDK and project-local Gradle
  cache on E:. Gradle/plugin deprecation notices remain in generated tooling.
- iOS compilation, release signing and physical-device camera/API testing were not run.

## Environment

The system C: drive became full during validation. Python dependencies were installed
into the project's virtual environment using E: temporary/download directories.
Android packaging used an isolated `.cache/gradle` on E:, bounded Java memory and
disabled cross-drive Kotlin incremental caches. These caches are git-ignored.

Later commands could not start because Codex automatic approval review could not
initialize its own session on the full C: drive. A final repeated Prettier check
was delayed by this problem and subsequently passed. The API was restarted successfully
with the full-data artifact and its Angular proxy integration was checked. No SonarQube
scan or quality-gate result is claimed.
