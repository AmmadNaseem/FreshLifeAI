import { Component, computed, inject } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { HistoryService } from '../../core/services/history.service';
import { SystemService } from '../../core/services/system.service';
import { IconComponent } from '../../shared/components/icon.component';

@Component({
  selector: 'fl-dashboard',
  standalone: true,
  imports: [RouterLink, IconComponent, DatePipe, DecimalPipe],
  templateUrl: './dashboard.component.html',
})
export class DashboardComponent {
  readonly history = inject(HistoryService);
  readonly system = inject(SystemService);
  readonly verified = computed(
    () => this.history.reports().filter((report) => report.status === 'verified').length,
  );
}
