import {
  Component,
  ElementRef,
  HostListener,
  OnDestroy,
  inject,
  input,
  output,
  signal,
  viewChild,
} from '@angular/core';
import { BrowserCameraService } from '../../core/services/browser-camera.service';
import { IconComponent } from './icon.component';

@Component({
  selector: 'fl-camera-capture',
  standalone: true,
  imports: [IconComponent],
  providers: [BrowserCameraService],
  templateUrl: './camera-capture.component.html',
  styleUrl: './camera-capture.component.css',
})
export class CameraCaptureComponent implements OnDestroy {
  readonly id = input('camera');
  readonly disabled = input(false);
  readonly captured = output<File>();
  readonly ready = signal(false);
  readonly busy = signal(false);
  readonly error = signal('');
  private readonly camera = inject(BrowserCameraService);
  private readonly dialog = viewChild.required<ElementRef<HTMLDialogElement>>('dialog');
  private readonly video = viewChild.required<ElementRef<HTMLVideoElement>>('video');
  private generation = 0;

  async open(): Promise<void> {
    const generation = ++this.generation;
    this.error.set('');
    this.ready.set(false);
    this.dialog().nativeElement.showModal();
    try {
      const ready = await this.camera.start(this.video().nativeElement);
      if (generation === this.generation) this.ready.set(ready);
    } catch (error: unknown) {
      if (generation !== this.generation) return;
      this.camera.stop();
      this.error.set(
        error instanceof DOMException && error.name === 'NotAllowedError'
          ? 'Camera access was denied. Allow camera permission in your browser or choose an image.'
          : error instanceof DOMException && error.name === 'NotFoundError'
            ? 'No camera was found. Connect a camera or choose an image.'
            : error instanceof Error && !(error instanceof DOMException)
              ? error.message
              : 'Camera could not start. It may be in use by another app.',
      );
    }
  }

  async capture(): Promise<void> {
    if (!this.ready() || this.busy()) return;
    this.busy.set(true);
    const generation = this.generation;
    try {
      const file = await this.camera.capture(this.video().nativeElement);
      if (generation !== this.generation || !this.dialog().nativeElement.open) return;
      this.close();
      this.captured.emit(file);
    } catch (error: unknown) {
      if (generation === this.generation) {
        this.error.set(error instanceof Error ? error.message : 'Photo capture failed. Try again.');
      }
    } finally {
      if (generation === this.generation) this.busy.set(false);
    }
  }

  close(): void {
    this.generation += 1;
    this.camera.stop();
    this.ready.set(false);
    this.busy.set(false);
    this.video().nativeElement.srcObject = null;
    this.dialog().nativeElement.close();
  }

  @HostListener('document:visibilitychange')
  onVisibilityChange(): void {
    if (document.hidden && this.dialog().nativeElement.open) this.close();
  }

  ngOnDestroy(): void {
    this.generation += 1;
    this.camera.stop();
  }
}
