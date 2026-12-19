import { inject, Injectable, signal } from '@angular/core';
import { Assessment } from '../models/assessment';
import { RuntimeConfigService } from './runtime-config.service';

@Injectable({ providedIn: 'root' })
export class HistoryService {
  private readonly config = inject(RuntimeConfigService);
  readonly reports = signal<Assessment[]>(this.read());
  readonly storageError = signal('');
  add(reports: Assessment[]): void {
    const next = [...reports, ...this.reports()].slice(0, this.config.historyLimit);
    this.reports.set(next);
    try {
      localStorage.setItem('freshlife-history', JSON.stringify(next));
    } catch {
      this.storageError.set('Report completed. Browser storage is unavailable.');
    }
  }
  clear(): void {
    try {
      localStorage.removeItem('freshlife-history');
      this.reports.set([]);
    } catch {
      this.storageError.set('Browser history could not be cleared.');
    }
  }
  private read(): Assessment[] {
    try {
      const data: unknown = JSON.parse(localStorage.getItem('freshlife-history') ?? '[]');
      if (!Array.isArray(data)) return [];
      return data
        .filter((item: unknown): item is Assessment => {
          if (typeof item !== 'object' || item === null) return false;
          const report = item as Partial<Assessment>;
          return (
            typeof report.id === 'string' &&
            typeof report.created_at === 'string' &&
            ['verified', 'estimated', 'uncertain', 'retake', 'model_unavailable'].includes(
              report.status ?? '',
            ) &&
            typeof report.quality?.acceptable === 'boolean' &&
            Array.isArray(report.notes) &&
            Array.isArray(report.stages) &&
            (report.prediction === null ||
              (typeof report.prediction?.produce === 'string' &&
                typeof report.prediction.confidence === 'number'))
          );
        })
        .slice(0, this.config.historyLimit);
    } catch {
      return [];
    }
  }
}
