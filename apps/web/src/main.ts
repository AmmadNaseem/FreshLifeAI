import { bootstrapApplication } from '@angular/platform-browser';
import { provideHttpClient } from '@angular/common/http';
import { AppComponent } from './app/app.component';
import { provideRouter, withInMemoryScrolling } from '@angular/router';
import { routes } from './app/app.routes';
import { inject, provideAppInitializer } from '@angular/core';
import { RuntimeConfigService } from './app/core/services/runtime-config.service';

bootstrapApplication(AppComponent, {
  providers: [
    provideHttpClient(),
    provideAppInitializer(() => inject(RuntimeConfigService).load()),
    provideRouter(routes, withInMemoryScrolling({ scrollPositionRestoration: 'top' })),
  ],
}).catch((error: unknown) => {
  document.body.textContent =
    error instanceof Error ? error.message : 'Unable to start FreshLife AI.';
});
