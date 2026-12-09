import { Component, inject } from '@angular/core';
import { DatePipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { HistoryService } from '../../core/services/history.service';
import { IconComponent } from '../../shared/components/icon.component';

@Component({
  selector: 'fl-history',
  standalone: true,
  imports: [RouterLink, DatePipe, IconComponent],
  templateUrl: './history.component.html',
})
export class HistoryComponent {
  readonly history = inject(HistoryService);
}
