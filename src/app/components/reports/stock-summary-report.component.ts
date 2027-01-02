import { Component, OnInit, OnDestroy, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Subscription } from 'rxjs';
import { ReportService } from '../../services/report.service';
import { FinancialYearService } from '../../services/financial-year.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-stock-summary-report',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-boxes"></i> Stock Summary Report <span class="badge-count" *ngIf="fyLabel">{{ fyLabel }}</span> <span class="badge-count">{{ rows.length }} Products</span></h4>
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
            <div class="align-self-end">
              <button type="button" class="btn btn-primary-gradient" style="height:40px;" (click)="load()">
                <i class="bi bi-arrow-repeat"></i> Refresh
              </button>
            </div>
          </div>

          <div class="row g-3 mb-3">
            <div class="col-md-4"><div class="p-3 rounded border bg-light"><small class="text-muted">Total Products</small><div class="fw-bold fs-5">{{ rows.length }}</div></div></div>
            <div class="col-md-4"><div class="p-3 rounded border bg-light"><small class="text-muted">Total Stock Qty</small><div class="fw-bold fs-5">{{ totalQty | number }}</div></div></div>
            <div class="col-md-4"><div class="p-3 rounded border" style="background:#f0fdfa;border-color:#99f6e4 !important;"><small class="text-muted">Total Stock Valuation</small><div class="fw-bold fs-5" style="color:#0f766e;">₹{{ totalValue | number:'1.2-2' }}</div></div></div>
          </div>

          <div class="table-responsive">
            <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div></div>
            <table class="table-modern" *ngIf="!loading">
              <thead>
                <tr>
                  <th>#</th>
                  <th>Product Code</th>
                  <th>Product Name</th>
                  <th>Category</th>
                  <th class="text-end">Unit Price (₹)</th>
                  <th class="text-end">Purchased Qty</th>
                  <th class="text-end">Current Stock</th>
                  <th class="text-end">Stock Value (₹)</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let r of rows; let i = index">
                  <td>{{ i + 1 }}</td>
                  <td><strong>{{ r.ProductCode }}</strong></td>
                  <td>{{ r.ProductName }}</td>
                  <td><span class="badge badge-type">{{ r.Category }}</span></td>
                  <td class="text-end">₹{{ r.Price | number:'1.2-2' }}</td>
                  <td class="text-end">{{ r.TotalPurchasedQty }}</td>
                  <td class="text-end fw-bold">{{ r.StockQuantity }}</td>
                  <td class="text-end fw-bold">₹{{ r.StockValue | number:'1.2-2' }}</td>
                  <td><span class="badge" [class.badge-active]="r.IsActive" [class.badge-inactive]="!r.IsActive">{{ r.IsActive ? 'Active' : 'Inactive' }}</span></td>
                </tr>
              </tbody>
              <tfoot>
                <tr style="background:#f1f5f9;font-weight:700;">
                  <td colspan="6" class="text-end">Grand Total:</td>
                  <td class="text-end">{{ totalQty | number }}</td>
                  <td class="text-end">₹{{ totalValue | number:'1.2-2' }}</td>
                  <td></td>
                </tr>
              </tfoot>
            </table>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class StockSummaryReportComponent implements OnInit, OnDestroy {
  rows: any[] = [];
  totalQty = 0;
  totalValue = 0;
  from = '';
  to = '';
  fyLabel = '';
  loading = false;
  private fySub?: Subscription;
  private lastRangeKey = '';

  constructor(
    private reportService: ReportService,
    private fyService: FinancialYearService,
    private workspaceCtx: WorkspaceContextService
  ) {}

  ngOnInit(): void {
    this.applyFinancialYearDates();
    this.fySub = this.fyService.activeYear$.subscribe(() => {
      if (this.applyFinancialYearDates()) {
        this.load();
      }
    });
    this.fyService.ensureLoaded().subscribe();
    this.load();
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
    this.reportService.getStockSummary(this.from, this.to).subscribe({
      next: (res) => {
        this.rows = res.data?.rows || [];
        this.totalQty = res.data?.totalQty || 0;
        this.totalValue = res.data?.totalValue || 0;
        this.loading = false;
      },
      error: () => { this.loading = false; }
    });
  }

  exportPdf(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/stock-summary/pdf?from=${this.from}&to=${this.to}`), '_blank'); }
  exportExcel(): void { window.open(this.workspaceCtx.appendScopeParams(`/api/print/stock-summary/excel?from=${this.from}&to=${this.to}`), '_blank'); }
  print(): void { window.print(); }
}
