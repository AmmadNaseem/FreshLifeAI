import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Assessment, Comparison, Health, Inspection } from '../models/assessment';

@Injectable({ providedIn: 'root' })
export class ApiService {
  private readonly http = inject(HttpClient);

  inspect(file: File) {
    const data = new FormData();
    data.append('file', file);
    return this.http.post<Inspection>('/api/v1/inspections', data);
  }

  health() {
    return this.http.get<Health>('/api/v1/health');
  }

  assess(file: File) {
    const data = new FormData();
    data.append('file', file);
    return this.http.post<Assessment>('/api/v1/assessments', data);
  }

  compare(first: File, second: File) {
    const data = new FormData();
    data.append('first', first);
    data.append('second', second);
    return this.http.post<Comparison>('/api/v1/comparisons', data);
  }
}
