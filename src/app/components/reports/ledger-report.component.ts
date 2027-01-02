import { Component, OnInit, OnDestroy, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { Subscription } from 'rxjs';
import { ReportService } from '../../services/report.service';
import { AccountInfoService } from '../../services/account-info.service';
import { FinancialYearService } from '../../services/financial-year.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { AccountPickerComponent } from '../../shared/account-picker/account-picker.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-ledger-report',
  standalone: true,
  imports: [CommonModule, FormsModule, AccountPickerComponent],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-journal-bookmark"></i> Account Ledger Report <span class="badge-count" *ngIf="fyLabel">{{ fyLabel }}</span></h4>
          <div class="d-flex align-items-center gap-2">
            <button *ngIf="returnUrl" type="button" class="btn-action-toolbar" (click)="goBack()">
              <i class="bi bi-arrow-left"></i> Back
            </button>
            <button type="button" class="btn-action-toolbar" style="background:#dc2626;color:#fff;border-color:#dc2626;" (click)="exportPdf()" [disabled]="!accountId">
              <i class="bi bi-file-earmark-pdf"></i> PDF
            </button>
            <button type="button" class="btn-action-toolbar" style="background:#16a34a;color:#fff;border-color:#16a34a;" (click)="exportExcel()" [disabled]="!accountId">
              <i class="bi bi-file-earmark-excel"></i> Excel
            </button>
            <button type="button" class="btn-action-toolbar" style="background:#1d8fe1;color:#fff;border-color:#1d8fe1;" (click)="print()">
              <i class="bi bi-printer"></i> Print
            </button>
          </div>
        </div>
        <div class="card-body">
          <div class="filter-bar">
            <div style="min-width:320px;">
              <label class="form-label mb-1">Account Ledger <span class="text-danger">*</span></label>
              <app-account-picker
                [accounts]="accounts"
                [selectedId]="accountId"
                (selectedIdChange)="onAccountPicked($event)"
                placeholder="Type to search account ledger...">
              </app-account-picker>
            </div>
            <div><label class="form-label mb-1">From Date <small class="text-muted">(FY Start)</small></label><input type="date" class="form-control" [(ngModel)]="from" /></div>
            <div><label class="form-label mb-1">To Date <small class="text-muted">(Till Date)</small></label><input type="date" class="form-control" [(ngModel)]="to" /></div>
            <div class="align-self-end">
              <button type="button" class="btn btn-primary-gradient" style="height:40px;" (click)="load()" [disabled]="!accountId">
                <i class="bi bi-search"></i> View Ledger
              </button>
            </div>
          </div>

          <div *ngIf="ledger" class="row g-3 mb-3">
            <div class="col-md-3 col-sm-6"><div class="p-3 rounded border bg-light"><small class="text-muted">Opening Balance</small><div class="fw-bold fs-6">₹{{ ledger.openingBalance | number:'1.2-2' }} {{ ledger.openingType }}</div></div></div>
            <div class="col-md-3 col-sm-6"><div class="p-3 rounded border bg-light"><small class="text-muted">Total Debit</small><div class="fw-bold fs-6 text-danger">₹{{ ledger.totalDebit | number:'1.2-2' }}</div></div></div>
            <div class="col-md-3 col-sm-6"><div class="p-3 rounded border bg-light"><small class="text-muted">Total Credit</small><div class="fw-bold fs-6 text-success">₹{{ ledger.totalCredit | number:'1.2-2' }}</div></div></div>
            <div class="col-md-3 col-sm-6"><div class="p-3 rounded border" style="background:#f0fdfa;border-color:#99f6e4 !important;"><small class="text-muted">Closing Balance</small><div class="fw-bold fs-6" style="color:#0f766e;">₹{{ ledger.closingBalance | number:'1.2-2' }} {{ ledger.closingType }}</div></div></div>
          </div>

          <div class="table-responsive">
            <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div><p class="mt-2 text-muted">Loading ledger...</p></div>
            <table class="table-modern" *ngIf="!loading && ledger">
              <thead>
                <tr>
                  <th>Date</th>
                  <th>Voucher No</th>
                  <th>Type</th>
                  <th>Narration</th>
                  <th class="text-end">Debit (₹)</th>
                  <th class="text-end">Credit (₹)</th>
                  <th class="text-end">Running Balance (₹)</th>
                </tr>
              </thead>
              <tbody>
                <tr style="background:#f8fafc;font-weight:600;">
                  <td colspan="6">Opening Balance</td>
                  <td class="text-end">₹{{ ledger.openingBalance | number:'1.2-2' }} {{ ledger.openingType }}</td>
                </tr>
                <tr *ngFor="let r of ledger.rows"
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
                  <td>{{ r.Narration || '-' }}</td>
                  <td class="text-end">{{ r.DebitAmount > 0 ? (r.DebitAmount | number:'1.2-2') : '-' }}</td>
                  <td class="text-end">{{ r.CreditAmount > 0 ? (r.CreditAmount | number:'1.2-2') : '-' }}</td>
                  <td class="text-end fw-bold">₹{{ r.RunningBalance | number:'1.2-2' }} <span [class]="r.RunningType === 'Dr' ? 'badge-dr' : 'badge-cr'">{{ r.RunningType }}</span></td>
                </tr>
                <tr *ngIf="ledger.rows.length > 0">
                  <td colspan="7" class="text-muted small py-2" style="background:#f8fafc;">
                    <i class="bi bi-hand-index-thumb"></i> <strong>Tip:</strong> Double-click any row to jump directly to its Data Entry screen (or click <i class="bi bi-box-arrow-up-right"></i> to open in a new tab for multitasking).
                  </td>
                </tr>
                <tr *ngIf="ledger.rows.length === 0"><td colspan="7" class="text-center py-4 text-muted">No voucher transactions posted for this account.</td></tr>
              </tbody>
              <tfoot>
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td colspan="4" class="text-end">Closing Totals:</td>
                  <td class="text-end">₹{{ ledger.totalDebit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ ledger.totalCredit | number:'1.2-2' }}</td>
                  <td class="text-end">₹{{ ledger.closingBalance | number:'1.2-2' }} {{ ledger.closingType }}</td>
                </tr>
              </tfoot>
            </table>
            <div *ngIf="!loading && !ledger" class="text-center py-5 text-muted">Select an account and click <strong>View Ledger</strong>.</div>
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
export class LedgerReportComponent implements OnInit, OnDestroy {
  accounts: any[] = [];
  accountId: any = '';
  accountSearch = '';
  from = '';
  to = '';
  fyLabel = '';
  ledger: any = null;
  loading = false;
  returnUrl: string | null = null;
  private fySub?: Subscription;
  private lastRangeKey = '';

  constructor(
    private reportService: ReportService,
    private accountService: AccountInfoService,
    private fyService: FinancialYearService,
    private route: ActivatedRoute,
    private router: Router,
    private workspaceCtx: WorkspaceContextService
  ) {}

  ngOnInit(): void {
    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const qpAccId = qp.get('accountId');
    const qpFrom = qp.get('from');
    const qpTo = qp.get('to');

    this.applyFinancialYearDates(false);
    if (qpFrom) this.from = qpFrom;
    if (qpTo) this.to = qpTo;
    if (qpFrom || qpTo) this.lastRangeKey = `${this.from}|${this.to}`;

    this.fySub = this.fyService.activeYear$.subscribe(() => {
      this.applyFinancialYearDates(true);
    });
    this.fyService.ensureLoaded().subscribe();

    this.accountService.getAccounts().subscribe({
      next: (res) => {
        this.accounts = res.data || [];
        if (this.accounts.length > 0) {
          const preselect = qpAccId ? this.accounts.find(a => String(a.AccountID) === String(qpAccId)) : null;
          const target = preselect || this.accounts[0];
          this.accountId = target.AccountID;
          this.accountSearch = `${target.AccountCode} - ${target.AccountName}`;
          this.load();
        }
      }
    });
  }

  goBack(): void {
    if (this.returnUrl) this.router.navigateByUrl(this.returnUrl);
  }

  openSourceEntry(r: any): void {
    const routePath = r?.SourceRoute || '/vouchers';
    const docId = r?.SourceDocID || r?.VoucherID;
    if (!docId) return;
    const returnUrl = `/reports/ledger?accountId=${this.accountId}&from=${this.from}&to=${this.to}`;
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

  private applyFinancialYearDates(reloadIfChanged: boolean): void {
    const range = this.fyService.getActiveDateRange();
    // Ledger picks From Date from Financial Year, To Date is always till date (today)
    const nextFrom = range.fromDate;
    const nextTo = range.today;
    const key = `${nextFrom}|${nextTo}`;
    this.fyLabel = range.label;
    if (key === this.lastRangeKey) return;
    this.lastRangeKey = key;
    this.from = nextFrom;
    this.to = nextTo;
    if (reloadIfChanged && this.accountId) {
      this.load();
    }
  }

  onAccountPicked(id: number | string): void {
    this.accountId = id || '';
    if (this.accountId) this.load();
    else this.ledger = null;
  }

  onAccountSearchChange(val: string): void {
    const q = (val || '').trim().toLowerCase();
    const qNoSpace = q.replace(/\s+/g, '');
    const exact = this.accounts.find(a => `${a.AccountCode} - ${a.AccountName}`.toLowerCase() === q);
    const match = exact || this.accounts.find(a =>
      a.AccountName?.toLowerCase().includes(q) ||
      a.AccountName?.toLowerCase().replace(/\s+/g, '').includes(qNoSpace) ||
      a.AccountCode?.toLowerCase().includes(q)
    );
    this.accountId = match ? match.AccountID : '';
  }

  load(): void {
    if (!this.accountId) return;
    this.loading = true;
    this.reportService.getLedger(Number(this.accountId), this.from, this.to).subscribe({
      next: (res) => { this.ledger = res.data; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }

  exportPdf(): void {
    if (!this.accountId) return;
    window.open(this.workspaceCtx.appendScopeParams(`/api/print/ledger/pdf?accountId=${this.accountId}&from=${this.from}&to=${this.to}`), '_blank');
  }

  exportExcel(): void {
    if (!this.accountId) return;
    window.open(this.workspaceCtx.appendScopeParams(`/api/print/ledger/excel?accountId=${this.accountId}&from=${this.from}&to=${this.to}`), '_blank');
  }

  print(): void { window.print(); }
}
