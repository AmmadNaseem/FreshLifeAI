import { Component, inject } from '@angular/core';
import { UploadComponent } from '../../shared/components/upload.component';
import { IconComponent } from '../../shared/components/icon.component';
import { ReportCardComponent } from '../../shared/components/report-card.component';
import { ComparisonStore } from './comparison.store';

@Component({
  selector: 'fl-comparison',
  imports: [UploadComponent, IconComponent, ReportCardComponent],
  providers: [ComparisonStore],
  templateUrl: './comparison.component.html',
})
export class ComparisonComponent {
  readonly state = inject(ComparisonStore);
}
