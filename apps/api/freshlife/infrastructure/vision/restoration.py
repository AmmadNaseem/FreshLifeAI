"""Bounded recovery operations for blurred or badly exposed photos."""

import cv2
import numpy as np
from skimage.restoration import richardson_lucy, wiener

from freshlife.core.config import Settings


def correct_exposure(image: np.ndarray, correction: str, gamma: float) -> np.ndarray:
    exponent = 1 / gamma if correction == "brighten" else gamma
    table = (np.linspace(0, 1, 256) ** exponent * 255).round().astype(np.uint8)
    return cv2.LUT(image, table)


def gaussian_psf(sigma: float) -> np.ndarray:
    radius = max(1, int(np.ceil(3 * sigma)))
    kernel = cv2.getGaussianKernel(2 * radius + 1, sigma)
    return kernel @ kernel.T


def working_copy(image: np.ndarray, size: int) -> np.ndarray:
    scale = size / max(image.shape[:2])
    if scale >= 1:
        return image
    height, width = image.shape[:2]
    target = (max(1, round(width * scale)), max(1, round(height * scale)))
    return cv2.resize(image, target, interpolation=cv2.INTER_AREA)


def deconvolve(image: np.ndarray, method: str, settings: Settings) -> np.ndarray:
    psf = gaussian_psf(settings.deconvolution_psf_sigma)
    pad = psf.shape[0]
    channels = []
    for channel in cv2.split(image.astype(np.float64) / 255):
        # Reflect padding keeps the frame edges from ringing.
        padded = cv2.copyMakeBorder(channel, pad, pad, pad, pad, cv2.BORDER_REFLECT)
        if method == "wiener":
            restored = wiener(padded, psf, settings.wiener_balance, clip=True)
        else:
            restored = richardson_lucy(
                padded, psf, num_iter=settings.richardson_lucy_iterations, clip=True
            )
        channels.append(restored[pad:-pad, pad:-pad])
    return (np.clip(cv2.merge(channels), 0, 1) * 255).round().astype(np.uint8)


def sharpen(image: np.ndarray, method: str, settings: Settings) -> np.ndarray:
    """Sharpens at the deconvolution working size, so every method sees the same scale."""
    work = working_copy(image, settings.deconvolution_size)
    if method == "unsharp_mask":
        blurred = cv2.GaussianBlur(work, (0, 0), settings.unsharp_sigma)
        return cv2.addWeighted(
            work, 1 + settings.unsharp_amount, blurred, -settings.unsharp_amount, 0
        )
    if method in {"wiener", "richardson_lucy"}:
        return deconvolve(work, method, settings)
    raise ValueError(f"Unknown sharpening method: {method}")
