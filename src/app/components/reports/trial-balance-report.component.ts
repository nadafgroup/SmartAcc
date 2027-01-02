import { Component, OnInit, OnDestroy, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { Subscription } from 'rxjs';
import { ReportService } from '../../services/report.service';
import { FinancialYearService } from '../../services/financial-year.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-trial-balance-report',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-bar-chart-line"></i> Trial Balance <span class="badge-count" *ngIf="fyLabel">{{ fyLabel }}</span> <span class="badge-count">{{ (data?.groups || []).length }} Groups</span></h4>
          <div class="d-flex align-items-center gap-2">
            <button type="button" class="btn-action-toolbar" *ngIf="activeTab==='general'" (click)="toggleAll()">
              <i class="bi" [class.bi-arrows-expand]="!allExpanded" [class.bi-arrows-collapse]="allExpanded"></i>
              {{ allExpanded ? 'Collapse All' : 'Expand All' }}
            </button>
            <button type="button" class="btn-action-toolbar" style="background:#dc2626;color:#fff;border-color:#dc2626;" (click)="exportPdf()">
              <i class="bi bi-file-earmark-pdf"></i> PDF
            </button>
            <button type="button" class="btn-action-toolbar" style="background:#16a34a;color:#fff;border-color:#16a34a;" (click)="exportExcel()">
              <i class="bi bi-file-earmark-excel"></i> Excel
            </button>
            <button type="button" class="btn-action-toolbar" style="background:#1d8fe1;color:#fff;border-color:#1d8fe1;" (click)="print()">
              <i class="bi bi-printer"></i> Print
            </button>
          </div>
        </div>
        <div class="card-body">
          <div class="filter-bar">
            <div><label class="form-label mb-1">From Date</label><input type="date" class="form-control" [(ngModel)]="from" /></div>
            <div><label class="form-label mb-1">As On / To Date</label><input type="date" class="form-control" [(ngModel)]="to" /></div>
            <div class="align-self-end">
              <button type="button" class="btn btn-primary-gradient" style="height:40px;" (click)="load()">
                <i class="bi bi-search"></i> Show
              </button>
            </div>
            <div class="align-self-end d-flex align-items-center gap-2" style="height:40px;" *ngIf="activeTab==='detail'">
              <input id="tbHideZero" type="checkbox" class="form-check-input mt-0" [(ngModel)]="hideZero" />
              <label for="tbHideZero" class="form-label mb-0 small fw-semibold" style="cursor:pointer;">Hide Zero</label>
            </div>
            <div class="filter-stats ms-auto" *ngIf="data">
              <span class="badge badge-posted">Debit: ₹{{ data.totalClosingDebit | number:'1.2-2' }}</span>
              <span class="badge badge-total">Credit: ₹{{ data.totalClosingCredit | number:'1.2-2' }}</span>
              <span class="badge" [class.badge-active]="data.difference === 0" [class.badge-dr]="data.difference !== 0">
                {{ data.difference === 0 ? 'Balanced' : 'Opening Diff: ₹' + (data.difference | number:'1.2-2') }}
              </span>
            </div>
          </div>

          <ul class="nav nav-tabs mb-3">
            <li class="nav-item">
              <button type="button" class="nav-link" [class.active]="activeTab==='general'" (click)="activeTab='general'">General</button>
            </li>
            <li class="nav-item">
              <button type="button" class="nav-link" [class.active]="activeTab==='detail'" (click)="activeTab='detail'">Detail Preview</button>
            </li>
            <li class="nav-item">
              <button type="button" class="nav-link" [class.active]="activeTab==='summary'" (click)="activeTab='summary'">Summary Preview</button>
            </li>
          </ul>

          <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div><p class="mt-2 text-muted">Calculating trial balance...</p></div>

          <!-- TAB 1: GENERAL (Expandable Group/Account Tree — exact match to standard Trial Balance) -->
          <div class="table-responsive" *ngIf="!loading && data && activeTab==='general'">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Group / Account</th>
                  <th style="width:180px;" class="text-end">Debit (₹)</th>
                  <th style="width:180px;" class="text-end">Credit (₹)</th>
                </tr>
              </thead>
              <tbody>
                <ng-container *ngFor="let g of data.groups">
                  <tr class="group-row" (click)="toggleGroup(g.GroupName)">
                    <td class="fw-bold">
                      <i class="bi me-2" [class.bi-dash-square]="isExpanded(g.GroupName)" [class.bi-plus-square]="!isExpanded(g.GroupName)" style="color:#0d9488;"></i>
                      {{ g.GroupName }}
                      <span class="badge bg-light text-muted ms-2 border" style="font-size:0.7rem;">{{ g.accounts.length }}</span>
                    </td>
                    <td class="text-end fw-bold">{{ g.ClosingDebit | number:'1.2-2' }}</td>
                    <td class="text-end fw-bold">{{ g.ClosingCredit | number:'1.2-2' }}</td>
                  </tr>
                  <ng-container *ngIf="isExpanded(g.GroupName)">
                    <tr *ngFor="let a of g.accounts"
                        class="drilldown-row child-row"
                        title="Double-click to open {{ a.AccountName }} ledger"
                        (dblclick)="openLedger(a)">
                      <td style="padding-left:38px;">
                        <span class="text-muted me-1">├─</span>
                        {{ a.AccountName }}
                        <small class="text-muted ms-1">({{ a.AccountCode }})</small>
                        <button type="button" class="btn-link p-0 ms-1 text-muted" title="Open ledger in new tab (Multitask)" (click)="openLedgerNewTab(a, $event)">
                          <i class="bi bi-box-arrow-up-right" style="font-size:0.72rem;"></i>
                        </button>
                      </td>
                      <td class="text-end">{{ a.ClosingDebit | number:'1.2-2' }}</td>
                      <td class="text-end">{{ a.ClosingCredit | number:'1.2-2' }}</td>
                    </tr>
                  </ng-container>
                </ng-container>
                <tr *ngIf="data.difference !== 0" style="background:#fef2f2;font-weight:600;">
                  <td class="text-danger"><i class="bi bi-exclamation-triangle me-2"></i>Opening Balance Difference</td>
                  <td class="text-end text-danger">{{ data.difference < 0 ? ((-data.difference) | number:'1.2-2') : '0.00' }}</td>
                  <td class="text-end text-danger">{{ data.difference > 0 ? (data.difference | number:'1.2-2') : '0.00' }}</td>
                </tr>
              </tbody>
              <tfoot>
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td>Total</td>
                  <td class="text-end">₹{{ grandTotal | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ grandTotal | number:'1.2-2' }}</td>
                </tr>
              </tfoot>
            </table>
            <div class="text-muted small mt-2">
              <i class="bi bi-hand-index-thumb"></i> <strong>Tip:</strong> Click any group to expand/collapse its ledgers. Double-click any account to open its Account Ledger (or click <i class="bi bi-box-arrow-up-right"></i> for a new tab).
            </div>
          </div>

          <!-- TAB 2: DETAIL PREVIEW (Opening / Period / Closing) -->
          <div class="table-responsive" *ngIf="!loading && data && activeTab==='detail'">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Code</th>
                  <th>Account Name</th>
                  <th>Group</th>
                  <th>Type</th>
                  <th class="text-end">Opening Dr</th>
                  <th class="text-end">Opening Cr</th>
                  <th class="text-end">Period Dr</th>
                  <th class="text-end">Period Cr</th>
                  <th class="text-end">Closing Dr</th>
                  <th class="text-end">Closing Cr</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let r of visibleDetailRows"
                    class="drilldown-row"
                    title="Double-click to open {{ r.AccountName }} ledger"
                    (dblclick)="openLedger(r)">
                  <td>
                    <strong>{{ r.AccountCode }}</strong>
                    <button type="button" class="btn-link p-0 ms-1 text-muted" title="Open ledger in new tab" (click)="openLedgerNewTab(r, $event)">
                      <i class="bi bi-box-arrow-up-right" style="font-size:0.72rem;"></i>
                    </button>
                  </td>
                  <td>{{ r.AccountName }}</td>
                  <td>{{ r.GroupName || '-' }}</td>
                  <td><span class="badge badge-type">{{ r.GroupType || '-' }}</span></td>
                  <td class="text-end">{{ r.OpeningDebit > 0 ? (r.OpeningDebit | number:'1.2-2') : '-' }}</td>
                  <td class="text-end">{{ r.OpeningCredit > 0 ? (r.OpeningCredit | number:'1.2-2') : '-' }}</td>
                  <td class="text-end">{{ r.PeriodDebit > 0 ? (r.PeriodDebit | number:'1.2-2') : '-' }}</td>
                  <td class="text-end">{{ r.PeriodCredit > 0 ? (r.PeriodCredit | number:'1.2-2') : '-' }}</td>
                  <td class="text-end fw-bold">{{ r.ClosingDebit > 0 ? (r.ClosingDebit | number:'1.2-2') : '-' }}</td>
                  <td class="text-end fw-bold">{{ r.ClosingCredit > 0 ? (r.ClosingCredit | number:'1.2-2') : '-' }}</td>
                </tr>
              </tbody>
              <tfoot>
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td colspan="4" class="text-end">Grand Total:</td>
                  <td class="text-end">₹{{ data.totalOpeningDebit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ data.totalOpeningCredit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ data.totalPeriodDebit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ data.totalPeriodCredit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ data.totalClosingDebit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ data.totalClosingCredit | number:'1.2-2' }}</td>
                </tr>
              </tfoot>
            </table>
          </div>

          <!-- TAB 3: SUMMARY PREVIEW (Group Totals Only) -->
          <div class="table-responsive" *ngIf="!loading && data && activeTab==='summary'">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Account Group</th>
                  <th>Nature / Type</th>
                  <th class="text-end">Accounts</th>
                  <th class="text-end">Debit (₹)</th>
                  <th class="text-end">Credit (₹)</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let g of data.groups">
                  <td class="fw-semibold">{{ g.GroupName }}</td>
                  <td><span class="badge badge-type">{{ g.GroupType || '-' }}</span></td>
                  <td class="text-end">{{ g.accounts.length }}</td>
                  <td class="text-end">{{ g.ClosingDebit | number:'1.2-2' }}</td>
                  <td class="text-end">{{ g.ClosingCredit | number:'1.2-2' }}</td>
                </tr>
              </tbody>
              <tfoot>
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td colspan="3" class="text-end">Grand Total:</td>
                  <td class="text-end">₹{{ data.totalClosingDebit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ data.totalClosingCredit | number:'1.2-2' }}</td>
                </tr>
              </tfoot>
            </table>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .group-row { cursor: pointer; background: #f8fafc; transition: background-color 0.12s ease; }
    .group-row:hover { background: #e0f2fe !important; }
    .child-row { background: #ffffff; }
    .drilldown-row { cursor: pointer; transition: background-color 0.12s ease; }
    .drilldown-row:hover { background-color: #ecfeff !important; }
  `]
})
export class TrialBalanceReportComponent implements OnInit, OnDestroy {
  data: any = null;
  from = '';
  to = '';
  fyLabel = '';
  activeTab: 'general' | 'detail' | 'summary' = 'general';
  hideZero = true;
  allExpanded = false;
  expandedGroups = new Set<string>();
  loading = false;
  private fySub?: Subscription;
  private lastRangeKey = '';

  constructor(
    private reportService: ReportService,
    private fyService: FinancialYearService,
    private route: ActivatedRoute,
    private router: Router,
    private workspaceCtx: WorkspaceContextService
  ) {}

  get grandTotal(): number {
    if (!this.data) return 0;
    return Math.max(Number(this.data.totalClosingDebit || 0), Number(this.data.totalClosingCredit || 0));
  }

  get visibleDetailRows(): any[] {
    const rows = this.data?.rows || [];
    if (!this.hideZero) return rows;
    return rows.filter((r: any) =>
      r.OpeningDebit > 0 || r.OpeningCredit > 0 ||
      r.PeriodDebit > 0 || r.PeriodCredit > 0 ||
      r.ClosingDebit > 0 || r.ClosingCredit > 0
    );
  }

  ngOnInit(): void {
    const qp = this.route.snapshot.queryParamMap;
    this.applyFinancialYearDates();
    if (qp.get('from')) this.from = qp.get('from')!;
    if (qp.get('to')) this.to = qp.get('to')!;
    if (qp.get('from') || qp.get('to')) this.lastRangeKey = `${this.from}|${this.to}`;

    this.fySub = this.fyService.activeYear$.subscribe(() => {
      if (this.applyFinancialYearDates()) this.load();
    });
    this.fyService.ensureLoaded().subscribe();
    this.load();
  }

  ngOnDestroy(): void { this.fySub?.unsubscribe(); }

  private applyFinancialYearDates(): boolean {
    const range = this.fyService.getActiveDateRange();
    const key = `${range.fromDate}|${range.toDate}`;
    this.fyLabel = range.label;
    if (key === this.lastRangeKey) return false;
    this.lastRangeKey = key;
    this.from = range.fromDate;
    this.to = range.toDate;
    return true;
  }

  isExpanded(groupName: string): boolean { return this.expandedGroups.has(groupName); }

  toggleGroup(groupName: string): void {
    if (this.expandedGroups.has(groupName)) this.expandedGroups.delete(groupName);
    else this.expandedGroups.add(groupName);
  }

  toggleAll(): void {
    this.allExpanded = !this.allExpanded;
    if (this.allExpanded) {
      this.expandedGroups = new Set((this.data?.groups || []).map((g: any) => g.GroupName));
    } else {
      this.expandedGroups.clear();
    }
  }

  load(): void {
    this.loading = true;
    this.reportService.getTrialBalance(this.from, this.to).subscribe({
      next: (res) => { this.data = res.data; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }

  openLedger(r: any): void {
    const returnUrl = `/reports/trial-balance?from=${this.from}&to=${this.to}`;
    this.router.navigate(['/reports/ledger'], {
      queryParams: { accountId: r.AccountID, from: this.from, to: this.to, returnUrl }
    });
  }

  openLedgerNewTab(r: any, ev: Event): void {
    ev.stopPropagation();
    const url = this.router.serializeUrl(
      this.router.createUrlTree(['/reports/ledger'], { queryParams: { accountId: r.AccountID, from: this.from, to: this.to } })
    );
    window.open(url, '_blank');
  }

  exportPdf(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/trial-balance/pdf?from=${this.from}&to=${this.to}`), '_blank'); }
  exportExcel(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/trial-balance/excel?from=${this.from}&to=${this.to}`), '_blank'); }
  print(): void { window.print(); }
}
