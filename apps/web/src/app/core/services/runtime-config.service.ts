import { Injectable } from '@angular/core';

@Injectable({ providedIn: 'root' })
export class RuntimeConfigService {
  apiBaseUrl = '/api/v1';
  maxUploadBytes = 10485760;

  async load(): Promise<void> {
    const response = await fetch('config.json', { cache: 'no-store' });
    if (!response.ok)
      throw new Error('Generate the public client configuration before starting the web app.');
    const value: unknown = await response.json();
    if (
      typeof value !== 'object' ||
      value === null ||
      !('apiBaseUrl' in value) ||
      typeof value.apiBaseUrl !== 'string' ||
      !('maxUploadBytes' in value) ||
      typeof value.maxUploadBytes !== 'number' ||
      value.maxUploadBytes <= 0
    ) {
      throw new Error('The public client configuration is invalid.');
    }
    this.apiBaseUrl = value.apiBaseUrl.replace(/\/$/, '');
    this.maxUploadBytes = value.maxUploadBytes;
  }
}
