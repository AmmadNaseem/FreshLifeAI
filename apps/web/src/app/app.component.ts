import { Component, inject } from '@angular/core';
import { DOCUMENT } from '@angular/common';
import { RouterOutlet } from '@angular/router';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet],
  template:
    '<a class="skip-link" href="#main-content" (click)="skipToContent($event)">Skip to main content</a><router-outlet />',
})
export class AppComponent {
  private readonly document = inject(DOCUMENT);
  skipToContent(event: Event): void {
    event.preventDefault();
    this.document.getElementById('main-content')?.focus();
  }
}
