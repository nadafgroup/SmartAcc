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
  selector: 'app-balance-sheet-report',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-bank"></i> Balance Sheet <span class="badge-count" *ngIf="fyLabel">{{ fyLabel }}</span></h4>
          <div class="d-flex align-items-center gap-2">
            <button type="button" class="btn-action-toolbar" (click)="toggleAll()">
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
            <div class="filter-stats ms-auto" *ngIf="data">
              <span class="badge badge-total">Closing Stock: ₹{{ data.closingStockTotal | number:'1.2-2' }}</span>
              <span class="badge" [class.badge-active]="data.difference === 0" [class.badge-dr]="data.difference !== 0">
                {{ data.difference === 0 ? 'Balanced' : 'Opening Diff: ₹' + ((data.difference > 0 ? data.difference : -data.difference) | number:'1.2-2') }}
              </span>
            </div>
          </div>

          <ul class="nav nav-tabs mb-3">
            <li class="nav-item">
              <button type="button" class="nav-link" [class.active]="activeTab==='general'" (click)="activeTab='general'">General</button>
            </li>
            <li class="nav-item">
              <button type="button" class="nav-link" [class.active]="activeTab==='preview'" (click)="activeTab='preview'">Preview</button>
            </li>
          </ul>

          <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div><p class="mt-2 text-muted">Generating Balance Sheet...</p></div>

          <!-- Standard Grouped 2-Side T-Format Balance Sheet -->
          <div *ngIf="!loading && data" class="row g-0 border rounded overflow-hidden">
            <!-- LEFT: Capital And Liability -->
            <div class="col-md-6 bs-left-col" style="border-right:2px solid #cbd5e1;">
              <table class="table-modern mb-0">
                <thead>
                  <tr>
                    <th>Capital And Liability</th>
                    <th style="width:155px;" class="text-end">Amount (₹)</th>
                  </tr>
                </thead>
                <tbody>
                  <ng-container *ngFor="let g of data.liabilityGroups">
                    <tr class="group-row" (click)="toggle('L:' + g.GroupName)">
                      <td class="fw-semibold">
                        <i class="bi me-2" [class.bi-dash-square]="isExpanded('L:' + g.GroupName)" [class.bi-plus-square]="!isExpanded('L:' + g.GroupName)" style="color:#0d9488;"></i>
                        {{ g.GroupName }}
                        <span class="badge bg-light text-muted ms-1 border" style="font-size:0.68rem;">{{ g.accounts.length }}</span>
                      </td>
                      <td class="text-end fw-semibold">{{ g.Amount | number:'1.2-2' }}</td>
                    </tr>
                    <ng-container *ngIf="isExpanded('L:' + g.GroupName)">
                      <tr *ngFor="let a of g.accounts"
                          class="drilldown-row child-row"
                          title="Double-click to open {{ a.AccountName }} ledger"
                          (dblclick)="openLedger(a)">
                        <td style="padding-left:34px;">
                          <span class="text-muted me-1">├─</span>{{ a.AccountName }}
                          <button type="button" class="btn-link p-0 ms-1 text-muted" title="Open ledger in new tab" (click)="openLedgerNewTab(a, $event)">
                            <i class="bi bi-box-arrow-up-right" style="font-size:0.7rem;"></i>
                          </button>
                        </td>
                        <td class="text-end">{{ a.Amount | number:'1.2-2' }}</td>
                      </tr>
                    </ng-container>
                  </ng-container>

                  <tr *ngIf="data.netProfitOnly > 0"
                      class="drilldown-row"
                      style="background:#f0fdfa;"
                      title="Double-click to open Profit & Loss Account"
                      (dblclick)="openProfitLoss()">
                    <td>
                      <strong class="text-success">Net Profit</strong>
                      <button type="button" class="btn-link p-0 ms-1 text-muted" title="Open P&L in new tab" (click)="openProfitLossNewTab($event)">
                        <i class="bi bi-box-arrow-up-right" style="font-size:0.7rem;"></i>
                      </button>
                    </td>
                    <td class="text-end fw-bold text-success">{{ data.netProfitOnly | number:'1.2-2' }}</td>
                  </tr>

                  <tr *ngIf="data.openingDiffOnLiabilities > 0" style="background:#fef2f2;">
                    <td class="text-danger fw-semibold">Opening Balance Difference</td>
                    <td class="text-end text-danger fw-semibold">{{ data.openingDiffOnLiabilities | number:'1.2-2' }}</td>
                  </tr>
                </tbody>
                <tfoot>
                  <tr style="background:#f1f5f9;font-weight:700;">
                    <td>Total</td>
                    <td class="text-end">₹{{ data.grandTotal | number:'1.2-2' }}</td>
                  </tr>
                </tfoot>
              </table>
            </div>

            <!-- RIGHT: Assets -->
            <div class="col-md-6">
              <table class="table-modern mb-0">
                <thead>
                  <tr>
                    <th>Assets</th>
                    <th style="width:155px;" class="text-end">Amount (₹)</th>
                  </tr>
                </thead>
                <tbody>
                  <tr *ngIf="data.openingDiffOnAssets > 0" style="background:#fef2f2;">
                    <td class="text-danger fw-semibold">Opening Balance Difference</td>
                    <td class="text-end text-danger fw-semibold">{{ data.openingDiffOnAssets | number:'1.2-2' }}</td>
                  </tr>

                  <ng-container *ngFor="let g of data.assetGroups">
                    <tr class="group-row" (click)="toggle('A:' + g.GroupName)">
                      <td class="fw-semibold">
                        <i class="bi me-2" [class.bi-dash-square]="isExpanded('A:' + g.GroupName)" [class.bi-plus-square]="!isExpanded('A:' + g.GroupName)" style="color:#0d9488;"></i>
                        {{ g.GroupName }}
                        <span class="badge bg-light text-muted ms-1 border" style="font-size:0.68rem;">{{ g.accounts.length }}</span>
                      </td>
                      <td class="text-end fw-semibold">{{ g.Amount | number:'1.2-2' }}</td>
                    </tr>
                    <ng-container *ngIf="isExpanded('A:' + g.GroupName)">
                      <tr *ngFor="let a of g.accounts"
                          class="drilldown-row child-row"
                          [attr.title]="a.IsStock ? 'Double-click to open Stock Summary' : 'Double-click to open Account Ledger'"
                          (dblclick)="a.IsStock ? openStockSummary() : openLedger(a)">
                        <td style="padding-left:34px;">
                          <span class="text-muted me-1">├─</span>{{ a.AccountName }}
                          <button *ngIf="a.AccountID" type="button" class="btn-link p-0 ms-1 text-muted" title="Open ledger in new tab" (click)="openLedgerNewTab(a, $event)">
                            <i class="bi bi-box-arrow-up-right" style="font-size:0.7rem;"></i>
                          </button>
                          <button *ngIf="a.IsStock" type="button" class="btn-link p-0 ms-1 text-muted" title="Open Stock Summary" (click)="openStockSummaryNewTab($event)">
                            <i class="bi bi-box-arrow-up-right" style="font-size:0.7rem;"></i>
                          </button>
                        </td>
                        <td class="text-end">{{ a.Amount | number:'1.2-2' }}</td>
                      </tr>
                    </ng-container>
                  </ng-container>

                  <tr *ngIf="data.netLossOnly > 0"
                      class="drilldown-row"
                      style="background:#fff7ed;"
                      title="Double-click to open Profit & Loss Account"
                      (dblclick)="openProfitLoss()">
                    <td>
                      <strong class="text-danger">Net Loss</strong>
                      <button type="button" class="btn-link p-0 ms-1 text-muted" title="Open P&L in new tab" (click)="openProfitLossNewTab($event)">
                        <i class="bi bi-box-arrow-up-right" style="font-size:0.7rem;"></i>
                      </button>
                    </td>
                    <td class="text-end fw-bold text-danger">{{ data.netLossOnly | number:'1.2-2' }}</td>
                  </tr>
                </tbody>
                <tfoot>
                  <tr style="background:#f1f5f9;font-weight:700;">
                    <td>Total</td>
                    <td class="text-end">₹{{ data.grandTotal | number:'1.2-2' }}</td>
                  </tr>
                </tfoot>
              </table>
            </div>
          </div>

          <div class="text-muted small mt-2" *ngIf="!loading && data">
            <i class="bi bi-hand-index-thumb"></i> <strong>Tip:</strong> Click any group (e.g. <strong>Duties and Taxes</strong>, <strong>Stock In Hand</strong>, <strong>Fixed Assets</strong>) to expand its ledgers. Double-click any ledger to open its Account Ledger, <strong>Net Profit/Loss</strong> to open Profit &amp; Loss, or Stock rows to open Stock Summary.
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
export class BalanceSheetReportComponent implements OnInit, OnDestroy {
  data: any = null;
  from = '';
  to = '';
  fyLabel = '';
  activeTab: 'general' | 'preview' = 'general';
  allExpanded = false;
  expanded = new Set<string>();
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

  isExpanded(key: string): boolean { return this.expanded.has(key); }
  toggle(key: string): void {
    if (this.expanded.has(key)) this.expanded.delete(key);
    else this.expanded.add(key);
  }
  toggleAll(): void {
    this.allExpanded = !this.allExpanded;
    if (this.allExpanded && this.data) {
      this.expanded = new Set([
        ...(this.data.liabilityGroups || []).map((g: any) => 'L:' + g.GroupName),
        ...(this.data.assetGroups || []).map((g: any) => 'A:' + g.GroupName)
      ]);
    } else {
      this.expanded.clear();
    }
  }

  load(): void {
    this.loading = true;
    this.reportService.getBalanceSheet({ from: this.from, to: this.to }).subscribe({
      next: (res) => { this.data = res.data; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }

  openLedger(r: any): void {
    const returnUrl = `/reports/balance-sheet?from=${this.from}&to=${this.to}`;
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

  openProfitLoss(): void {
    const returnUrl = `/reports/balance-sheet?from=${this.from}&to=${this.to}`;
    this.router.navigate(['/reports/profit-loss'], {
      queryParams: { from: this.from, to: this.to, returnUrl }
    });
  }

  openProfitLossNewTab(ev: Event): void {
    ev.stopPropagation();
    const url = this.router.serializeUrl(
      this.router.createUrlTree(['/reports/profit-loss'], { queryParams: { from: this.from, to: this.to } })
    );
    window.open(url, '_blank');
  }

  openStockSummary(): void { this.router.navigate(['/reports/stock-summary']); }
  openStockSummaryNewTab(ev: Event): void { ev.stopPropagation(); window.open('/reports/stock-summary', '_blank'); }

  exportPdf(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/balance-sheet/pdf?from=${this.from}&to=${this.to}`), '_blank'); }
  exportExcel(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/balance-sheet/excel?from=${this.from}&to=${this.to}`), '_blank'); }
  print(): void { window.print(); }
}
