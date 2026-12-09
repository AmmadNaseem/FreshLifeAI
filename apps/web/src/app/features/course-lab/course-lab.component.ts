import { Component, DestroyRef, inject, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { KeyValuePipe } from '@angular/common';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { finalize, take } from 'rxjs';
import { UploadComponent } from '../../shared/components/upload.component';
import { RuntimeConfigService } from '../../core/services/runtime-config.service';
import { apiError } from '../../core/services/api-error';

interface Technique {
  id: string;
  title: string;
  purpose: string;
  interpretation: string;
  image: string | null;
  status: string;
  metrics: Record<string, number>;
}
interface LabResult {
  techniques: Technique[];
  notes: string[];
}

@Component({
  selector: 'fl-course-lab',
  standalone: true,
  imports: [UploadComponent, KeyValuePipe],
  template: `
    <div class="page-heading">
      <div>
        <span class="eyebrow">CLASSICAL VISION / COURSE LAB</span>
        <h1>See how computer vision works.</h1>
        <p>
          Explore the techniques taught in class, their purpose, and real outputs from your images.
        </p>
      </div>
    </div>
    <p class="info-message">
      These demonstrations explain image processing. They do not add untrained features to the
      freshness classifier. For optical flow, use two nearby frames of the same scene in time order.
    </p>
    <div class="comparison-inputs">
      @for (
        label of ['First image / earlier frame', 'Optional later frame'];
        track label;
        let i = $index
      ) {
        <section class="panel">
          <h2>{{ label }}</h2>
          <fl-upload
            [id]="'course-' + i"
            [preview]="previews()[i]"
            [disabled]="busy()"
            (selected)="select($event, i)"
          />
        </section>
      }
    </div>
    <div class="panel-bottom">
      <button
        type="button"
        class="btn btn-primary"
        [disabled]="!files[0] || busy()"
        (click)="run()"
      >
        {{ busy() ? 'Computing visual outputs…' : 'Explore techniques' }}
      </button>
      <button
        type="button"
        class="btn btn-outline"
        [disabled]="busy() || !files[1]"
        (click)="clearSecond()"
      >
        Remove later frame
      </button>
    </div>
    @if (error()) {
      <p role="alert" class="error-message">{{ error() }}</p>
    }
    @if (result(); as lab) {
      <p role="status">{{ lab.techniques.length }} technique outputs returned.</p>
      <div class="visualization-grid">
        @for (item of lab.techniques; track item.id) {
          <article class="panel">
            <h2>{{ item.title }}</h2>
            <p><strong>Purpose:</strong> {{ item.purpose }}</p>
            @if (item.image) {
              <img
                [src]="item.image"
                [alt]="item.title + ': ' + item.interpretation"
                style="width:100%;height:auto;margin-block:16px"
              />
            }
            <p>{{ item.interpretation }}</p>
            @for (metric of item.metrics | keyvalue; track metric.key) {
              <p>
                <strong>{{ metric.key.replaceAll('_', ' ') }}:</strong> {{ metric.value }}
              </p>
            }
            @if (item.status !== 'complete') {
              <p class="status-pill">{{ item.status.replaceAll('_', ' ') }}</p>
            }
          </article>
        }
      </div>
      <section class="panel">
        <h2>Interpretation limits</h2>
        @for (note of lab.notes; track note) {
          <p>{{ note }}</p>
        }
      </section>
    }
  `,
})
export class CourseLabComponent {
  private readonly http = inject(HttpClient);
  private readonly config = inject(RuntimeConfigService);
  private readonly destroyRef = inject(DestroyRef);
  readonly files: (File | null)[] = [null, null];
  readonly previews = signal(['', '']);
  readonly result = signal<LabResult | null>(null);
  readonly busy = signal(false);
  readonly error = signal('');
  constructor() {
    this.destroyRef.onDestroy(() =>
      this.previews().forEach((url) => {
        if (url) URL.revokeObjectURL(url);
      }),
    );
  }
  select(file: File, index: number): void {
    const urls = [...this.previews()];
    if (urls[index]) URL.revokeObjectURL(urls[index]);
    urls[index] = URL.createObjectURL(file);
    this.files[index] = file;
    this.previews.set(urls);
    this.result.set(null);
  }
  clearSecond(): void {
    const urls = [...this.previews()];
    if (urls[1]) URL.revokeObjectURL(urls[1]);
    urls[1] = '';
    this.files[1] = null;
    this.previews.set(urls);
    this.result.set(null);
  }
  run(): void {
    const first = this.files[0];
    if (!first || this.busy()) return;
    const data = new FormData();
    data.append('file', first);
    if (this.files[1]) data.append('second', this.files[1]);
    this.busy.set(true);
    this.error.set('');
    this.result.set(null);
    this.http
      .post<LabResult>(this.config.apiBaseUrl + '/course-lab', data)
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
