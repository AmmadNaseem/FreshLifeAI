import { inject, Injectable, OnDestroy } from '@angular/core';
import { RuntimeConfigService } from './runtime-config.service';

@Injectable()
export class BrowserCameraService implements OnDestroy {
  private readonly config = inject(RuntimeConfigService);
  private stream: MediaStream | null = null;
  private generation = 0;

  async start(video: HTMLVideoElement): Promise<boolean> {
    if (!navigator.mediaDevices?.getUserMedia) {
      throw new Error('Live camera requires HTTPS or localhost. You can still choose an image.');
    }
    this.stop();
    const generation = this.generation;
    const stream = await navigator.mediaDevices.getUserMedia({
      video: { facingMode: { ideal: 'environment' }, width: { ideal: this.config.photoMaxWidth } },
      audio: false,
    });
    if (generation !== this.generation) {
      stream.getTracks().forEach((track) => track.stop());
      return false;
    }
    this.stream = stream;
    video.srcObject = stream;
    await video.play();
    return true;
  }

  async capture(video: HTMLVideoElement): Promise<File> {
    if (!this.stream || !video.videoWidth || !video.videoHeight) {
      throw new Error('The camera is not ready yet. Wait for the live preview.');
    }
    const canvas = document.createElement('canvas');
    canvas.width = Math.min(video.videoWidth, this.config.photoMaxWidth);
    canvas.height = Math.round((video.videoHeight * canvas.width) / video.videoWidth);
    const context = canvas.getContext('2d');
    if (!context)
      throw new Error('This browser could not capture a photo. Choose an image instead.');
    context.drawImage(video, 0, 0, canvas.width, canvas.height);
    const blob = await new Promise<Blob | null>((resolve) =>
      canvas.toBlob(resolve, 'image/jpeg', this.config.photoQuality),
    );
    if (!blob) throw new Error('Photo capture failed. Please try again.');
    return new File([blob], 'freshlife-camera.jpg', { type: 'image/jpeg' });
  }

  stop(): void {
    this.generation += 1;
    this.stream?.getTracks().forEach((track) => track.stop());
    this.stream = null;
  }

  ngOnDestroy(): void {
    this.stop();
  }
}
