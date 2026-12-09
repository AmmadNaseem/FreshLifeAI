from functools import lru_cache
from pathlib import Path
from typing import Literal

from dotenv import load_dotenv
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict

ROOT = Path(__file__).resolve().parents[4]
load_dotenv(ROOT / ".env")


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_prefix="FRESHLIFE_", env_file=ROOT / ".env", extra="ignore"
    )
    app_name: str = "FreshLife AI"
    cors_origins: list[str] = ["http://localhost:4200"]
    model_path: Path = ROOT / "artifacts/classifier.joblib"
    dataset_path: Path = ROOT / "AgriFreshNETDataset"
    feature_mode: Literal["classical", "dino", "hybrid"] = "classical"
    dino_model: str = "facebook/dinov3-vits16-pretrain-lvd1689m"
    planner_provider: Literal["rules", "openai", "anthropic"] = "rules"
    llm_model: str = "gpt-4.1-mini"
    confidence_threshold: float = Field(default=0.65, ge=0, le=1)
    margin_threshold: float = Field(default=0.12, ge=0, le=1)
    verify_flip: bool = True
    max_upload_bytes: int = Field(default=10 * 1024 * 1024, gt=0)
    max_pixels: int = Field(default=20_000_000, gt=0)
    inference_concurrency: int = Field(default=2, ge=1, le=32)
    image_size: int = Field(default=128, ge=64)
    blur_threshold: float = 35
    min_brightness: float = 40
    max_brightness: float = 220
    noise_threshold: float = 12
    contrast_brightness_threshold: float = 85
    seed: int = 42
    test_fraction: float = Field(default=0.2, gt=0, lt=0.5)
    svm_c: float = Field(default=10, gt=0)
    cv_folds: int = Field(default=3, ge=2)


@lru_cache
def get_settings() -> Settings:
    return Settings()
