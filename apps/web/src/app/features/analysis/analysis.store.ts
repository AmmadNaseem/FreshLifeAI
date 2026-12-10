import { DestroyRef, Injectable, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { finalize, take } from 'rxjs';
import { ApiService } from '../../core/api/api.service';
import { Assessment, Inspection } from '../../core/models/assessment';
import { apiError } from '../../core/services/api-error';
import { HistoryService } from '../../core/services/history.service';

export type AnalysisStage =
  'upload' | 'quality' | 'planner' | 'classical' | 'dino' | 'results' | 'verification';

/** Analysis page state. Provided by AnalysisComponent, so it resets on every visit. */
@Injectable()
export class AnalysisStore {
  private readonly api = inject(ApiService);
  private readonly history = inject(HistoryService);
  private readonly destroyRef = inject(DestroyRef);
  readonly file = signal<File | null>(null);
  readonly preview = signal('');
  readonly inspection = signal<Inspection | null>(null);
  readonly report = signal<Assessment | null>(null);
  readonly stage = signal<AnalysisStage>('upload');
  readonly busy = signal(false);
  readonly error = signal('');
  constructor() {
    this.destroyRef.onDestroy(() => {
      if (this.preview()) URL.revokeObjectURL(this.preview());
    });
  }
  select(file: File): void {
    if (this.busy()) return;
    if (this.preview()) URL.revokeObjectURL(this.preview());
    this.file.set(file);
    this.preview.set(URL.createObjectURL(file));
    this.inspection.set(null);
    this.report.set(null);
    this.stage.set('upload');
    this.error.set('');
  }
  async example(name: string): Promise<void> {
    if (this.busy()) return;
    try {
      const response = await fetch(`/examples/${name}.jpg`);
      if (!response.ok) throw new Error('Example unavailable');
      const blob = await response.blob();
      this.select(new File([blob], `${name}.jpg`, { type: 'image/jpeg' }));
    } catch {
      this.error.set('This example could not be loaded. Choose your own image.');
    }
  }
  inspect(): void {
    const file = this.file();
    if (!file || this.busy()) return;
    this.busy.set(true);
    this.error.set('');
    this.api
      .inspect(file)
      .pipe(
        take(1),
        takeUntilDestroyed(this.destroyRef),
        finalize(() => this.busy.set(false)),
      )
      .subscribe({
        next: (result) => {
          this.inspection.set(result);
          this.stage.set('quality');
        },
        error: (error: unknown) => this.error.set(apiError(error)),
      });
  }
  analyze(): void {
    const file = this.file();
    if (!file || this.busy() || !this.inspection()?.quality.acceptable) return;
    this.busy.set(true);
    this.error.set('');
    this.api
      .assess(file)
      .pipe(
        take(1),
        takeUntilDestroyed(this.destroyRef),
        finalize(() => this.busy.set(false)),
      )
      .subscribe({
        next: (report) => {
          this.report.set(report);
          this.history.add([report]);
          this.stage.set('verification');
        },
        error: (error: unknown) => this.error.set(apiError(error)),
      });
  }
  navigate(stage: AnalysisStage): void {
    if (this.busy()) return;
    if (
      stage === 'upload' ||
      (this.inspection() && !['results', 'verification'].includes(stage)) ||
      this.report()
    )
      this.stage.set(stage);
  }
}
