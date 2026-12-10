import { Component, inject, input } from '@angular/core';
import { DatePipe, DecimalPipe, KeyValuePipe, PercentPipe } from '@angular/common';
import { Assessment } from '../../core/models/assessment';
import { ReportExportService } from '../../core/services/report-export.service';
import { IconComponent } from './icon.component';

@Component({
  selector: 'fl-report-card',
  standalone: true,
  imports: [DatePipe, DecimalPipe, KeyValuePipe, PercentPipe, IconComponent],
  templateUrl: './report-card.component.html',
  styleUrl: './report-card.component.css',
})
export class ReportCardComponent {
  readonly report = input.required<Assessment>();
  readonly preview = input('');
  readonly exporter = inject(ReportExportService);
}
