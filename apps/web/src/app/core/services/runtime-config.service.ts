import { Injectable } from '@angular/core';

/** Public web settings from `public/config.json`, generated from the root `.env`. */
export interface RuntimeConfig {
  /** FRESHLIFE_WEB_API_BASE_URL */
  apiBaseUrl: string;
  /** FRESHLIFE_MAX_UPLOAD_BYTES */
  maxUploadBytes: number;
  /** FRESHLIFE_WEB_HISTORY_LIMIT */
  historyLimit: number;
  /** FRESHLIFE_WEB_PHOTO_MAX_WIDTH */
  photoMaxWidth: number;
  /** FRESHLIFE_WEB_PHOTO_QUALITY, 1-100 */
  photoQuality: number;
}

const positiveIntegers = [
  'maxUploadBytes',
  'historyLimit',
  'photoMaxWidth',
  'photoQuality',
] as const;

@Injectable({ providedIn: 'root' })
export class RuntimeConfigService {
  private value: RuntimeConfig | null = null;

  get apiBaseUrl(): string {
    return this.config.apiBaseUrl;
  }
  get maxUploadBytes(): number {
    return this.config.maxUploadBytes;
  }
  get historyLimit(): number {
    return this.config.historyLimit;
  }
  get photoMaxWidth(): number {
    return this.config.photoMaxWidth;
  }
  /** JPEG quality as the 0-1 fraction that canvas encoders expect. */
  get photoQuality(): number {
    return this.config.photoQuality / 100;
  }

  async load(): Promise<void> {
    const response = await fetch('config.json', { cache: 'no-store' });
    if (!response.ok)
      throw new Error('Generate the public client configuration before starting the web app.');
    const value: unknown = await response.json();
    if (!isRuntimeConfig(value)) throw new Error('The public client configuration is invalid.');
    this.value = { ...value, apiBaseUrl: value.apiBaseUrl.replace(/\/$/, '') };
  }

  private get config(): RuntimeConfig {
    if (!this.value) throw new Error('The public client configuration has not been loaded.');
    return this.value;
  }
}

function isRuntimeConfig(value: unknown): value is RuntimeConfig {
  if (typeof value !== 'object' || value === null) return false;
  const config = value as Partial<Record<keyof RuntimeConfig, unknown>>;
  return (
    typeof config.apiBaseUrl === 'string' &&
    config.apiBaseUrl.length > 0 &&
    positiveIntegers.every((key) => {
      const item = config[key];
      return typeof item === 'number' && Number.isInteger(item) && item > 0;
    }) &&
    (config.photoQuality as number) <= 100
  );
}
