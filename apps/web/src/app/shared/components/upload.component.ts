import { Component, inject, input, output, signal } from '@angular/core';
import { RuntimeConfigService } from '../../core/services/runtime-config.service';
import { IconComponent } from './icon.component';
import { CameraCaptureComponent } from './camera-capture.component';

@Component({
  selector: 'fl-upload',
  standalone: true,
  imports: [IconComponent, CameraCaptureComponent],
  template: `
    <div class="upload-surface" (dragover)="$event.preventDefault()" (drop)="drop($event)">
      @if (preview()) {
        <img class="upload-preview" [src]="preview()" alt="Produce selected for assessment" />
      } @else {
        <div class="upload-orbit"><fl-icon name="upload" [size]="32" /></div>
        <h3>Bring your produce into focus.</h3>
        <p>Drop a photo here, or choose how to begin.</p>
      }
      <div class="upload-actions">
        <label class="btn btn-primary" [for]="id()">
          <fl-icon name="image" /> {{ preview() ? 'Change photo' : 'Choose image' }}</label
        ><input
          class="file-input"
          [id]="id()"
          type="file"
          accept="image/jpeg,image/png,image/webp"
          [disabled]="disabled()"
          (change)="pick($event)"
        />
        <fl-camera-capture
          [id]="id() + '-camera'"
          [disabled]="disabled()"
          (captured)="accept($event)"
        />
      </div>
      <small>JPG, PNG, WebP · Up to {{ maxMegabytes }} MB · One item per photo</small>
    </div>
    @if (error()) {
      <p class="error-message" role="alert">{{ error() }}</p>
    }
  `,
})
export class UploadComponent {
  private readonly config = inject(RuntimeConfigService);
  readonly maxMegabytes = (this.config.maxUploadBytes / 1048576).toFixed(1);
  readonly id = input('produce-upload');
  readonly preview = input('');
  readonly disabled = input(false);
  readonly selected = output<File>();
  readonly error = signal('');
  pick(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files?.item(0);
    if (file) this.accept(file);
    input.value = '';
  }
  drop(event: DragEvent): void {
    event.preventDefault();
    const file = event.dataTransfer?.files.item(0);
    if (file) this.accept(file);
  }
  accept(file: File): void {
    if (this.disabled()) return;
    if (
      !['image/jpeg', 'image/png', 'image/webp'].includes(file.type) ||
      file.size > this.config.maxUploadBytes ||
      file.size === 0
    ) {
      this.error.set(`Choose a nonempty JPG, PNG or WebP image under ${this.maxMegabytes} MB.`);
      return;
    }
    this.error.set('');
    this.selected.emit(file);
  }
}
