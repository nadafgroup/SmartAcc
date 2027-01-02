import { HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { WorkspaceContextService } from '../services/workspace-context.service';
import { FinancialYearService } from '../services/financial-year.service';

/**
 * Automatically attaches active Firm, Branch, and Financial Year IDs
 * on every /api/* request so backend data-entry tables, config tables,
 * and reports are strictly scoped and stamped.
 */
export const workspaceContextInterceptor: HttpInterceptorFn = (req, next) => {
  if (!req.url.startsWith('/api/') && !req.url.includes('/api/')) {
    return next(req);
  }

  const workspaceCtx = inject(WorkspaceContextService);
  const fyService = inject(FinancialYearService);
  const ctx = workspaceCtx.getContext();
  const activeFy = fyService.getActiveYear();

  const headers: Record<string, string> = {};
  if (ctx?.firmId) {
    headers['X-Firm-ID'] = String(ctx.firmId);
  }
  if (ctx?.branchId) {
    headers['X-Branch-ID'] = String(ctx.branchId);
  }
  const fyId = ctx?.financialYearId || activeFy?.FinancialYearID;
  if (fyId) {
    headers['X-Financial-Year-ID'] = String(fyId);
  }

  if (Object.keys(headers).length === 0) {
    return next(req);
  }

  return next(req.clone({ setHeaders: headers }));
};
