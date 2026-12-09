import io
import warnings

import cv2
import numpy as np
from PIL import Image, ImageOps, UnidentifiedImageError
from skimage.feature import hog, local_binary_pattern

from freshlife.core.config import Settings
from freshlife.domain.models import AnalysisPlan, ImageQuality


def decode_image(content: bytes, settings: Settings) -> np.ndarray:
    if not content or len(content) > settings.max_upload_bytes:
        raise ValueError("Choose a nonempty image under the upload limit.")
    try:
        with warnings.catch_warnings():
            warnings.simplefilter("error", Image.DecompressionBombWarning)
            with Image.open(io.BytesIO(content)) as image:
                if image.format not in {"JPEG", "PNG", "WEBP"}:
                    raise ValueError("Supported formats are JPEG, PNG, and WebP.")
                if image.width * image.height > settings.max_pixels:
                    raise ValueError("Image dimensions exceed the pixel limit.")
                if min(image.size) < 64:
                    raise ValueError("Image must be at least 64 pixels on each side.")
                rgb = np.asarray(ImageOps.exif_transpose(image).convert("RGB"))
    except (
        UnidentifiedImageError,
        OSError,
        Image.DecompressionBombError,
        Image.DecompressionBombWarning,
    ) as error:
        raise ValueError("Image could not be decoded safely.") from error
    return cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)


def assess_quality(image: np.ndarray, settings: Settings) -> ImageQuality:
    # Normalize measurement resolution so a high-resolution upload has the same thresholds.
    gray = cv2.cvtColor(cv2.resize(image, (512, 512)), cv2.COLOR_BGR2GRAY)
    blur = float(cv2.Laplacian(gray, cv2.CV_64F).var())
    brightness = float(gray.mean())
    residual = gray.astype(float) - cv2.medianBlur(gray, 3).astype(float)
    noise = float(np.median(np.abs(residual)) * 1.4826)
    issues = []
    if blur < settings.blur_threshold:
        issues.append("Image is blurred or has too little detail. Retake in focus.")
    if not settings.min_brightness <= brightness <= settings.max_brightness:
        issues.append("Lighting is too dark or too bright. Use even natural light.")
    return ImageQuality(
        blur_score=blur, brightness=brightness, noise=noise, acceptable=not issues, issues=issues
    )


def preprocess(image: np.ndarray, plan: AnalysisPlan) -> np.ndarray:
    result = cv2.medianBlur(image, 3) if plan.denoise else image.copy()
    if plan.enhance_contrast:
        lab = cv2.cvtColor(result, cv2.COLOR_BGR2LAB)
        lab[:, :, 0] = cv2.createCLAHE(clipLimit=2, tileGridSize=(8, 8)).apply(lab[:, :, 0])
        result = cv2.cvtColor(lab, cv2.COLOR_LAB2BGR)
    return result


def classical_features(image: np.ndarray, size: int) -> np.ndarray:
    resized = cv2.resize(image, (size, size))
    hsv = cv2.cvtColor(resized, cv2.COLOR_BGR2HSV)
    hist = cv2.calcHist([hsv], [0, 1, 2], None, [12, 4, 4], [0, 180, 0, 256, 0, 256])
    hist = cv2.normalize(hist, None).flatten()
    gray = cv2.cvtColor(resized, cv2.COLOR_BGR2GRAY)
    lbp = local_binary_pattern(gray, 8, 1, method="uniform")
    texture, _ = np.histogram(lbp, bins=10, range=(0, 10), density=True)
    gradients = hog(gray, orientations=9, pixels_per_cell=(16, 16), cells_per_block=(2, 2))
    return np.concatenate([hist, texture, gradients]).astype(np.float32)


def visual_indicators(image: np.ndarray) -> dict[str, float]:
    hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    brown = cv2.inRange(hsv, (5, 45, 20), (25, 255, 150))
    edges = cv2.Canny(cv2.cvtColor(image, cv2.COLOR_BGR2GRAY), 80, 160)
    return {
        "brown_pixel_fraction": float(np.mean(brown > 0)),
        "edge_density": float(np.mean(edges > 0)),
    }
