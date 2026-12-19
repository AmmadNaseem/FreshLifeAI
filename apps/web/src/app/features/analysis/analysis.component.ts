import { Component, inject } from '@angular/core';
import { DecimalPipe, KeyValuePipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { AnalysisStage, AnalysisStore } from './analysis.store';
import { sharpenLabels } from '../../core/models/assessment';
import { IconComponent } from '../../shared/components/icon.component';
import { UploadComponent } from '../../shared/components/upload.component';
import { ReportCardComponent } from '../../shared/components/report-card.component';

@Component({
  selector: 'fl-analysis',
  imports: [
    DecimalPipe,
    KeyValuePipe,
    RouterLink,
    IconComponent,
    UploadComponent,
    ReportCardComponent,
  ],
  providers: [AnalysisStore],
  templateUrl: './analysis.component.html',
})
export class AnalysisComponent {
  readonly state = inject(AnalysisStore);
  readonly sharpenLabels = sharpenLabels;
  readonly stages: { id: AnalysisStage; label: string }[] = [
    { id: 'upload', label: 'Upload image' },
    { id: 'quality', label: 'Quality check' },
    { id: 'planner', label: 'Agent plan' },
    { id: 'classical', label: 'Classical CV' },
    { id: 'dino', label: 'DINOv3' },
    { id: 'results', label: 'Classification' },
    { id: 'verification', label: 'Verification' },
  ];
  readonly previews: Partial<Record<string, string>> = {
    preprocessed: 'Preprocessed input',
    hsv: 'HSV color space',
    lab: 'Lab color space',
    texture: 'LBP texture',
    edges: 'Canny edges',
    color_mask: 'Brown-color mask',
  };
  readonly examples = ['banana', 'tomato', 'cucumber', 'orange'];
  line(values: number[]): string {
    return values
      .map((value, index) => `${(index * 100) / Math.max(values.length - 1, 1)},${95 - value * 85}`)
      .join(' ');
  }
}
