# Classical computer vision course alignment

Web: **Workspace → Vision course lab** (`/workspace/course-lab`).
Mobile: **Home → Explore classical vision techniques**. Install the updated APK.

Choose one image and select **Explore techniques**. Add an optional later frame of
the same scene to enable motion techniques. Both inputs support camera and gallery.
The API is `POST /api/v1/course-lab`: multipart `file`, optional `second`.

| Taught topic | Implementation and visible output | Purpose in this project |
| --- | --- | --- |
| Image acquisition / digital image processing | EXIF-corrected resized image, original dimensions, grayscale preview | Standardize input and explain pixel intensity |
| Image enhancement | Global histogram equalization and CLAHE previews | Explore global versus local contrast enhancement |
| Spatial-domain filtering | Mean, Gaussian and median filtered images | Compare smoothing, outlier suppression and detail loss |
| Filtering / gradients | Sobel x, Sobel y and gradient-magnitude maps | Explain directional intensity changes |
| Sobel / Prewitt edge detection | Sobel derivatives and Prewitt magnitude | Compare directional derivative kernels |
| LoG edge detection | Smoothed Laplacian response and thresholded zero crossings | Explain second derivatives and edge localization |
| Canny edge detector | Thin binary edge map | Show boundary extraction and background sensitivity |
| Frequency-domain filtering | Log Fourier spectrum, Gaussian low-pass and high-pass inverse FFT previews | Explore spatial frequencies, smoothing and detail emphasis |
| Interest-point detection | Shi–Tomasi points drawn over the image and point count | Select candidates for tracking |
| Harris corners | Red corner-response regions | Show two-directional local intensity variation |
| SIFT introduction / SIFT 1 / SIFT 2 | OpenCV SIFT keypoints with scale and orientation; descriptors computed; keypoint count | Explain scale-invariant local features; repeated lessons are one algorithm |
| HOG | Oriented-gradient visualization | Explain the shape descriptor already used by the SVM |
| Optical flow / Optical flow 2 | Dense Farnebäck direction/magnitude colors and sparse pyramidal Lucas–Kanade arrows | Demonstrate apparent motion between ordered frames |

Midterm exam/solutions are course activities, not additional vision algorithms.
Each output carries its title, purpose, interpretation, status, and available
measurements. A missing second frame produces an explicit request rather than
invented motion. Flat images correctly report absent features. Sparse flow arrows
are drawn only for points OpenCV reports as tracked.

## Assessment versus teaching demonstrations

The classifier's existing HSV/LBP/HOG feature contract and trained artifact remain
unchanged. The course lab executes all demonstrations independently and does not
pretend that every taught algorithm improves freshness prediction. Its 256-pixel
preview resolution differs from the classifier's configured feature resolution.
Color histograms and LBP remain available in the existing analysis workflow.

LoG magnitude and zero-crossing maps are separate outputs. Harris response regions
are not individual corner counts. Optical-flow hue represents direction; brightness
is normalized within that frame pair, not an absolute speed scale. Camera movement
also contributes to flow. Unrelated fruit images are not a valid motion experiment.
Normalization can amplify tiny responses; these previews are educational and are
not calibrated defect maps or food-safety measurements.

## Configuration and validation

`FRESHLIFE_COURSE_PREVIEW_SIZE` (128–512),
`FRESHLIFE_COURSE_MAX_KEYPOINTS` (10–500), and
`FRESHLIFE_COURSE_FREQUENCY_SIGMA` control bounded demonstration workloads from `.env`.
Standard illustrative operator kernels are defined with the algorithm code.
The shared API upload limits, decoding checks and inference semaphore also apply.
Images are processed in memory, with no additional cloud model calls.

Backend tests cover decodable visual outputs, the technique inventory, missing
second-frame behavior, zero-feature images, zero motion, known translation, invalid
uploads, and oversize second frames. Mobile tests cover gallery upload and rendering
purpose, image and no-feature feedback. Hardware capture still requires normal
camera permissions on the user's device.
