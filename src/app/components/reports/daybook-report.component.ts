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
  selector: 'app-daybook-report',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-calendar-day"></i> Daybook Report <span class="badge-count" *ngIf="fyLabel">{{ fyLabel }}</span> <span class="badge-count">{{ rows.length }} Entries</span></h4>
          <div class="d-flex align-items-center gap-2">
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
            <div><label class="form-label mb-1">To Date</label><input type="date" class="form-control" [(ngModel)]="to" /></div>
            <div>
              <label class="form-label mb-1">Voucher Type</label>
              <select class="form-select" [(ngModel)]="type">
                <option value="">All Types</option>
                <option *ngFor="let t of types" [value]="t">{{ t }}</option>
              </select>
            </div>
            <div class="align-self-end">
              <button type="button" class="btn btn-primary-gradient" style="height:40px;" (click)="load()">
                <i class="bi bi-funnel"></i> Show Report
              </button>
            </div>
            <div class="filter-stats ms-auto">
              <span class="badge badge-posted">Debit: ₹{{ totalDebit | number:'1.2-2' }}</span>
              <span class="badge badge-total">Credit: ₹{{ totalCredit | number:'1.2-2' }}</span>
            </div>
          </div>

          <div class="table-responsive">
            <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div><p class="mt-2 text-muted">Loading daybook...</p></div>
            <table class="table-modern" *ngIf="!loading">
              <thead>
                <tr>
                  <th>Date</th>
                  <th>Voucher No</th>
                  <th>Type</th>
                  <th>Account</th>
                  <th>Group</th>
                  <th>Narration</th>
                  <th class="text-end">Debit (₹)</th>
                  <th class="text-end">Credit (₹)</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let r of rows"
                    class="drilldown-row"
                    title="Double-click to open {{ r.SourceDocType || 'Voucher' }} data entry"
                    (dblclick)="openSourceEntry(r)">
                  <td>{{ r.VoucherDate | date:'dd/MM/yyyy' }}</td>
                  <td>
                    <strong>{{ r.VoucherNo }}</strong>
                    <button type="button" class="btn-link p-0 ms-1 text-muted" title="Open in new tab (Multitask)" (click)="openSourceNewTab(r, $event)">
                      <i class="bi bi-box-arrow-up-right" style="font-size:0.75rem;"></i>
                    </button>
                  </td>
                  <td><span class="badge badge-type">{{ r.VoucherType }}</span></td>
                  <td>{{ r.AccountCode }} - {{ r.AccountName }}</td>
                  <td>{{ r.GroupName || '-' }}</td>
                  <td>{{ r.LineNarration || r.VoucherNarration || '-' }}</td>
                  <td class="text-end">{{ r.DebitAmount > 0 ? (r.DebitAmount | number:'1.2-2') : '-' }}</td>
                  <td class="text-end">{{ r.CreditAmount > 0 ? (r.CreditAmount | number:'1.2-2') : '-' }}</td>
                </tr>
                <tr *ngIf="rows.length === 0"><td colspan="8" class="text-center py-4 text-muted">No voucher entries found for the selected criteria.</td></tr>
              </tbody>
              <tfoot *ngIf="rows.length > 0">
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td colspan="6" class="text-end">Grand Total:</td>
                  <td class="text-end">₹{{ totalDebit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ totalCredit | number:'1.2-2' }}</td>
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
    .drilldown-row { cursor: pointer; transition: background-color 0.12s ease; }
    .drilldown-row:hover { background-color: #ecfeff !important; }
  `]
})
export class DaybookReportComponent implements OnInit, OnDestroy {
  rows: any[] = [];
  totalDebit = 0;
  totalCredit = 0;
  loading = false;
  from = '';
  to = '';
  fyLabel = '';
  type = '';
  types = ['Receipt', 'Payment', 'Contra', 'Journal', 'Purchase', 'Sales', 'PurchaseReturn', 'SalesReturn'];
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
    if (qp.get('type')) this.type = qp.get('type')!;
    if (qp.get('from') || qp.get('to')) this.lastRangeKey = `${this.from}|${this.to}`;

    this.fySub = this.fyService.activeYear$.subscribe(() => {
      if (this.applyFinancialYearDates()) {
        this.load();
      }
    });
    this.fyService.ensureLoaded().subscribe();
    this.load();
  }

  openSourceEntry(r: any): void {
    const routePath = r?.SourceRoute || '/vouchers';
    const docId = r?.SourceDocID || r?.VoucherID;
    if (!docId) return;
    const returnUrl = `/reports/daybook?from=${this.from}&to=${this.to}&type=${this.type}`;
    this.router.navigate([routePath], { queryParams: { openId: docId, returnUrl } });
  }

  openSourceNewTab(r: any, ev: Event): void {
    ev.stopPropagation();
    const routePath = r?.SourceRoute || '/vouchers';
    const docId = r?.SourceDocID || r?.VoucherID;
    if (!docId) return;
    const url = this.router.serializeUrl(this.router.createUrlTree([routePath], { queryParams: { openId: docId } }));
    window.open(url, '_blank');
  }

  ngOnDestroy(): void {
    this.fySub?.unsubscribe();
  }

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
    this.reportService.getDaybook({ from: this.from, to: this.to, type: this.type }).subscribe({
      next: (res) => {
        this.rows = res.data?.rows || [];
        this.totalDebit = res.data?.totalDebit || 0;
        this.totalCredit = res.data?.totalCredit || 0;
        this.loading = false;
      },
      error: () => { this.loading = false; }
    });
  }

  exportPdf(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/daybook/pdf?from=${this.from}&to=${this.to}&type=${this.type}`), '_blank'); }
  exportExcel(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/daybook/excel?from=${this.from}&to=${this.to}&type=${this.type}`), '_blank'); }
  print(): void { window.print(); }
}
