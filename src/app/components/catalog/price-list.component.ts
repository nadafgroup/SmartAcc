import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { ProductCatalogService } from '../../services/product-catalog.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-price-list',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-cash-coin"></i> Price List Update</h4>
          <div class="d-flex align-items-center gap-2">
            <input type="text" class="form-control form-control-sm" style="width:220px;" [(ngModel)]="prodSearch" placeholder="Search product..." />
            <button type="button" class="btn btn-sm btn-primary" [disabled]="saving || dirtyCount === 0" (click)="save()">
              <i class="bi bi-floppy"></i> {{ saving ? 'Saving...' : 'Save (' + dirtyCount + ')' }}
            </button>
          </div>
        </div>
        <div class="card-body p-0">
          <div class="pl-split">
            <!-- Left Pane: Companies (Manufacturers) -->
            <div class="pl-left">
              <div class="p-2 border-bottom bg-light">
                <input type="text" class="form-control form-control-sm" [(ngModel)]="mfgSearch" placeholder="Search company..." />
              </div>
              <div class="pl-mfg-list">
                <div class="pl-mfg-item" [class.active]="selectedMfgId === null" (click)="selectMfg(null)">
                  All Companies
                </div>
                <div *ngFor="let m of filteredMfgs" class="pl-mfg-item" [class.active]="selectedMfgId === m.MfgID" (click)="selectMfg(m.MfgID)">
                  {{ m.MfgName }}
                </div>
              </div>
            </div>

            <!-- Right Pane: Editable Price Grid -->
            <div class="pl-right">
              <div *ngIf="loading" class="text-center py-5 text-muted">Loading products...</div>
              <div *ngIf="!loading" class="table-responsive" style="max-height:66vh;overflow:auto;">
                <table class="table table-sm table-bordered table-hover mb-0" style="font-size:0.79rem;">
                  <thead style="position:sticky;top:0;z-index:2;background:#e8f1fb;color:#0f2447;">
                    <tr>
                      <th>Product</th>
                      <th style="width:115px;" class="text-end">WholeSale (Cash)</th>
                      <th style="width:120px;" class="text-end">WholeSale (Credit)</th>
                      <th style="width:105px;" class="text-end">Retail (Cash)</th>
                      <th style="width:110px;" class="text-end">Retail (Credit)</th>
                      <th style="width:95px;" class="text-end">MRP</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr *ngFor="let p of filteredProds | slice:0:250" [class.table-warning]="p._dirty">
                      <td class="fw-semibold">{{ p.ProductName }} <small class="text-muted" *ngIf="p.HSNCode">({{ p.HSNCode }})</small></td>
                      <td><input type="number" step="0.01" class="form-control form-control-sm text-end" [(ngModel)]="p.WHCashRate" (ngModelChange)="p._dirty = true" /></td>
                      <td><input type="number" step="0.01" class="form-control form-control-sm text-end" [(ngModel)]="p.WHCreditRate" (ngModelChange)="p._dirty = true" /></td>
                      <td><input type="number" step="0.01" class="form-control form-control-sm text-end" [(ngModel)]="p.RLCashRate" (ngModelChange)="p._dirty = true" /></td>
                      <td><input type="number" step="0.01" class="form-control form-control-sm text-end" [(ngModel)]="p.RLCreditRate" (ngModelChange)="p._dirty = true" /></td>
                      <td><input type="number" step="0.01" class="form-control form-control-sm text-end" [(ngModel)]="p.MRP" (ngModelChange)="p._dirty = true" /></td>
                    </tr>
                    <tr *ngIf="filteredProds.length === 0">
                      <td colspan="6" class="text-center text-muted py-4">No products found for the selected company.</td>
                    </tr>
                  </tbody>
                </table>
              </div>
              <div class="px-3 py-2 small text-muted bg-light border-top">
                Showing up to 250 of {{ filteredProds.length }} products. Modified rows highlight in yellow; click <strong>Save</strong> to update.
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .pl-split { display: grid; grid-template-columns: 230px 1fr; min-height: 60vh; }
    .pl-left { border-right: 1px solid #cbd5e1; display: flex; flex-direction: column; background: #ffffff; }
    .pl-mfg-list { max-height: 64vh; overflow-y: auto; }
    .pl-mfg-item {
      padding: 6px 12px; font-size: 0.78rem; font-weight: 600; color: #1e293b;
      cursor: pointer; border-bottom: 1px solid #f1f5f9;
      white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
      &:hover { background: #e0f2fe; }
      &.active { background: #1d8fe1; color: #ffffff; }
    }
    .pl-right { min-width: 0; }
    @media (max-width: 768px) {
      .pl-split { grid-template-columns: 1fr; }
      .pl-mfg-list { max-height: 180px; }
    }
  `]
})
export class PriceListComponent implements OnInit {
  mfgs: any[] = [];
  prods: any[] = [];
  selectedMfgId: number | null = null;
  mfgSearch = '';
  prodSearch = '';
  loading = false;
  saving = false;
  error = '';
  success = '';

  constructor(private svc: ExtraMastersService, private cat: ProductCatalogService) {}
  ngOnInit(): void {
    this.cat.getMfgAll().subscribe({ next: r => this.mfgs = r.data || [] });
    this.load();
  }
  selectMfg(id: number | null): void { this.selectedMfgId = id; this.load(); }
  load(): void {
    this.loading = true;
    this.svc.getPriceList(this.selectedMfgId).subscribe({
      next: r => {
        this.prods = (r.data || []).map((p: any) => ({
          ...p,
          WHCashRate: Number(p.WHCashRate || 0), WHCreditRate: Number(p.WHCreditRate || 0),
          RLCashRate: Number(p.RLCashRate || 0), RLCreditRate: Number(p.RLCreditRate || 0),
          MRP: Number(p.MRP || 0), _dirty: false
        }));
        this.loading = false;
      },
      error: () => this.loading = false
    });
  }
  get filteredMfgs(): any[] {
    const q = this.mfgSearch.trim().toLowerCase();
    return q ? this.mfgs.filter(m => String(m.MfgName || '').toLowerCase().includes(q) || String(m.MfgCode || '').toLowerCase().includes(q)) : this.mfgs;
  }
  get filteredProds(): any[] {
    const q = this.prodSearch.trim().toLowerCase();
    return q ? this.prods.filter(p => String(p.ProductName || '').toLowerCase().includes(q) || String(p.HSNCode || '').toLowerCase().includes(q)) : this.prods;
  }
  get dirtyCount(): number { return this.prods.filter(p => p._dirty).length; }
  save(): void {
    const dirty = this.prods.filter(p => p._dirty);
    if (dirty.length === 0) return;
    this.saving = true; this.error = '';
    this.svc.bulkUpdatePriceList(dirty).subscribe({
      next: r => { this.success = r.message || 'Price list updated!'; this.saving = false; this.load(); setTimeout(() => this.success = '', 3500); },
      error: e => { this.error = e.error?.message || 'Save failed'; this.saving = false; }
    });
  }
}
