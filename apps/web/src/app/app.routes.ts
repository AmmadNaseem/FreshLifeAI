import { Routes } from '@angular/router';
import { WorkspaceComponent } from './layout/workspace.component';

export const routes: Routes = [
  {
    path: '',
    pathMatch: 'full',
    title: 'FreshLife AI · A fresher future',
    loadComponent: () =>
      import('./features/landing/landing.component').then((m) => m.LandingComponent),
  },
  {
    path: 'workspace',
    component: WorkspaceComponent,
    children: [
      {
        path: 'course-lab',
        title: 'Classical vision lab · FreshLife AI',
        loadComponent: () =>
          import('./features/course-lab/course-lab.component').then((m) => m.CourseLabComponent),
      },
      { path: '', pathMatch: 'full', redirectTo: 'dashboard' },
      {
        path: 'dashboard',
        title: 'Dashboard · FreshLife AI',
        loadComponent: () =>
          import('./features/dashboard/dashboard.component').then((m) => m.DashboardComponent),
      },
      {
        path: 'analyze',
        title: 'Analyze produce · FreshLife AI',
        loadComponent: () =>
          import('./features/analysis/analysis.component').then((m) => m.AnalysisComponent),
      },
      {
        path: 'compare',
        title: 'Compare produce · FreshLife AI',
        loadComponent: () =>
          import('./features/comparison/comparison.component').then((m) => m.ComparisonComponent),
      },
      {
        path: 'reports',
        title: 'Quality reports · FreshLife AI',
        loadComponent: () =>
          import('./features/reports/reports.component').then((m) => m.ReportsComponent),
      },
      {
        path: 'reports/:id',
        title: 'Quality report · FreshLife AI',
        loadComponent: () =>
          import('./features/reports/reports.component').then((m) => m.ReportsComponent),
      },
      {
        path: 'history',
        title: 'History · FreshLife AI',
        loadComponent: () =>
          import('./features/history/history.component').then((m) => m.HistoryComponent),
      },
    ],
  },
  { path: '**', redirectTo: '' },
];
