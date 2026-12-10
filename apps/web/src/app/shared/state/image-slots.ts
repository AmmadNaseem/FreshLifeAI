import { computed, signal } from '@angular/core';

/** A fixed number of image picks, each with an object-URL preview that is revoked on change. */
export class ImageSlots {
  private readonly slots;
  readonly files;
  readonly previews;

  constructor(count: number) {
    this.slots = signal<{ file: File | null; preview: string }[]>(
      Array.from({ length: count }, () => ({ file: null, preview: '' })),
    );
    this.files = computed(() => this.slots().map((slot) => slot.file));
    this.previews = computed(() => this.slots().map((slot) => slot.preview));
  }

  set(index: number, file: File | null): void {
    this.slots.update((slots) =>
      slots.map((slot, i) => {
        if (i !== index) return slot;
        if (slot.preview) URL.revokeObjectURL(slot.preview);
        return { file, preview: file ? URL.createObjectURL(file) : '' };
      }),
    );
  }

  dispose(): void {
    for (const slot of this.slots()) if (slot.preview) URL.revokeObjectURL(slot.preview);
  }
}
