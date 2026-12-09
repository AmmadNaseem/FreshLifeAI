import { Component, input } from '@angular/core';

const paths = {
  leaf: 'M20 4C9 2 3 7 5 14c2 7 13 7 15-10ZM5 20 16 9M9 15l-1-5m4 2 5 1',
  grid: 'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z',
  scan: 'M3 8V3h5m8 0h5v5m0 8v5h-5M8 21H3v-5M8 8h8v8H8z',
  compare: 'M12 3v18M5 7h14M5 7l-4 8h8L5 7Zm14 0-4 8h8l-4-8ZM7 21h10',
  report: 'M6 3h9l4 4v14H6zM14 3v5h5M9 12h7M9 16h7',
  history: 'M3 11a9 9 0 1 1 2 7M3 4v7h7m2-4v6l4 2',
  upload: 'M12 16V3M7 8l5-5 5 5M4 16v5h16v-5',
  camera: 'M3 7h4l2-3h6l2 3h4v14H3zM16 13a4 4 0 1 1-8 0 4 4 0 0 1 8 0',
  arrow: 'M4 12h16M14 6l6 6-6 6',
  check: 'm5 12 4 4L19 6',
  spark: 'm12 2 3 7 7 3-7 3-3 7-3-7-7-3 7-3 3-7Z',
  shield: 'm12 2 9 4v6c0 6-9 10-9 10S3 18 3 12V6l9-4Zm-4 10 3 3 5-6',
  image: 'M3 3h18v18H3zM3 17l6-6 5 5 3-3 4 4M15 7h.01',
  download: 'M12 3v13m-5-5 5 5 5-5M4 17v4h16v-4',
  sun: 'M16 12a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM12 1v3m0 16v3M1 12h3m16 0h3M4 4l2 2m12 12 2 2M4 20l2-2M18 6l2-2',
  cpu: 'M6 6h12v12H6zM9 9h6v6H9zM9 2v4m6-4v4M9 18v4m6-4v4M2 9h4m-4 6h4m12-6h4m-4 6h4',
  close: 'm6 6 12 12M6 18 18 6',
  warning: 'm12 3 10 18H2L12 3Zm0 5v6m0 3v1',
};
export type IconName = keyof typeof paths;

@Component({
  selector: 'fl-icon',
  standalone: true,
  template:
    '<svg [attr.width]="size()" [attr.height]="size()" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path [attr.d]="path" /></svg>',
})
export class IconComponent {
  readonly name = input<IconName>('leaf');
  readonly size = input(20);
  get path(): string {
    return paths[this.name()];
  }
}
