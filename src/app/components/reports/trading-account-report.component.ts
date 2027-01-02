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
  selector: 'app-trading-account-report',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-arrow-left-right"></i> Trading Account <span class="badge-count" *ngIf="fyLabel">{{ fyLabel }}</span></h4>
          <div class="d-flex align-items-center gap-2">
            <button *ngIf="returnUrl" type="button" class="btn-action-toolbar" (click)="goBack()">
              <i class="bi bi-arrow-left"></i> Back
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
              <span class="badge" [class.badge-active]="data.grossProfit > 0" [class.badge-dr]="data.grossLoss > 0">
                {{ data.grossLoss > 0 ? 'Gross Loss' : 'Gross Profit' }}: ₹{{ (data.grossLoss > 0 ? data.grossLoss : data.grossProfit) | number:'1.2-2' }}
              </span>
              <span class="badge badge-total">Closing Stock: ₹{{ data.closingStockTotal | number:'1.2-2' }}</span>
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

          <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div><p class="mt-2 text-muted">Generating Trading Account...</p></div>

          <div *ngIf="!loading && data" class="table-responsive">
            <table class="table-modern t-account-table">
              <thead>
                <tr>
                  <th style="width:34%;">Expenses (Dr)</th>
                  <th style="width:16%;" class="text-end">Amount (₹)</th>
                  <th style="width:34%; border-left:2px solid #cbd5e1;">Income (Cr)</th>
                  <th style="width:16%;" class="text-end">Amount (₹)</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let i of rowIndices">
                  <td [class.drilldown-cell]="debitRows[i]?.AccountID"
                      [attr.title]="debitRows[i]?.AccountID ? 'Double-click to open Account Ledger' : null"
                      (dblclick)="debitRows[i]?.AccountID && openLedger(debitRows[i])">
                    <ng-container *ngIf="debitRows[i] as d">
                      <span [class.fw-bold]="d.isBalancing" [class.text-success]="d.label === 'Gross Profit'">{{ d.label }}</span>
                      <button *ngIf="d.AccountID" type="button" class="btn-link p-0 ms-1 text-muted" title="Open in new tab" (click)="openLedgerNewTab(d, $event)">
                        <i class="bi bi-box-arrow-up-right" style="font-size:0.72rem;"></i>
                      </button>
                    </ng-container>
                  </td>
                  <td class="text-end" [class.fw-bold]="debitRows[i]?.isBalancing">
                    {{ debitRows[i] ? (debitRows[i].Amount | number:'1.2-2') : '' }}
                  </td>
                  <td style="border-left:2px solid #cbd5e1;"
                      [class.drilldown-cell]="creditRows[i]?.AccountID || creditRows[i]?.IsStock"
                      [attr.title]="creditRows[i]?.IsStock ? 'Double-click to open Stock Summary' : (creditRows[i]?.AccountID ? 'Double-click to open Account Ledger' : null)"
                      (dblclick)="onCreditDblClick(creditRows[i])">
                    <ng-container *ngIf="creditRows[i] as c">
                      <span [class.fw-bold]="c.isBalancing" [class.text-danger]="c.label === 'Gross Loss'">{{ c.label }}</span>
                      <button *ngIf="c.AccountID" type="button" class="btn-link p-0 ms-1 text-muted" title="Open in new tab" (click)="openLedgerNewTab(c, $event)">
                        <i class="bi bi-box-arrow-up-right" style="font-size:0.72rem;"></i>
                      </button>
                      <button *ngIf="c.IsStock" type="button" class="btn-link p-0 ms-1 text-muted" title="Open Stock Summary" (click)="openStockSummaryNewTab($event)">
                        <i class="bi bi-box-arrow-up-right" style="font-size:0.72rem;"></i>
                      </button>
                    </ng-container>
                  </td>
                  <td class="text-end" [class.fw-bold]="creditRows[i]?.isBalancing">
                    {{ creditRows[i] ? (creditRows[i].Amount | number:'1.2-2') : '' }}
                  </td>
                </tr>
              </tbody>
              <tfoot>
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td>Total</td>
                  <td class="text-end">₹{{ data.total | number:'1.2-2' }}</td>
                  <td style="border-left:2px solid #cbd5e1;">Total</td>
                  <td class="text-end">₹{{ data.total | number:'1.2-2' }}</td>
                </tr>
              </tfoot>
            </table>
            <div class="text-muted small mt-2">
              <i class="bi bi-hand-index-thumb"></i> <strong>Tip:</strong> Double-click any Purchase/Sales account to open its Account Ledger, or double-click any Closing Stock line to open Inventory Stock Summary.
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .drilldown-cell { cursor: pointer; }
    .drilldown-cell:hover { background-color: #ecfeff !important; }
    .t-account-table td { vertical-align: middle; }
  `]
})
export class TradingAccountReportComponent implements OnInit, OnDestroy {
  data: any = null;
  from = '';
  to = '';
  fyLabel = '';
  loading = false;
  activeTab: 'general' | 'preview' = 'general';
  returnUrl: string | null = null;
  private fySub?: Subscription;
  private lastRangeKey = '';

  constructor(
    private reportService: ReportService,
    private fyService: FinancialYearService,
    private route: ActivatedRoute,
    private router: Router,
    private workspaceCtx: WorkspaceContextService
  ) {}

  get debitRows(): any[] {
    if (!this.data) return [];
    const list = (this.data.debitItems || []).map((r: any) => ({ ...r, label: r.AccountName, isBalancing: false }));
    if (this.data.grossProfit > 0) {
      list.push({ label: 'Gross Profit', Amount: this.data.grossProfit, isBalancing: true });
    }
    return list;
  }

  get creditRows(): any[] {
    if (!this.data) return [];
    const list = (this.data.creditItems || []).map((r: any) => ({ ...r, label: r.AccountName, isBalancing: false }));
    if (this.data.grossLoss > 0) {
      list.push({ label: 'Gross Loss', Amount: this.data.grossLoss, isBalancing: true });
    }
    return list;
  }

  get rowIndices(): number[] {
    const len = Math.max(this.debitRows.length, this.creditRows.length, 1);
    return Array.from({ length: len }, (_, i) => i);
  }

  ngOnInit(): void {
    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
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

  load(): void {
    this.loading = true;
    this.reportService.getTradingAccount(this.from, this.to).subscribe({
      next: (res) => { this.data = res.data; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }

  goBack(): void { if (this.returnUrl) this.router.navigateByUrl(this.returnUrl); }

  onCreditDblClick(c: any): void {
    if (!c) return;
    if (c.IsStock) this.router.navigate(['/reports/stock-summary']);
    else if (c.AccountID) this.openLedger(c);
  }

  openLedger(r: any): void {
    const returnUrl = `/reports/trading-account?from=${this.from}&to=${this.to}`;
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

  openStockSummaryNewTab(ev: Event): void {
    ev.stopPropagation();
    window.open('/reports/stock-summary', '_blank');
  }

  exportPdf(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/trading-account/pdf?from=${this.from}&to=${this.to}`), '_blank'); }
  exportExcel(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/trading-account/excel?from=${this.from}&to=${this.to}`), '_blank'); }
  print(): void { window.print(); }
}
