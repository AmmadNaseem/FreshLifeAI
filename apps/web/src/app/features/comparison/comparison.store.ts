import { DestroyRef, Injectable, computed, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { finalize, take } from 'rxjs';
import { ApiService } from '../../core/api/api.service';
import { Comparison } from '../../core/models/assessment';
import { apiError } from '../../core/services/api-error';
import { HistoryService } from '../../core/services/history.service';
import { ImageSlots } from '../../shared/state/image-slots';

/** Comparison page state. Provided by ComparisonComponent, so it resets on every visit. */
@Injectable()
export class ComparisonStore {
  private readonly api = inject(ApiService);
  private readonly history = inject(HistoryService);
  private readonly destroyRef = inject(DestroyRef);
  private readonly images = new ImageSlots(2);
  readonly files = this.images.files;
  readonly previews = this.images.previews;
  readonly busy = signal(false);
  readonly error = signal('');
  readonly result = signal<Comparison | null>(null);
  readonly ready = computed(() => this.files().every(Boolean) && !this.busy());

  constructor() {
    this.destroyRef.onDestroy(() => this.images.dispose());
  }

  select(file: File, index: number): void {
    if (this.busy()) return;
    this.images.set(index, file);
    this.result.set(null);
    this.error.set('');
  }

  compare(): void {
    const [first, second] = this.files();
    if (!first || !second || this.busy()) return;
    this.busy.set(true);
    this.error.set('');
    this.api
      .compare(first, second)
      .pipe(
        take(1),
        takeUntilDestroyed(this.destroyRef),
        finalize(() => this.busy.set(false)),
      )
      .subscribe({
        next: (result) => {
          this.result.set(result);
          this.history.add([result.first, result.second]);
        },
        error: (error: unknown) => this.error.set(apiError(error)),
      });
  }
}
