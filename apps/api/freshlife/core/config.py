from functools import lru_cache
from ipaddress import IPv4Address, IPv4Network
from pathlib import Path
from typing import Any, Literal

from pydantic import Field, SecretStr, ValidationError, field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

ROOT = Path(__file__).resolve().parents[4]


class ConfigurationError(ValueError):
    """The environment is missing a setting or holds an invalid one."""


class Settings(BaseSettings):
    """Every value comes from the root .env (or the process environment); there are no
    built-in defaults. Each key is documented in .env.example. Only provider credentials
    are optional. Restart the API after editing .env; no rebuild is needed."""

    model_config = SettingsConfigDict(
        env_prefix="FRESHLIFE_", env_file=ROOT / ".env", extra="ignore", populate_by_name=True
    )
    app_name: str
    hotspot_host: IPv4Address
    local_host: IPv4Address
    api_port: int = Field(ge=1024, le=65535)
    cors_origins: list[str]
    model_path: Path
    dataset_path: Path
    feature_mode: Literal["classical", "dino", "hybrid"]
    dino_model: str
    dino_revision: str
    planner_provider: Literal["rules", "gemini", "groq", "openai", "anthropic"]
    llm_model: str
    gemini_model: str
    groq_model: str
    gemini_base_url: str
    groq_base_url: str
    # Local Ollama server (OpenAI-compatible endpoint): no quota, photos stay on the machine.
    ollama_model: str
    ollama_base_url: str
    gemini_api_key: SecretStr | None = Field(default=None, validation_alias="GEMINI_API_KEY")
    groq_api_key: SecretStr | None = Field(default=None, validation_alias="GROQ_API_KEY")
    # Ollama ignores the key, but the OpenAI client needs a non-empty one.
    ollama_api_key: SecretStr | None = Field(default=None, validation_alias="OLLAMA_API_KEY")
    openai_api_key: SecretStr | None = Field(default=None, validation_alias="OPENAI_API_KEY")
    anthropic_api_key: SecretStr | None = Field(default=None, validation_alias="ANTHROPIC_API_KEY")
    llm_temperature: float = Field(ge=0, le=2)
    llm_timeout_seconds: float = Field(gt=0, le=120)
    llm_max_retries: int = Field(ge=0, le=5)
    planner_fallback_enabled: bool
    health_timeout_seconds: float = Field(gt=0)
    log_level: Literal["debug", "info", "warning", "error"]
    mobile_api_base_url: str
    mobile_legacy_api_base_urls: list[str]
    mobile_request_timeout_seconds: int = Field(gt=0)
    mobile_connection_timeout_seconds: int = Field(gt=0)
    mobile_photo_max_width: int = Field(ge=128)
    mobile_photo_quality: int = Field(ge=1, le=100)
    mobile_history_limit: int = Field(ge=1)
    mobile_onboarding_enabled: bool
    mobile_scan_duration_ms: int = Field(ge=100)
    web_api_base_url: str
    web_proxy_target: str
    web_dev_host: str
    web_dev_port: int = Field(ge=1024, le=65535)
    web_history_limit: int = Field(ge=1)
    web_photo_max_width: int = Field(ge=128)
    web_photo_quality: int = Field(ge=1, le=100)
    hotspot_subnet: IPv4Network
    confidence_threshold: float = Field(ge=0, le=1)
    margin_threshold: float = Field(ge=0, le=1)
    verify_flip: bool
    # Zero-shot check that rejects uploads that are not a fruit or vegetable.
    produce_gate: Literal["clip", "off"]
    produce_gate_model: str
    produce_gate_threshold: float = Field(ge=0, le=1)
    produce_gate_fail_open: bool
    max_upload_bytes: int = Field(gt=0)
    max_pixels: int = Field(gt=0)
    inference_concurrency: int = Field(ge=1, le=32)
    image_size: int = Field(ge=64)
    # What the classifier and the open-set check look at. "centre": the whole photo, as the
    # DINO processor's centre square (cuts the ends off tall or wide items). "produce": a
    # square around the produce found on a plain background, with this margin, resized to
    # the model's input size (the whole photo, letterboxed, when no produce is found).
    model_input_crop: Literal["centre", "produce"]
    model_crop_margin: float = Field(ge=0, le=0.5)
    # Quality is measured at this square size, on the produce foreground when the
    # background can be separated (spoilage_map_background_distance and friends).
    quality_size: int = Field(ge=128, le=2048)
    min_detail_threshold: float = Field(ge=0)
    blur_effect_threshold: float = Field(gt=0, lt=1)
    blur_effect_unrecoverable: float = Field(gt=0, le=1)
    min_brightness: float
    max_brightness: float
    extreme_min_brightness: float = Field(ge=0, le=255)
    extreme_max_brightness: float = Field(ge=0, le=255)
    # Recovery operations the planner may choose for blurred or badly exposed photos.
    sharpen_methods: list[Literal["unsharp_mask", "wiener", "richardson_lucy"]]
    unsharp_sigma: float = Field(gt=0, le=20)
    unsharp_amount: float = Field(gt=0, le=5)
    deconvolution_size: int = Field(ge=128, le=2048)
    deconvolution_psf_sigma: float = Field(gt=0, le=20)
    wiener_balance: float = Field(gt=0, le=10)
    richardson_lucy_iterations: int = Field(ge=1, le=200)
    exposure_gamma: float = Field(gt=1, le=4)
    noise_threshold: float
    contrast_brightness_threshold: float
    seed: int
    test_fraction: float = Field(gt=0, lt=0.5)
    svm_c: float = Field(gt=0)
    cv_folds: int = Field(ge=2)
    dino_batch_size: int = Field(ge=1, le=128)
    hf_token: SecretStr | None = Field(default=None, validation_alias="HF_TOKEN")
    course_preview_size: int = Field(ge=128, le=512)
    course_max_keypoints: int = Field(ge=10, le=500)
    course_frequency_sigma: float = Field(gt=0, le=128)
    # Spoilage map: occlusion sensitivity over the classifier plus LAB defect outlines.
    spoilage_map_enabled: bool
    spoilage_map_size: int = Field(ge=64, le=1024)
    spoilage_map_grid: int = Field(ge=2, le=16)
    spoilage_map_window: int = Field(ge=1, le=8)
    spoilage_map_heat_scale: float = Field(gt=0, le=20)
    spoilage_map_alpha: float = Field(gt=0, le=1)
    spoilage_map_outline_fill: float = Field(ge=0, le=1)
    spoilage_map_jpeg_quality: int = Field(ge=1, le=100)
    spoilage_map_background_distance: float = Field(gt=0)
    spoilage_map_shadow_lightness: float = Field(gt=0)
    spoilage_map_lightness_drop: float = Field(gt=0)
    spoilage_map_color_distance: float = Field(gt=0)
    spoilage_map_texture_threshold: float = Field(gt=0)
    spoilage_map_min_region_fraction: float = Field(gt=0, lt=1)
    spoilage_map_max_regions: int = Field(ge=1, le=50)
    # LangGraph agent: total plan-classify-verify passes when verification is uncertain.
    agent_max_attempts: int = Field(ge=1, le=8)
    # Versioned, cited storage knowledge base, and who phrases the advice from it.
    knowledge_path: Path
    advice_writer: Literal["template", "llm"]
    # recovery: re-plan only photos that need recovery (blur or bad exposure).
    agent_retry_scope: Literal["recovery", "always"]
    # A Fresh result is not verified above this discoloured share (spoilage map, %).
    fresh_max_discoloured_percent: float = Field(gt=0, le=100)
    # Open-set check: is the item one of the trained produce kinds?
    open_set_enabled: bool
    open_set_rule: Literal["either", "both", "clip", "ood"]
    open_set_clip_threshold: float = Field(ge=0, le=1)
    open_set_ood_threshold: float = Field(gt=0)
    open_set_stats_path: Path
    open_set_target_accept: float = Field(gt=0.5, lt=1)
    # Items outside the trained classes: CLIP vocabulary plus a vision language model.
    produce_vocabulary_path: Path
    estimate_top_k: int = Field(ge=1, le=20)
    estimate_clip_min_probability: float = Field(ge=0, le=1)
    estimate_vision_min_confidence: float = Field(ge=0, le=1)
    vision_provider: Literal["gemini", "groq", "ollama", "openai", "anthropic", "off"]
    vision_model: str
    # Tried when the first vision model fails (for example HTTP 503 when overloaded).
    vision_fallback_provider: Literal["gemini", "groq", "ollama", "openai", "anthropic", "off"]
    vision_fallback_model: str
    vision_timeout_seconds: float = Field(gt=0, le=120)
    vision_max_retries: int = Field(ge=0, le=5)
    # Output-token cap for one vision answer; it must stay under the provider's per-minute
    # output limit (Groq's free tier rejects a request asking for more than 1000).
    vision_max_output_tokens: int = Field(gt=0, le=8192)
    vision_image_size: int = Field(ge=224, le=2048)
    vision_jpeg_quality: int = Field(ge=1, le=100)
    # Retrieval (RAG) over the storage sources, for items outside the trained classes.
    rag_sources_path: Path
    rag_index_path: Path
    rag_embedding_model: str
    rag_embedding_revision: str
    rag_query_prefix: str
    rag_pooling: Literal["cls", "mean"]
    rag_top_k: int = Field(ge=1, le=50)
    rag_min_score: float = Field(ge=-1, le=1)
    rag_batch_size: int = Field(ge=1, le=256)

    @model_validator(mode="after")
    def check_quality_bounds(self) -> "Settings":
        if self.blur_effect_unrecoverable <= self.blur_effect_threshold:
            raise ValueError(
                "FRESHLIFE_BLUR_EFFECT_UNRECOVERABLE must exceed FRESHLIFE_BLUR_EFFECT_THRESHOLD."
            )
        if not (
            self.extreme_min_brightness
            < self.min_brightness
            < self.max_brightness
            < self.extreme_max_brightness
        ):
            raise ValueError(
                "Brightness bounds must satisfy FRESHLIFE_EXTREME_MIN_BRIGHTNESS < "
                "FRESHLIFE_MIN_BRIGHTNESS < FRESHLIFE_MAX_BRIGHTNESS < "
                "FRESHLIFE_EXTREME_MAX_BRIGHTNESS."
            )
        return self

    @field_validator("local_host")
    @classmethod
    def require_loopback(cls, value: IPv4Address) -> IPv4Address:
        if not value.is_loopback:
            raise ValueError("FRESHLIFE_LOCAL_HOST must be a loopback address, such as 127.0.0.1.")
        return value

    @field_validator(
        "model_path",
        "dataset_path",
        "knowledge_path",
        "open_set_stats_path",
        "produce_vocabulary_path",
        "rag_sources_path",
        "rag_index_path",
    )
    @classmethod
    def resolve_project_path(cls, value: Path) -> Path:
        return value if value.is_absolute() else ROOT / value


def env_name(field: str) -> str:
    alias = Settings.model_fields[field].validation_alias
    return alias if isinstance(alias, str) else f"FRESHLIFE_{field.upper()}"


def load_settings(**overrides: Any) -> Settings:
    """Reads the settings, naming every missing or invalid key on failure.

    Keyword arguments override the environment (tests pass ``_env_file=None`` to
    ignore the .env file and read only the process environment).
    """
    try:
        # Values arrive from the environment, which static checkers cannot see.
        return Settings(**overrides)  # pyright: ignore[reportCallIssue]
    except ValidationError as error:
        missing = sorted(
            env_name(str(item["loc"][0])) for item in error.errors() if item["type"] == "missing"
        )
        invalid = [
            f"{env_name(str(item['loc'][0]))}: {item['msg']}"
            if item["loc"]
            else item["msg"].removeprefix("Value error, ")
            for item in error.errors()
            if item["type"] != "missing"
        ]
        problems = []
        if missing:
            problems.append("missing " + ", ".join(missing))
        if invalid:
            problems.append("invalid " + "; ".join(invalid))
        raise ConfigurationError(
            f"FreshLife configuration error ({ROOT / '.env'}): {'. '.join(problems)}. "
            "Copy the keys from .env.example."
        ) from None


@lru_cache
def get_settings() -> Settings:
    return load_settings()
