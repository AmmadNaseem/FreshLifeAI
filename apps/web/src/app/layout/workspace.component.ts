import { Component, inject } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { IconComponent, IconName } from '../shared/components/icon.component';
import { SystemService } from '../core/services/system.service';

@Component({
  selector: 'fl-workspace',
  standalone: true,
  imports: [RouterLink, RouterLinkActive, RouterOutlet, IconComponent],
  templateUrl: './workspace.component.html',
})
export class WorkspaceComponent {
  readonly system = inject(SystemService);
  readonly navigation: { path: string; label: string; icon: IconName }[] = [
    { path: 'dashboard', label: 'Overview', icon: 'grid' },
    { path: 'analyze', label: 'Analyze produce', icon: 'scan' },
    { path: 'course-lab', label: 'Vision course lab', icon: 'scan' },
    { path: 'compare', label: 'Compare produce', icon: 'compare' },
    { path: 'reports', label: 'Quality reports', icon: 'report' },
    { path: 'history', label: 'History', icon: 'history' },
  ];
}
