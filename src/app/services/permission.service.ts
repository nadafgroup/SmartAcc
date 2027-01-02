import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { NavigationEnd, Router } from '@angular/router';
import { BehaviorSubject } from 'rxjs';
import { filter } from 'rxjs/operators';
import { AuthService } from './auth.service';

const ROUTE_MODULE_MAP: Array<[string, string]> = [
  ['/purchase/orders', 'PUR_ORDER'],
  ['/purchase/inward', 'PUR_INWARD'],
  ['/purchase/returns', 'PUR_RETURN'],
  ['/purchase/other', 'PUR_OTHER'],
  ['/purchase/branch', 'PURCHASE_INVOICE'],
  ['/purchase-invoices', 'PURCHASE_INVOICE'],
  ['/sales/quotation', 'SALE_ORDER'],
  ['/sales/orders', 'SALE_ORDER'],
  ['/sales/challan', 'SALE_CHALLAN'],
  ['/sales/invoices', 'SALE_INVOICE'],
  ['/sales/returns', 'SALE_RETURN'],
  ['/sales/other', 'SALE_OTHER'],
  ['/sales/branch', 'SALE_INVOICE'],
  ['/sales/einvoice-eway', 'GST_EINVOICE'],
  ['/finance/receipt', 'VOUCHERS'],
  ['/finance/payment', 'VOUCHERS'],
  ['/finance/contra', 'VOUCHERS'],
  ['/finance/journal', 'VOUCHERS'],
  ['/finance/credit-note', 'VOUCHERS'],
  ['/finance/debit-note', 'VOUCHERS'],
  ['/vouchers', 'VOUCHERS'],
  ['/opening-balance', 'OPENING_BALANCE'],
  ['/account-info', 'ACCOUNTS'],
  ['/account-group', 'ACCOUNT_GROUPS'],
  ['/primary-group', 'PRIMARY_GROUPS'],
  ['/products', 'PRODUCTS'],
  ['/masters/product-groups', 'PRODUCTS'],
  ['/masters/product-titles', 'PRODUCTS'],
  ['/masters/manufacturers', 'PRODUCTS'],
  ['/masters/technicals', 'PRODUCTS'],
  ['/masters/hsn', 'TAX_RATES'],
  ['/masters/gst-rate-update', 'TAX_RATES'],
  ['/masters/godowns', 'PRODUCTS'],
  ['/masters/departments', 'PRODUCTS'],
  ['/masters/product-opening', 'OPENING_BALANCE'],
  ['/masters/price-list', 'PRODUCTS'],
  ['/masters/transports', 'PRODUCTS'],
  ['/masters/narrations', 'VOUCHERS'],
  ['/units', 'UNITS'],
  ['/tax-rates', 'TAX_RATES'],
  ['/states', 'STATES'],
  ['/districts', 'DISTRICTS'],
  ['/talukas', 'TALUKAS'],
  ['/places', 'PLACES'],
  ['/firms', 'FIRMS'],
  ['/branches', 'BRANCHES'],
  ['/financial-years', 'FIN_YEARS'],
  ['/users', 'USERS'],
  ['/admin/roles', 'ROLES'],
  ['/admin/permissions', 'PERMISSIONS'],
  ['/admin/module-access', 'PERMISSIONS'],
  ['/admin/user-access', 'USERS'],
  ['/admin/audit-logs', 'AUDIT_LOGS'],
  ['/admin/system-config', 'SYS_CONFIG'],
  ['/admin/app-settings', 'APP_SETTINGS'],
  ['/admin/print-settings', 'PRINT_CONFIG'],
  ['/reports/daybook', 'RPT_DAYBOOK'],
  ['/reports/ledger', 'RPT_LEDGER'],
  ['/reports/trial-balance', 'RPT_TRIAL_BAL'],
  ['/reports/profit-loss', 'RPT_PL'],
  ['/reports/balance-sheet', 'RPT_BS'],
  ['/reports/stock-summary', 'RPT_STOCK'],
  ['/reports/powerbi', 'RPT_POWERBI']
];

export interface ModulePermission {
  ModuleCode: string;
  ModuleName?: string;
  CanView: boolean;
  CanAdd: boolean;
  CanEdit: boolean;
  CanDelete: boolean;
}

@Injectable({ providedIn: 'root' })
export class PermissionService {
  private permMap = new Map<string, ModulePermission>();
  private roleCode = '';
  private lastRefresh = 0;
  private versionSubject = new BehaviorSubject<number>(0);
  version$ = this.versionSubject.asObservable();

  constructor(
    private http: HttpClient,
    private auth: AuthService,
    private router: Router
  ) {
    this.syncFromStoredUser();
    this.auth.currentUser$.subscribe((user) => {
      if (user) {
        this.applyUser(user);
        this.refreshIfStale(true);
      } else {
        this.permMap.clear();
        this.roleCode = '';
        this.versionSubject.next(this.versionSubject.value + 1);
      }
    });
    this.router.events.pipe(filter(e => e instanceof NavigationEnd)).subscribe(() => {
      if (this.auth.isLoggedIn()) this.refreshIfStale(false);
    });
  }

  private syncFromStoredUser(): void {
    const user = this.auth.getCurrentUser();
    if (user) this.applyUser(user);
  }

  private applyUser(user: any): void {
    this.roleCode = String(user?.roleCode || user?.role || '').toUpperCase();
    this.permMap.clear();
    const list: ModulePermission[] = Array.isArray(user?.permissions) ? user.permissions : [];
    for (const p of list) {
      if (p?.ModuleCode) this.permMap.set(String(p.ModuleCode).toUpperCase(), p);
    }
    this.versionSubject.next(this.versionSubject.value + 1);
  }

  refreshIfStale(force = false): void {
    if (!this.auth.getToken()) return;
    const now = Date.now();
    if (!force && now - this.lastRefresh < 5000) return;
    this.lastRefresh = now;
    this.http.get<any>('/api/auth/my-permissions').subscribe({
      next: (res) => {
        if (!res?.success || !res.data) return;
        const stored = this.auth.getCurrentUser() || {};
        const merged = {
          ...stored,
          roleId: res.data.roleId,
          roleCode: res.data.roleCode,
          role: res.data.roleName || stored.role,
          permissions: res.data.permissions || []
        };
        try { localStorage.setItem('user', JSON.stringify(merged)); } catch {}
        this.applyUser(merged);
      },
      error: () => {}
    });
  }

  refreshNow(): void {
    this.refreshIfStale(true);
  }

  isAdmin(): boolean {
    return this.roleCode === 'ADMIN' || this.roleCode === 'ADMINISTRATOR';
  }

  getModuleForUrl(url?: string): string | null {
    const clean = (url || this.router.url || '').split('?')[0].split('#')[0];
    for (const [prefix, code] of ROUTE_MODULE_MAP) {
      if (clean === prefix || clean.startsWith(prefix + '/')) return code;
    }
    return null;
  }

  private check(flag: 'CanView' | 'CanAdd' | 'CanEdit' | 'CanDelete', moduleCode?: string | null): boolean {
    if (!this.auth.isLoggedIn()) return true;
    if (this.isAdmin()) return true;
    const code = (moduleCode || this.getModuleForUrl() || '').toUpperCase();
    if (!code) return true;
    const row = this.permMap.get(code);
    if (!row) return false;
    return row[flag] === true;
  }

  canView(moduleCode?: string | null): boolean { return this.check('CanView', moduleCode); }
  canAdd(moduleCode?: string | null): boolean { return this.check('CanAdd', moduleCode); }
  canEdit(moduleCode?: string | null): boolean { return this.check('CanEdit', moduleCode); }
  canDelete(moduleCode?: string | null): boolean { return this.check('CanDelete', moduleCode); }
}
