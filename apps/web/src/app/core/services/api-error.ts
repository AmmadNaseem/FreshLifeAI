import { HttpErrorResponse } from '@angular/common/http';

export function apiError(error: unknown): string {
  const detail: unknown = error instanceof HttpErrorResponse ? error.error?.detail : null;
  return typeof detail === 'string'
    ? detail
    : 'Unable to complete analysis. Check the API connection and try again.';
}
