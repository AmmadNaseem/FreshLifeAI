import { Injectable } from '@angular/core';
import { Assessment } from '../models/assessment';

@Injectable({ providedIn: 'root' })
export class ReportExportService {
  download(report: Assessment): void {
    const url = URL.createObjectURL(
      new Blob([JSON.stringify(report, null, 2)], { type: 'application/json' }),
    );
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.download = `freshlife-${report.id}.json`;
    anchor.click();
    URL.revokeObjectURL(url);
  }
  print(): void {
    window.print();
  }
}
