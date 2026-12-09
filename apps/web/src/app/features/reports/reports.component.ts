import { Component, computed, inject } from '@angular/core';
import { DatePipe } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { toSignal } from '@angular/core/rxjs-interop';
import { HistoryService } from '../../core/services/history.service';
import { IconComponent } from '../../shared/components/icon.component';
import { ReportCardComponent } from '../../shared/components/report-card.component';

@Component({
  selector: 'fl-reports',
  standalone: true,
  imports: [RouterLink, DatePipe, IconComponent, ReportCardComponent],
  templateUrl: './reports.component.html',
})
export class ReportsComponent {
  readonly history = inject(HistoryService);
  private readonly params = toSignal(inject(ActivatedRoute).paramMap);
  readonly selected = computed(
    () => this.history.reports().find((report) => report.id === this.params()?.get('id')) ?? null,
  );
  readonly hasSelection = computed(() => Boolean(this.params()?.get('id')));
}
