import base64
import io

import cv2
import numpy as np
from fastapi.testclient import TestClient
from PIL import Image

from freshlife.api.app import create_app
from freshlife.core.config import load_settings
from freshlife.infrastructure.vision.course_lab import run_lab


def encode(pixels):
    output = io.BytesIO()
    Image.fromarray(pixels).save(output, format="PNG")
    return output.getvalue()


def scene():
    return np.random.default_rng(42).integers(0, 256, (256, 256, 3), dtype=np.uint8)


def test_single_image_covers_course_and_requests_real_second_frame():
    result = run_lab(encode(scene()), load_settings(_env_file=None))
    outputs = {item.id: item for item in result.techniques}
    assert {
        "acquisition",
        "grayscale",
        "equalization",
        "clahe",
        "mean",
        "gaussian",
        "median",
        "sobel_x",
        "sobel_y",
        "gradient",
        "prewitt",
        "log",
        "canny",
        "spectrum",
        "frequency_lowpass",
        "frequency_highpass",
        "harris",
        "interest_points",
        "sift",
        "hog",
    } <= outputs.keys()
    assert outputs["optical_flow"].status == "requires_second_frame"
    assert outputs["optical_flow"].image is None
    for item in result.techniques:
        assert item.purpose and item.interpretation
        if item.image:
            decoded = cv2.imdecode(
                np.frombuffer(base64.b64decode(item.image.split(",")[1]), np.uint8),
                cv2.IMREAD_COLOR,
            )
            assert decoded is not None and decoded.shape[:2] == (256, 256)


def test_flat_images_handle_missing_features_and_zero_motion():
    photo = encode(np.zeros((256, 256, 3), dtype=np.uint8))
    outputs = {
        item.id: item for item in run_lab(photo, load_settings(_env_file=None), photo).techniques
    }
    assert outputs["sift"].status == "no_features"
    assert outputs["interest_points"].metrics["count"] == 0
    assert outputs["lucas_kanade"].status == "no_features"
    assert outputs["farneback"].metrics["mean_preview_displacement_px"] == 0


def test_translated_scene_produces_motion():
    pixels = scene()
    later = cv2.warpAffine(pixels, np.float32([[1, 0, 3], [0, 1, 2]]), (256, 256))
    outputs = {
        item.id: item
        for item in run_lab(encode(pixels), load_settings(_env_file=None), encode(later)).techniques
    }
    assert outputs["farneback"].metrics["mean_preview_displacement_px"] > 1
    assert outputs["lucas_kanade"].metrics["tracked_points"] > 0


def test_lab_upload_validation_and_optional_second_image():
    app = create_app(
        load_settings(_env_file=None, planner_provider="rules", max_upload_bytes=300_000)
    )
    with TestClient(app) as client:
        first = ("first.png", encode(scene()), "image/png")
        response = client.post("/api/v1/course-lab", files={"file": first})
        assert response.status_code == 200
        assert (
            client.post(
                "/api/v1/course-lab",
                files={"file": first, "second": ("bad.png", b"invalid", "image/png")},
            ).status_code
            == 422
        )
        assert (
            client.post(
                "/api/v1/course-lab",
                files={"file": first, "second": ("big.png", b"x" * 300_001, "image/png")},
            ).status_code
            == 413
        )
