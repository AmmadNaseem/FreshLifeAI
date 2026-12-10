import { Component, inject, input, signal } from '@angular/core';
import {
  DatePipe,
  DecimalPipe,
  KeyValuePipe,
  NgTemplateOutlet,
  PercentPipe,
} from '@angular/common';
import {
  AgentStep,
  Assessment,
  EstimateCandidate,
  ProduceEstimate,
  StorageGuidance,
  sharpenLabels,
} from '../../core/models/assessment';
import { ReportExportService } from '../../core/services/report-export.service';
import { IconComponent } from './icon.component';

@Component({
  selector: 'fl-report-card',
  imports: [DatePipe, DecimalPipe, KeyValuePipe, NgTemplateOutlet, PercentPipe, IconComponent],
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

  readonly agreementLabels: Record<ProduceEstimate['agreement'], string> = {
    agree: 'CLIP and the vision model agree',
    name_only: 'Name agreed; freshness differed',
    disagree: 'The sources disagree',
    single_source: 'Only one source available',
    none: 'No source could name it',
  };

  readonly groundingLabels: Record<NonNullable<StorageGuidance['grounding']>, string> = {
    direct: 'Knowledge base entry',
    retrieved: 'Retrieved from the indexed sources (RAG)',
    general: 'General guidance: no record for this item was found',
  };

  outcomeLabel(step: AgentStep): string {
    return step.outcome.replaceAll('_', ' ');
  }

  statusLabel(report: Assessment): string {
    return report.status === 'estimated' ? 'estimated' : report.status.replaceAll('_', ' ');
  }

  candidateSource(candidate: EstimateCandidate): string {
    return candidate.source === 'clip' ? 'CLIP' : 'Vision model';
  }

  /** Colour-only maps (items outside the trained model) have no model heatmap. */
  colourOnly(report: Assessment): boolean {
    return report.spoilage_map?.method === 'lab_defect_segmentation';
  }
}
