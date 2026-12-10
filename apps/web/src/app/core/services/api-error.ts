import { HttpErrorResponse } from '@angular/common/http';

/** Header the API sets when an upload is rejected because it is not fruit or vegetable. */
export const API_ERROR_HEADER = 'X-FreshLife-Error';

export const NOT_PRODUCE_MESSAGE =
  'This photo does not look like a fruit or vegetable. Please upload a fruit or vegetable.';

export function isNotProduceError(error: unknown): boolean {
  return (
    error instanceof HttpErrorResponse && error.headers.get(API_ERROR_HEADER) === 'not_produce'
  );
}

export function apiError(error: unknown): string {
  if (isNotProduceError(error)) return NOT_PRODUCE_MESSAGE;
  const detail: unknown = error instanceof HttpErrorResponse ? error.error?.detail : null;
  return typeof detail === 'string'
    ? detail
    : 'Unable to complete analysis. Check the API connection and try again.';
}
