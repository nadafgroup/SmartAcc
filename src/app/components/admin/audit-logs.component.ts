import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { SecurityService } from '../../services/security.service';

interface DiffRow {
  field: string;
  oldVal: string;
  newVal: string;
  changed: boolean;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-audit-logs',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4>
            <i class="bi bi-clock-history"></i>
            Audit Trail &amp; Security Logs
            <span class="badge-count">{{ logs.length }} Events</span>
          </h4>
          <button type="button" class="btn-action-toolbar" style="background:#1d8fe1;color:#fff;border-color:#1d8fe1;" (click)="load()">
            <i class="bi bi-arrow-repeat"></i> Refresh
          </button>
        </div>

        <div class="card-body">
          <div class="filter-bar audit-filter-bar">
            <div class="filter-input-group">
              <i class="bi bi-search"></i>
              <input
                type="text"
                class="filter-input"
                [(ngModel)]="search"
                (keyup.enter)="load()"
                placeholder="Search user, table, ID, field, or details..." />
            </div>

            <select class="form-select audit-select" [(ngModel)]="action" (ngModelChange)="load()">
              <option value="">All Actions</option>
              <optgroup label="Data Audit">
                <option value="CREATE">CREATE (Added)</option>
                <option value="EDIT">EDIT (Modified)</option>
                <option value="DELETE">DELETE (Removed)</option>
              </optgroup>
              <optgroup label="Security &amp; Auth">
                <option value="LOGIN_SUCCESS">LOGIN_SUCCESS</option>
                <option value="LOGIN_FAILED">LOGIN_FAILED</option>
                <option value="LOGIN_BLOCKED">LOGIN_BLOCKED</option>
                <option value="LOGOUT">LOGOUT</option>
                <option value="USER_LOCKED">USER_LOCKED</option>
                <option value="USER_UNLOCKED">USER_UNLOCKED</option>
                <option value="PASSWORD_RESET">PASSWORD_RESET</option>
                <option value="ROLE_CREATED">ROLE_CREATED</option>
                <option value="ROLE_UPDATED">ROLE_UPDATED</option>
                <option value="ROLE_DELETED">ROLE_DELETED</option>
                <option value="ROLE_ASSIGNED">ROLE_ASSIGNED</option>
                <option value="PERMISSIONS_UPDATED">PERMISSIONS_UPDATED</option>
                <option value="SYSTEM_INIT">SYSTEM_INIT</option>
              </optgroup>
            </select>

            <select class="form-select audit-select" [(ngModel)]="module" (ngModelChange)="load()">
              <option value="">All Modules</option>
              <option value="Data Audit">Data Audit</option>
              <option value="Security">Security</option>
              <option value="Authentication">Authentication</option>
            </select>

            <select class="form-select audit-select" [(ngModel)]="entity" (ngModelChange)="load()">
              <option value="">All Tables</option>
              <option *ngFor="let ent of entities" [value]="ent">{{ ent }}</option>
            </select>

            <button type="button" class="btn btn-primary-gradient" style="height:38px;" (click)="load()">
              <i class="bi bi-funnel"></i> Filter
            </button>
            <button *ngIf="hasFilters" type="button" class="btn btn-outline-secondary" style="height:38px;" (click)="clearFilters()">
              <i class="bi bi-x-circle"></i> Clear
            </button>
          </div>

          <div class="table-responsive">
            <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div></div>
            <table class="table-modern" *ngIf="!loading">
              <thead>
                <tr>
                  <th>Date &amp; Time</th>
                  <th>User</th>
                  <th>Action</th>
                  <th>Module</th>
                  <th>Table / Record</th>
                  <th>Details / Changed Fields</th>
                  <th>IP</th>
                  <th class="text-center" style="width:92px;">Changes</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let log of logs">
                  <td class="text-nowrap">{{ log.CreatedAt | date:'dd/MM/yyyy HH:mm:ss' }}</td>
                  <td><strong>{{ log.Username || 'System' }}</strong></td>
                  <td>
                    <span class="audit-badge" [ngClass]="actionBadgeClass(log.Action)">
                      {{ log.Action }}
                    </span>
                  </td>
                  <td class="text-nowrap">{{ log.Module || '-' }}</td>
                  <td class="text-nowrap">
                    <span class="entity-name">{{ log.EntityName || '-' }}</span>
                    <span *ngIf="log.EntityID" class="entity-id">#{{ log.EntityID }}</span>
                  </td>
                  <td>
                    <div>{{ log.Details }}</div>
                    <div *ngIf="log.ChangedFields" class="changed-chips mt-1">
                      <span *ngFor="let f of splitFields(log.ChangedFields)" class="field-chip">{{ f }}</span>
                    </div>
                  </td>
                  <td><code>{{ log.IPAddress || '-' }}</code></td>
                  <td class="text-center">
                    <button
                      *ngIf="hasSnapshot(log)"
                      type="button"
                      class="btn-diff"
                      (click)="openDiff(log)"
                      title="View Before / After snapshot">
                      <i class="bi bi-eye"></i> Diff
                    </button>
                    <span *ngIf="!hasSnapshot(log)" class="text-muted small">—</span>
                  </td>
                </tr>
                <tr *ngIf="logs.length === 0">
                  <td colspan="8" class="text-center py-4 text-muted">No audit logs found matching the current filters.</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>

    <!-- Before / After Diff Modal -->
    <div class="diff-backdrop" *ngIf="selectedLog" (click)="closeDiff()">
      <div class="diff-modal" (click)="$event.stopPropagation()">
        <div class="diff-header">
          <div>
            <h5 class="mb-1 d-flex align-items-center gap-2 flex-wrap">
              <span class="audit-badge" [ngClass]="actionBadgeClass(selectedLog.Action)">
                {{ selectedLog.Action }}
              </span>
              <span>{{ selectedLog.EntityName }}</span>
              <span *ngIf="selectedLog.EntityID" class="entity-id">#{{ selectedLog.EntityID }}</span>
            </h5>
            <div class="diff-meta">
              <span><i class="bi bi-person"></i> {{ selectedLog.Username || 'System' }}</span>
              <span><i class="bi bi-clock"></i> {{ selectedLog.CreatedAt | date:'dd/MM/yyyy HH:mm:ss' }}</span>
              <span *ngIf="selectedLog.ChangedFields">
                <i class="bi bi-pencil-square"></i> Changed: <strong>{{ selectedLog.ChangedFields }}</strong>
              </span>
            </div>
          </div>
          <button type="button" class="diff-close" (click)="closeDiff()" title="Close">
            <i class="bi bi-x-lg"></i>
          </button>
        </div>

        <div class="diff-toolbar" *ngIf="selectedLog.Action === 'EDIT'">
          <label class="form-check form-switch mb-0 d-flex align-items-center gap-2">
            <input type="checkbox" class="form-check-input m-0" [(ngModel)]="onlyChanged" (ngModelChange)="buildDiffRows()" />
            <span>Show only changed fields ({{ changedCount }} of {{ totalFieldCount }})</span>
          </label>
        </div>

        <div class="diff-body">
          <table class="diff-table diff-table-edit" *ngIf="selectedLog.Action === 'EDIT'">
            <thead>
              <tr>
                <th style="width:24%;">Field</th>
                <th style="width:38%;">Before (Old Value)</th>
                <th style="width:38%;">After (New Value)</th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let row of diffRows" [class.row-changed]="row.changed">
                <td class="field-col">
                  {{ row.field }}
                  <span *ngIf="row.changed" class="changed-dot" title="Changed"></span>
                </td>
                <td class="val-old">{{ row.oldVal }}</td>
                <td class="val-new">{{ row.newVal }}</td>
              </tr>
              <tr *ngIf="diffRows.length === 0">
                <td colspan="3" class="text-center py-3 text-muted">No field differences to display.</td>
              </tr>
            </tbody>
          </table>

          <table class="diff-table" *ngIf="selectedLog.Action === 'CREATE'">
            <thead>
              <tr>
                <th style="width:32%;">Field</th>
                <th style="width:68%;">Created Value</th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let row of diffRows">
                <td class="field-col">{{ row.field }}</td>
                <td class="val-new">{{ row.newVal }}</td>
              </tr>
            </tbody>
          </table>

          <table class="diff-table" *ngIf="selectedLog.Action === 'DELETE'">
            <thead>
              <tr>
                <th style="width:32%;">Field</th>
                <th style="width:68%;">Deleted Record Value</th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let row of diffRows">
                <td class="field-col">{{ row.field }}</td>
                <td class="val-old">{{ row.oldVal }}</td>
              </tr>
            </tbody>
          </table>
        </div>

        <div class="diff-footer">
          <button type="button" class="btn btn-outline-secondary btn-sm px-3" (click)="closeDiff()">
            <i class="bi bi-x-circle"></i> Close
          </button>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .audit-filter-bar { flex-wrap: wrap; gap: 10px; }
    .audit-select { min-width: 165px; width: auto; height: 38px; font-size: 0.85rem; }

    .audit-badge {
      display: inline-block;
      padding: 3px 9px;
      border-radius: 999px;
      font-size: 0.72rem;
      font-weight: 700;
      letter-spacing: 0.03em;
      white-space: nowrap;
    }
    .badge-create { background: #dcfce7; color: #166534; border: 1px solid #86efac; }
    .badge-edit   { background: #fef3c7; color: #92400e; border: 1px solid #fcd34d; }
    .badge-delete { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }
    .badge-ok     { background: #ccfbf1; color: #115e59; border: 1px solid #5eead4; }
    .badge-info   { background: #dbeafe; color: #1e40af; border: 1px solid #93c5fd; }

    .entity-name { font-weight: 600; color: #0f172a; }
    .entity-id {
      display: inline-block;
      margin-left: 5px;
      padding: 1px 6px;
      border-radius: 4px;
      font-size: 0.75rem;
      background: #f1f5f9;
      color: #475569;
      font-family: monospace;
    }

    .changed-chips { display: flex; flex-wrap: wrap; gap: 4px; }
    .field-chip {
      font-size: 0.7rem;
      font-weight: 600;
      padding: 1px 6px;
      border-radius: 4px;
      background: #fffbeb;
      color: #b45309;
      border: 1px solid #fde68a;
    }

    .btn-diff {
      display: inline-flex;
      align-items: center;
      gap: 4px;
      padding: 4px 10px;
      font-size: 0.76rem;
      font-weight: 600;
      color: #0f766e;
      background: #f0fdfa;
      border: 1px solid #99f6e4;
      border-radius: 6px;
      cursor: pointer;
      transition: all 0.15s ease;
    }
    .btn-diff:hover { background: #0d9488; color: #fff; border-color: #0d9488; }

    .diff-backdrop {
      position: fixed;
      inset: 0;
      background: rgba(15, 23, 42, 0.55);
      backdrop-filter: blur(2px);
      display: flex;
      align-items: center;
      justify-content: center;
      z-index: 1050;
      padding: 20px;
    }
    .diff-modal {
      width: 100%;
      max-width: 820px;
      max-height: 85vh;
      background: #fff;
      border-radius: 12px;
      box-shadow: 0 24px 60px rgba(0, 0, 0, 0.25);
      display: flex;
      flex-direction: column;
      overflow: hidden;
    }
    .diff-header {
      padding: 16px 20px;
      background: #f8fafc;
      border-bottom: 1px solid #e2e8f0;
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 12px;
    }
    .diff-meta {
      display: flex;
      flex-wrap: wrap;
      gap: 14px;
      font-size: 0.8rem;
      color: #475569;
      margin-top: 4px;
    }
    .diff-close {
      border: none;
      background: transparent;
      font-size: 1rem;
      color: #64748b;
      padding: 4px 8px;
      border-radius: 6px;
      cursor: pointer;
    }
    .diff-close:hover { background: #e2e8f0; color: #0f172a; }
    .diff-toolbar {
      padding: 10px 20px;
      background: #fffbeb;
      border-bottom: 1px solid #fde68a;
      font-size: 0.82rem;
      color: #78350f;
    }
    .diff-body {
      padding: 0;
      overflow-y: auto;
      flex: 1;
    }
    .diff-table {
      width: 100%;
      border-collapse: collapse;
      font-size: 0.83rem;
    }
    .diff-table thead th {
      position: sticky;
      top: 0;
      background: #f1f5f9;
      color: #334155;
      font-weight: 700;
      text-align: left;
      padding: 10px 14px;
      border-bottom: 1px solid #cbd5e1;
      z-index: 1;
    }
    .diff-table tbody td {
      padding: 8px 14px;
      border-bottom: 1px solid #f1f5f9;
      vertical-align: top;
      word-break: break-word;
    }
    .diff-table tbody tr.row-changed { background: #fffbeb; }
    .field-col { font-weight: 600; color: #1e293b; font-family: monospace; font-size: 0.8rem; }
    .changed-dot {
      display: inline-block;
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: #d97706;
      margin-left: 6px;
      vertical-align: middle;
    }
    .val-old { color: #991b1b; background: rgba(254, 226, 226, 0.35); }
    .val-new { color: #166534; background: rgba(220, 252, 231, 0.35); font-weight: 500; }
    .diff-table-edit tbody tr:not(.row-changed) .val-old,
    .diff-table-edit tbody tr:not(.row-changed) .val-new { background: transparent; color: #475569; font-weight: 400; }
    .diff-footer {
      padding: 12px 20px;
      background: #f8fafc;
      border-top: 1px solid #e2e8f0;
      display: flex;
      justify-content: flex-end;
    }
  `]
})
export class AuditLogsComponent implements OnInit {
  logs: any[] = [];
  entities: string[] = [
    'AccountGroups', 'AccountInfo', 'Branches', 'Districts', 'FinancialYears',
    'Firms', 'Modules', 'Places', 'PrimaryGroups', 'Products',
    'PurchaseInvoiceItems', 'PurchaseInvoices', 'RolePermissions', 'Roles',
    'States', 'Talukas', 'TaxRates', 'Units', 'UserRoles', 'Users',
    'VoucherLines', 'Vouchers', 'opening_balance'
  ];
  search = '';
  action = '';
  module = '';
  entity = '';
  loading = false;

  selectedLog: any = null;
  diffRows: DiffRow[] = [];
  onlyChanged = true;
  changedCount = 0;
  totalFieldCount = 0;

  constructor(private sec: SecurityService) {}

  ngOnInit(): void {
    this.sec.getAuditEntities().subscribe({
      next: (r) => { if (r.data?.length) this.entities = r.data; },
      error: () => {}
    });
    this.load();
  }

  get hasFilters(): boolean {
    return !!(this.search || this.action || this.module || this.entity);
  }

  clearFilters(): void {
    this.search = '';
    this.action = '';
    this.module = '';
    this.entity = '';
    this.load();
  }

  load(): void {
    this.loading = true;
    this.sec.getAuditLogs({
      search: this.search,
      action: this.action,
      module: this.module,
      entity: this.entity
    }).subscribe({
      next: (r) => { this.logs = r.data || []; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }

  actionBadgeClass(action: string): string {
    switch (action) {
      case 'CREATE': return 'badge-create';
      case 'EDIT': return 'badge-edit';
      case 'DELETE':
      case 'LOGIN_FAILED':
      case 'USER_LOCKED':
      case 'LOGIN_BLOCKED':
      case 'ROLE_DELETED': return 'badge-delete';
      case 'LOGIN_SUCCESS':
      case 'USER_UNLOCKED':
      case 'SYSTEM_INIT': return 'badge-ok';
      default: return 'badge-info';
    }
  }

  splitFields(fields: string): string[] {
    return fields ? fields.split(',').map(f => f.trim()).filter(Boolean) : [];
  }

  hasSnapshot(log: any): boolean {
    return !!(log && (log.OldData || log.NewData));
  }

  openDiff(log: any): void {
    this.selectedLog = log;
    this.onlyChanged = log.Action === 'EDIT';
    this.buildDiffRows();
  }

  closeDiff(): void {
    this.selectedLog = null;
    this.diffRows = [];
  }

  buildDiffRows(): void {
    if (!this.selectedLog) { this.diffRows = []; return; }
    const oldObj = this.parseJson(this.selectedLog.OldData);
    const newObj = this.parseJson(this.selectedLog.NewData);
    const keys = Array.from(new Set([...Object.keys(oldObj), ...Object.keys(newObj)])).sort();

    const allRows: DiffRow[] = keys.map(field => {
      const oldRaw = oldObj[field];
      const newRaw = newObj[field];
      const oldVal = this.formatVal(oldRaw);
      const newVal = this.formatVal(newRaw);
      const changed = JSON.stringify(oldRaw) !== JSON.stringify(newRaw);
      return { field, oldVal, newVal, changed };
    });

    this.totalFieldCount = allRows.length;
    this.changedCount = allRows.filter(r => r.changed).length;

    if (this.selectedLog.Action === 'EDIT' && this.onlyChanged) {
      this.diffRows = allRows.filter(r => r.changed);
    } else {
      this.diffRows = allRows;
    }
  }

  private parseJson(val: any): Record<string, any> {
    if (!val) return {};
    if (typeof val === 'object') return val;
    try { return JSON.parse(val); } catch { return {}; }
  }

  private formatVal(val: any): string {
    if (val === null || val === undefined || val === '') return '—';
    if (typeof val === 'boolean') return val ? 'true' : 'false';
    if (typeof val === 'object') return JSON.stringify(val);
    return String(val);
  }
}
