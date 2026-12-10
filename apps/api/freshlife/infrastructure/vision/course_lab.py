"""Bounded course demonstrations, separate from the trained classifier feature contract."""

import cv2
import numpy as np
from skimage.feature import hog

from freshlife.core.config import Settings
from freshlife.domain.models import CourseLab, TechniqueOutput
from freshlife.infrastructure.vision.inspector import encode_preview
from freshlife.infrastructure.vision.processing import decode_image


def display(values: np.ndarray) -> np.ndarray:
    return cv2.normalize(values, None, 0, 255, cv2.NORM_MINMAX).astype(np.uint8)


class OpenCVCourseLab:
    """CourseLabRunner adapter bound to injected settings."""

    def __init__(self, settings: Settings):
        self.settings = settings

    def run(self, content: bytes, second: bytes | None = None) -> CourseLab:
        return run_lab(content, self.settings, second)


def run_lab(content: bytes, settings: Settings, second: bytes | None = None) -> CourseLab:
    original = decode_image(content, settings)
    size = settings.course_preview_size
    frame = cv2.resize(original, (size, size))
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    outputs: list[TechniqueOutput] = []

    def add(key, title, purpose, image, interpretation, metrics=None, status="complete"):
        outputs.append(
            TechniqueOutput(
                id=key,
                title=title,
                purpose=purpose,
                image=encode_preview(image),
                interpretation=interpretation,
                metrics=metrics or {},
                status=status,
            )
        )

    add(
        "acquisition",
        "Image acquisition",
        "Capture and normalize an image for reproducible analysis.",
        frame,
        "EXIF orientation corrected; preview resized. Original dimensions below.",
        {"width": original.shape[1], "height": original.shape[0]},
    )
    add(
        "grayscale",
        "Digital image representation",
        "Represent intensity separately from color.",
        gray,
        "Brighter pixels have larger grayscale intensity values.",
    )
    add(
        "equalization",
        "Histogram equalization",
        "Redistribute grayscale intensities to increase global contrast.",
        cv2.equalizeHist(gray),
        "Enhancement may also amplify background detail and noise.",
    )
    clahe = cv2.createCLAHE(clipLimit=2, tileGridSize=(8, 8)).apply(gray)
    add(
        "clahe",
        "CLAHE enhancement",
        "Improve local contrast with bounded amplification.",
        clahe,
        "Demonstration always applies CLAHE; classification selects it adaptively.",
    )
    for key, title, result, purpose in [
        (
            "mean",
            "Mean spatial filter",
            cv2.blur(gray, (5, 5)),
            "Average local intensities to smooth noise.",
        ),
        (
            "gaussian",
            "Gaussian spatial filter",
            cv2.GaussianBlur(gray, (5, 5), 1),
            "Smooth intensity using distance-weighted neighbors.",
        ),
        (
            "median",
            "Median spatial filter",
            cv2.medianBlur(gray, 5),
            "Suppress isolated intensity outliers while retaining boundaries.",
        ),
    ]:
        add(
            key,
            title,
            purpose,
            result,
            "Compare smoothing and lost fine detail against the grayscale input.",
        )
    gx = cv2.Sobel(gray, cv2.CV_32F, 1, 0)
    gy = cv2.Sobel(gray, cv2.CV_32F, 0, 1)
    add(
        "sobel_x",
        "Sobel horizontal derivative",
        "Measure intensity change along the x direction.",
        display(np.abs(gx)),
        "Highlights predominantly vertical boundaries; absolute magnitude shown.",
    )
    add(
        "sobel_y",
        "Sobel vertical derivative",
        "Measure intensity change along the y direction.",
        display(np.abs(gy)),
        "Highlights predominantly horizontal boundaries; absolute magnitude shown.",
    )
    add(
        "gradient",
        "Gradient magnitude",
        "Combine directional derivatives into edge strength.",
        display(cv2.magnitude(gx, gy)),
        "Brightness represents local intensity change, not freshness.",
    )
    kernel = np.array([[-1, 0, 1]] * 3, dtype=np.float32)
    px = cv2.filter2D(gray, cv2.CV_32F, kernel)
    py = cv2.filter2D(gray, cv2.CV_32F, kernel.T)
    add(
        "prewitt",
        "Prewitt edges",
        "Estimate derivatives with uniform directional kernels.",
        display(cv2.magnitude(px, py)),
        "Compare its response with Sobel's weighted derivatives.",
    )
    smooth = cv2.GaussianBlur(gray, (5, 5), 1)
    log = cv2.Laplacian(smooth, cv2.CV_32F, ksize=3)
    neighbors = np.ones((3, 3), dtype=np.uint8)
    low = cv2.erode(log, neighbors)
    high = cv2.dilate(log, neighbors)
    crossings = (low < 0) & (high > 0) & ((high - low) > 0.02 * float(np.abs(log).max()))
    add(
        "log_edges",
        "LoG zero-crossing edges",
        "Locate sign changes in the smoothed second derivative.",
        crossings.astype(np.uint8) * 255,
        "Weak crossings are suppressed; noise and texture can still create edge responses.",
    )
    add(
        "log",
        "Laplacian of Gaussian",
        "Smooth noise before calculating second-order intensity change.",
        display(np.abs(log)),
        "Absolute LoG response; this is not a thresholded zero-crossing edge map.",
    )
    add(
        "canny",
        "Canny edge detector",
        "Find thin edges with smoothing, suppression and hysteresis.",
        cv2.Canny(gray, 80, 160),
        "Edges may include background and texture; they do not locate confirmed defects.",
    )
    frequency_outputs(gray, settings, add)
    corner_outputs(frame, gray, settings, add)
    _, visualization = hog(
        gray, orientations=9, pixels_per_cell=(16, 16), cells_per_block=(2, 2), visualize=True
    )
    add(
        "hog",
        "Histogram of Oriented Gradients",
        "Summarize local edge orientations for shape description.",
        display(visualization),
        "HOG contributes to the existing SVM; this preview uses the lab resolution.",
    )
    if second is None:
        outputs.append(
            TechniqueOutput(
                id="optical_flow",
                title="Optical flow",
                purpose="Estimate apparent motion between two ordered frames of the same scene.",
                interpretation="Add a later frame. A single photo cannot provide optical flow.",
                status="requires_second_frame",
            )
        )
    else:
        motion_outputs(frame, gray, second, settings, add)
    return CourseLab(
        techniques=outputs,
        notes=[
            "Course demonstrations do not add untrained features to the existing SVM.",
            "Keypoints and edges are not spoilage diagnoses. Outputs include background pixels.",
            "Optical flow needs nearby frames of the same scene; unrelated photos are unsuitable.",
            "Color-rendered previews explain techniques; they are not calibrated measurements.",
        ],
    )


def frequency_outputs(gray, settings, add):
    spectrum = np.fft.fftshift(np.fft.fft2(gray))
    add(
        "spectrum",
        "Fourier frequency spectrum",
        "Reveal low and high spatial-frequency content.",
        display(np.log1p(np.abs(spectrum))),
        "Log magnitude shown; low frequencies lie at the center.",
    )
    y, x = np.indices(gray.shape)
    radius = (x - gray.shape[1] // 2) ** 2 + (y - gray.shape[0] // 2) ** 2
    low = np.exp(-radius / (2 * settings.course_frequency_sigma**2))
    for key, mask, purpose in [
        (
            "frequency_lowpass",
            low,
            "Suppress high-frequency detail using a Gaussian frequency mask.",
        ),
        (
            "frequency_highpass",
            1 - low,
            "Suppress slowly varying content and emphasize rapid intensity changes.",
        ),
    ]:
        reconstructed = np.fft.ifft2(np.fft.ifftshift(spectrum * mask)).real
        add(
            key,
            key.replace("_", " ").title(),
            purpose,
            display(reconstructed),
            "Inverse FFT reconstruction normalized for display; compare with spatial filtering.",
        )


def corner_outputs(frame, gray, settings, add):
    harris = cv2.cornerHarris(np.float32(gray), 2, 3, 0.04)
    result = frame.copy()
    maximum = float(harris.max())
    if maximum > 0:
        result[harris > 0.01 * maximum] = (0, 0, 255)
    add(
        "harris",
        "Harris corner detection",
        "Detect neighborhoods changing strongly in two directions.",
        result,
        "Red response regions mark corner candidates, not individual defect counts.",
    )
    points = cv2.goodFeaturesToTrack(gray, settings.course_max_keypoints, 0.01, 7)
    result = frame.copy()
    if points is not None:
        for point in points.reshape(-1, 2):
            cv2.circle(result, tuple(np.round(point).astype(int)), 3, (0, 255, 0), 1)
    count = 0 if points is None else len(points)
    add(
        "interest_points",
        "Shi–Tomasi interest points",
        "Select well-localized points useful for tracking.",
        result,
        "Green circles show selected points; a smooth surface can contain none.",
        {"count": count},
        "complete" if count else "no_features",
    )
    detector = cv2.SIFT_create(nfeatures=settings.course_max_keypoints)
    keypoints, _ = detector.detectAndCompute(gray, None)
    result = cv2.drawKeypoints(
        frame, keypoints, None, flags=cv2.DRAW_MATCHES_FLAGS_DRAW_RICH_KEYPOINTS
    )
    add(
        "sift",
        "SIFT keypoints and descriptors",
        "Find scale-space extrema and describe local neighborhoods.",
        result,
        "Circles show scale; strokes show orientation. The SVM does not use SIFT descriptors.",
        {"keypoints": len(keypoints)},
        "complete" if keypoints else "no_features",
    )


def motion_outputs(frame, gray, second, settings, add):
    later = cv2.resize(decode_image(second, settings), (frame.shape[1], frame.shape[0]))
    next_gray = cv2.cvtColor(later, cv2.COLOR_BGR2GRAY)
    flow = cv2.calcOpticalFlowFarneback(gray, next_gray, None, 0.5, 3, 15, 3, 5, 1.2, 0)
    magnitude, angle = cv2.cartToPolar(flow[..., 0], flow[..., 1])
    hsv = np.zeros_like(frame)
    hsv[..., 0] = (angle * 90 / np.pi).astype(np.uint8)
    hsv[..., 1] = 255
    hsv[..., 2] = display(magnitude)
    add(
        "farneback",
        "Dense Farnebäck optical flow",
        "Estimate a displacement vector at every preview pixel.",
        cv2.cvtColor(hsv, cv2.COLOR_HSV2BGR),
        "Hue shows direction; brightness shows relative motion. Camera motion is included.",
        {"mean_preview_displacement_px": float(magnitude.mean())},
    )
    points = cv2.goodFeaturesToTrack(gray, settings.course_max_keypoints, 0.01, 7)
    output = later.copy()
    tracked = 0
    if points is not None:
        next_points, status, _ = cv2.calcOpticalFlowPyrLK(gray, next_gray, points, None)
        if next_points is not None and status is not None:
            for start, end, valid in zip(points, next_points, status, strict=True):
                if valid[0] and np.isfinite(end).all():
                    cv2.arrowedLine(
                        output,
                        tuple(np.round(start[0]).astype(int)),
                        tuple(np.round(end[0]).astype(int)),
                        (0, 255, 0),
                        1,
                    )
                    tracked += 1
    add(
        "lucas_kanade",
        "Sparse Lucas–Kanade optical flow",
        "Track selected interest points into the next frame.",
        output,
        "Arrows show displacements; tracking success does not guarantee correct correspondence.",
        {"tracked_points": tracked},
        "complete" if tracked else "no_features",
    )
