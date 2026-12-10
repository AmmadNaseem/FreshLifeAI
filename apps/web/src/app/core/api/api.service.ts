import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Assessment, Comparison, Health, Inspection } from '../models/assessment';
import { LabResult } from '../models/course-lab';
import { RuntimeConfigService } from '../services/runtime-config.service';

@Injectable({ providedIn: 'root' })
export class ApiService {
  private readonly http = inject(HttpClient);
  private readonly config = inject(RuntimeConfigService);

  inspect(file: File) {
    const data = new FormData();
    data.append('file', file);
    return this.http.post<Inspection>(`${this.config.apiBaseUrl}/inspections`, data);
  }

  health() {
    return this.http.get<Health>(`${this.config.apiBaseUrl}/health`);
  }

  assess(file: File) {
    const data = new FormData();
    data.append('file', file);
    return this.http.post<Assessment>(`${this.config.apiBaseUrl}/assessments`, data);
  }

  compare(first: File, second: File) {
    const data = new FormData();
    data.append('first', first);
    data.append('second', second);
    return this.http.post<Comparison>(`${this.config.apiBaseUrl}/comparisons`, data);
  }

  courseLab(file: File, second?: File | null) {
    const data = new FormData();
    data.append('file', file);
    if (second) data.append('second', second);
    return this.http.post<LabResult>(`${this.config.apiBaseUrl}/course-lab`, data);
  }
}
