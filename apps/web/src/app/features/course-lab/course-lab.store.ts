import { DestroyRef, Injectable, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { finalize, take } from 'rxjs';
import { ApiService } from '../../core/api/api.service';
import { LabResult } from '../../core/models/course-lab';
import { apiError } from '../../core/services/api-error';
import { ImageSlots } from '../../shared/state/image-slots';

/** Course lab state. Provided by CourseLabComponent, so it resets on every visit. */
@Injectable()
export class CourseLabStore {
  private readonly api = inject(ApiService);
  private readonly destroyRef = inject(DestroyRef);
  private readonly images = new ImageSlots(2);
  readonly files = this.images.files;
  readonly previews = this.images.previews;
  readonly result = signal<LabResult | null>(null);
  readonly busy = signal(false);
  readonly error = signal('');

  constructor() {
    this.destroyRef.onDestroy(() => this.images.dispose());
  }

  select(file: File, index: number): void {
    if (this.busy()) return;
    this.images.set(index, file);
    this.result.set(null);
    this.error.set('');
  }

  clearSecond(): void {
    if (this.busy()) return;
    this.images.set(1, null);
    this.result.set(null);
  }

  run(): void {
    const [first, second] = this.files();
    if (!first || this.busy()) return;
    this.busy.set(true);
    this.error.set('');
    this.result.set(null);
    this.api
      .courseLab(first, second)
      .pipe(
        take(1),
        takeUntilDestroyed(this.destroyRef),
        finalize(() => this.busy.set(false)),
      )
      .subscribe({
        next: (value) => this.result.set(value),
        error: (error: unknown) => this.error.set(apiError(error)),
      });
  }
}
