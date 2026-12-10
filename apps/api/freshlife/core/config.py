from functools import lru_cache
from ipaddress import IPv4Address, IPv4Network
from pathlib import Path
from typing import Literal

from pydantic import Field, SecretStr, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

ROOT = Path(__file__).resolve().parents[4]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_prefix="FRESHLIFE_", env_file=ROOT / ".env", extra="ignore", populate_by_name=True
    )
    app_name: str = "FreshLife AI"
    hotspot_host: IPv4Address = IPv4Address("192.168.137.1")
    api_port: int = Field(default=8000, ge=1024, le=65535)
    cors_origins: list[str] = ["http://localhost:4200"]
    model_path: Path = ROOT / "artifacts/classifier.joblib"
    dataset_path: Path = ROOT / "AgriFreshNETDataset"
    feature_mode: Literal["classical", "dino", "hybrid"] = "classical"
    dino_model: str = "facebook/dinov3-vits16-pretrain-lvd1689m"
    dino_revision: str = "114c1379950215c8b35dfcd4e90a5c251dde0d32"
    planner_provider: Literal["rules", "gemini", "groq", "openai", "anthropic"] = "rules"
    llm_model: str = "openai/gpt-oss-20b"
    gemini_model: str = "gemini-3.1-flash-lite"
    groq_model: str = "openai/gpt-oss-20b"
    gemini_base_url: str = "https://generativelanguage.googleapis.com/v1beta/openai/"
    groq_base_url: str = "https://api.groq.com/openai/v1"
    gemini_api_key: SecretStr | None = Field(default=None, validation_alias="GEMINI_API_KEY")
    groq_api_key: SecretStr | None = Field(default=None, validation_alias="GROQ_API_KEY")
    openai_api_key: SecretStr | None = Field(default=None, validation_alias="OPENAI_API_KEY")
    anthropic_api_key: SecretStr | None = Field(default=None, validation_alias="ANTHROPIC_API_KEY")
    llm_temperature: float = Field(default=0, ge=0, le=2)
    llm_timeout_seconds: float = Field(default=12, gt=0, le=120)
    llm_max_retries: int = Field(default=0, ge=0, le=5)
    planner_fallback_enabled: bool = True
    health_timeout_seconds: float = Field(default=3, gt=0)
    log_level: Literal["debug", "info", "warning", "error"] = "info"
    mobile_api_base_url: str = "http://192.168.137.1:8000"
    mobile_request_timeout_seconds: int = Field(default=90, gt=0)
    mobile_connection_timeout_seconds: int = Field(default=10, gt=0)
    mobile_photo_max_width: int = Field(default=2500, ge=128)
    mobile_photo_quality: int = Field(default=92, ge=1, le=100)
    mobile_history_limit: int = Field(default=30, ge=1)
    mobile_onboarding_enabled: bool = True
    mobile_scan_duration_ms: int = Field(default=3000, ge=100)
    web_api_base_url: str = "/api/v1"
    web_proxy_target: str = "http://127.0.0.1:8000"
    hotspot_subnet: IPv4Network = IPv4Network("192.168.137.0/24")
    confidence_threshold: float = Field(default=0.65, ge=0, le=1)
    margin_threshold: float = Field(default=0.12, ge=0, le=1)
    verify_flip: bool = True
    # Zero-shot check that rejects uploads that are not a fruit or vegetable.
    produce_gate: Literal["clip", "off"] = "clip"
    produce_gate_model: str = "openai/clip-vit-base-patch32"
    produce_gate_threshold: float = Field(default=0.5, ge=0, le=1)
    produce_gate_fail_open: bool = True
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
    dino_batch_size: int = Field(default=16, ge=1, le=128)
    hf_token: SecretStr | None = Field(default=None, validation_alias="HF_TOKEN")
    course_preview_size: int = Field(default=256, ge=128, le=512)
    course_max_keypoints: int = Field(default=150, ge=10, le=500)
    course_frequency_sigma: float = Field(default=25, gt=0, le=128)

    @field_validator("model_path", "dataset_path")
    @classmethod
    def resolve_project_path(cls, value: Path) -> Path:
        return value if value.is_absolute() else ROOT / value


@lru_cache
def get_settings() -> Settings:
    return Settings()
