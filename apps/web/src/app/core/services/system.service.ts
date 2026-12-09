import { Injectable, DestroyRef, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { take } from 'rxjs';
import { ApiService } from '../api/api.service';
import { Health } from '../models/assessment';

@Injectable({ providedIn: 'root' })
export class SystemService {
  readonly health = signal<Health | null>(null);
  readonly offline = signal(false);
  private readonly api = inject(ApiService);
  private readonly destroyRef = inject(DestroyRef);
  constructor() {
    this.refresh();
  }
  refresh(): void {
    this.api
      .health()
      .pipe(take(1), takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (value) => {
          this.health.set(value);
          this.offline.set(false);
        },
        error: () => {
          this.health.set(null);
          this.offline.set(true);
        },
      });
  }
}
