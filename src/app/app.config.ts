import { ApplicationConfig, provideZoneChangeDetection } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withXhr, withInterceptors } from '@angular/common/http';
import { workspaceContextInterceptor } from './interceptors/workspace-context.interceptor';
import { provideIonicAngular } from '@ionic/angular';
import { routes } from './app.routes';
import { BranchService } from './services/branch.service';
import { FirmService } from './services/firm.service';

export const appConfig: ApplicationConfig = {
  providers: [
    provideZoneChangeDetection({ eventCoalescing: true }),
    provideRouter(routes),
    provideHttpClient(withXhr(), withInterceptors([workspaceContextInterceptor])),
    provideIonicAngular(),
    BranchService,
    FirmService
  ]
};
