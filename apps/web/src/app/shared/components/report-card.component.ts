import { Component, inject, input, signal } from '@angular/core';
import { DatePipe, DecimalPipe, KeyValuePipe, PercentPipe } from '@angular/common';
import {
  AgentStep,
  Assessment,
  StorageGuidance,
  sharpenLabels,
} from '../../core/models/assessment';
import { ReportExportService } from '../../core/services/report-export.service';
import { IconComponent } from './icon.component';

@Component({
  selector: 'fl-report-card',
  imports: [DatePipe, DecimalPipe, KeyValuePipe, PercentPipe, IconComponent],
  templateUrl: './report-card.component.html',
  styleUrl: './report-card.component.css',
})
export class ReportCardComponent {
  readonly report = input.required<Assessment>();
  readonly preview = input('');
  readonly exporter = inject(ReportExportService);
  /** Spoilage map view: photo and heatmap side by side, or one of them. */
  readonly spoilageView = signal<'both' | 'photo' | 'heatmap'>('both');

  readonly actionLabels: Record<NonNullable<StorageGuidance['action']>, string> = {
    store: 'Store',
    use_soon: 'Use soon',
    discard: 'Discard safely',
  };

  /** Readable preprocessing of one agent attempt. */
  planLabel(step: AgentStep): string {
    const steps = [
      step.plan.denoise ? 'denoise' : '',
      step.plan.enhance_contrast ? 'contrast boost' : '',
      step.plan.sharpen && step.plan.sharpen !== 'none' ? sharpenLabels[step.plan.sharpen] : '',
      step.plan.exposure && step.plan.exposure !== 'none' ? step.plan.exposure : '',
    ].filter(Boolean);
    return steps.length ? steps.join(' + ') : 'no preprocessing';
  }

  outcomeLabel(step: AgentStep): string {
    return step.outcome.replace('_', ' ');
  }
}
