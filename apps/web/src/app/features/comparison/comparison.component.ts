import { Component, DestroyRef, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { finalize, take } from 'rxjs';
import { ApiService } from '../../core/api/api.service';
import { Comparison } from '../../core/models/assessment';
import { apiError } from '../../core/services/api-error';
import { HistoryService } from '../../core/services/history.service';
import { UploadComponent } from '../../shared/components/upload.component';
import { IconComponent } from '../../shared/components/icon.component';
import { ReportCardComponent } from '../../shared/components/report-card.component';

@Component({
  selector: 'fl-comparison',
  standalone: true,
  imports: [UploadComponent, IconComponent, ReportCardComponent],
  templateUrl: './comparison.component.html',
})
export class ComparisonComponent {
  private readonly api = inject(ApiService);
  private readonly history = inject(HistoryService);
  private readonly destroyRef = inject(DestroyRef);
  readonly files: (File | null)[] = [null, null];
  readonly previews = signal(['', '']);
  readonly busy = signal(false);
  readonly error = signal('');
  readonly result = signal<Comparison | null>(null);
  constructor() {
    this.destroyRef.onDestroy(() =>
      this.previews().forEach((url) => {
        if (url) URL.revokeObjectURL(url);
      }),
    );
  }
  select(file: File, index: number): void {
    const previews = [...this.previews()];
    if (previews[index]) URL.revokeObjectURL(previews[index]);
    previews[index] = URL.createObjectURL(file);
    this.files[index] = file;
    this.previews.set(previews);
    this.result.set(null);
  }
  compare(): void {
    const [first, second] = this.files;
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
