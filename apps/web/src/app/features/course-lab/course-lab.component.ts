import { Component, inject } from '@angular/core';
import { KeyValuePipe } from '@angular/common';
import { UploadComponent } from '../../shared/components/upload.component';
import { CourseLabStore } from './course-lab.store';

@Component({
  selector: 'fl-course-lab',
  imports: [UploadComponent, KeyValuePipe],
  providers: [CourseLabStore],
  templateUrl: './course-lab.component.html',
})
export class CourseLabComponent {
  readonly state = inject(CourseLabStore);
  readonly frames = ['First image / earlier frame', 'Optional later frame'];
}
