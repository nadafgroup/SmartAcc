import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProductCatalogService } from '../../services/product-catalog.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-product-gst-rates',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-percent"></i> GST Rate Item-Wise Update</h4>
          <div class="d-flex gap-2">
            <button type="button" class="btn btn-sm btn-outline-secondary" (click)="execute()" [disabled]="loading">Cancel</button>
            <button type="button" class="btn btn-sm btn-primary" (click)="updateAll()" [disabled]="saving || dirtyCount === 0">
              <i class="bi bi-floppy"></i> {{ saving ? 'Updating...' : 'Update (' + dirtyCount + ')' }}
            </button>
          </div>
        </div>

        <div class="card-body">
          <div class="d-flex flex-wrap align-items-end gap-3 mb-3 pb-2 border-bottom">
            <div>
              <label class="form-label mb-1 small fw-bold">From Date</label>
              <input type="date" class="form-control form-control-sm" [(ngModel)]="effectiveDate" />
            </div>
            <div>
              <label class="form-label mb-1 small fw-bold">GST Under Registration</label>
              <select class="form-select form-select-sm" style="width:160px;" [(ngModel)]="gstUnderReg">
                <option value="Regular">Regular</option>
                <option value="Composition">Composition</option>
              </select>
            </div>
            <div>
              <label class="form-label mb-1 small fw-bold">Product Group</label>
              <select class="form-select form-select-sm" style="width:160px;" [(ngModel)]="groupId">
                <option [ngValue]="''">All Groups</option>
                <option *ngFor="let g of groups" [ngValue]="g.GroupID">{{ g.GroupName }}</option>
              </select>
            </div>
            <button type="button" class="btn btn-sm btn-info text-white fw-semibold" (click)="execute()" [disabled]="loading">
              <i class="bi bi-play-fill"></i> {{ loading ? 'Loading...' : 'Execute' }}
            </button>
            <div class="ms-auto">
              <input type="text" class="form-control form-control-sm" style="width:220px;" [(ngModel)]="search" placeholder="Search title / HSN / group..." />
            </div>
          </div>

          <div class="table-responsive" style="max-height:60vh;overflow:auto;">
            <table class="table table-sm table-bordered table-hover mb-0" style="font-size:0.8rem;">
              <thead style="position:sticky;top:0;z-index:2;background:#e8f1fb;color:#0f2447;">
                <tr>
                  <th style="width:120px;">Group</th>
                  <th>Title</th>
                  <th style="width:110px;">HSN Code</th>
                  <th style="width:90px;" class="text-end">GST %</th>
                  <th style="width:90px;" class="text-end">IGST %</th>
                  <th style="width:90px;" class="text-end">SGST %</th>
                  <th style="width:90px;" class="text-end">CGST %</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let r of filteredRows | slice:0:250" [class.table-warning]="r._dirty">
                  <td>{{ r.GroupName || '-' }}</td>
                  <td class="fw-semibold">{{ r.TitleName }}</td>
                  <td>{{ r.HSNCode || '-' }}</td>
                  <td><input type="number" step="0.5" class="form-control form-control-sm text-end" [(ngModel)]="r.GSTRate" (ngModelChange)="onGstChange(r)" /></td>
                  <td><input type="number" step="0.5" class="form-control form-control-sm text-end" [(ngModel)]="r.IGSTRate" (ngModelChange)="r._dirty = true" /></td>
                  <td><input type="number" step="0.25" class="form-control form-control-sm text-end" [(ngModel)]="r.SGSTRate" (ngModelChange)="r._dirty = true" /></td>
                  <td><input type="number" step="0.25" class="form-control form-control-sm text-end" [(ngModel)]="r.CGSTRate" (ngModelChange)="r._dirty = true" /></td>
                </tr>
                <tr *ngIf="!loading && filteredRows.length === 0">
                  <td colspan="7" class="text-center text-muted py-4">Click <strong>Execute</strong> to load item-wise GST rates.</td>
                </tr>
              </tbody>
            </table>
          </div>
          <div class="mt-2 small text-muted">
            Showing up to 250 of {{ filteredRows.length }} titles. Updating Regular GST rates automatically syncs to linked Products.
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class ProductGstRatesComponent implements OnInit {
  effectiveDate = new Date().toISOString().slice(0, 10);
  gstUnderReg = 'Regular';
  groupId: any = '';
  search = '';
  groups: any[] = [];
  rows: any[] = [];
  loading = false;
  saving = false;
  error = '';
  success = '';

  constructor(private cat: ProductCatalogService) {}
  ngOnInit(): void {
    this.cat.getGroupsAll().subscribe({ next: r => this.groups = r.data || [] });
    this.execute();
  }
  execute(): void {
    this.loading = true; this.error = '';
    this.cat.getGstRates(this.effectiveDate, this.gstUnderReg, this.groupId || null).subscribe({
      next: r => { this.rows = (r.data || []).map((x: any) => ({ ...x, GSTRate: Number(x.GSTRate || 0), IGSTRate: Number(x.IGSTRate || 0), SGSTRate: Number(x.SGSTRate || 0), CGSTRate: Number(x.CGSTRate || 0), _dirty: false })); this.loading = false; },
      error: e => { this.error = e.error?.message || 'Failed to load GST rates'; this.loading = false; }
    });
  }
  onGstChange(r: any): void {
    const g = Number(r.GSTRate || 0);
    r.IGSTRate = g; r.SGSTRate = g / 2; r.CGSTRate = g / 2; r._dirty = true;
  }
  get dirtyCount(): number { return this.rows.filter(r => r._dirty).length; }
  get filteredRows(): any[] {
    const q = this.search.trim().toLowerCase();
    if (!q) return this.rows;
    return this.rows.filter(r =>
      String(r.TitleName || '').toLowerCase().includes(q)
      || String(r.HSNCode || '').toLowerCase().includes(q)
      || String(r.GroupName || '').toLowerCase().includes(q)
    );
  }
  updateAll(): void {
    const dirty = this.rows.filter(r => r._dirty);
    if (dirty.length === 0) return;
    this.saving = true; this.error = '';
    this.cat.bulkUpdateGstRates({ effectiveDate: this.effectiveDate, gstUnderReg: this.gstUnderReg, rows: dirty }).subscribe({
      next: r => { this.success = r.message || 'GST rates updated!'; this.saving = false; this.execute(); setTimeout(() => this.success = '', 3500); },
      error: e => { this.error = e.error?.message || 'Update failed'; this.saving = false; }
    });
  }
}
