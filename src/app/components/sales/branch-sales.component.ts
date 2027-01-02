import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { BranchTradeService } from '../../services/branch-trade.service';
import { BranchService } from '../../services/branch.service';
import { SalesCycleService } from '../../services/sales-cycle.service';
import { AccountInfoService } from '../../services/account-info.service';
import { ProductsService } from '../../services/products.service';
import { UnitService } from '../../services/unit.service';
import { TaxRateService } from '../../services/tax-rate.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { ErpTradeFormComponent, ErpLineItem, ErpChargeRow } from '../../shared/erp-trade-form/erp-trade-form.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-branch-sales',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Branch Sales (Transfer Out)"
        [rows]="sales"
        [columns]="gridColumns"
        idKey="BranchSaleID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Pending"
        statusInactiveLabel="Received"
        noticeTitle="Inter-Branch Transfer Dispatch"
        noticeText="Branch Sales dispatches goods (including Batch, Expiry & Free Qty) out of the active branch to another branch. Once the receiving branch accepts it in Branch Purchase, status updates to Received."
        (addNew)="startNew()"
        (editRow)="viewSale($event)"
        (deleteRow)="deleteSale($event.BranchSaleID)"
        (rowSelect)="selectedRowId = $event.BranchSaleID">
      </app-dss-grid>

      <div *ngIf="showForm" class="branch-bar">
        <div class="bb-item">
          <label><i class="bi bi-geo-alt"></i> From Branch</label>
          <select [(ngModel)]="fromBranchId" (ngModelChange)="onFromBranchChange($event)" [disabled]="viewOnly">
            <option *ngFor="let b of branches" [ngValue]="b.BranchID">{{ b.Name }}</option>
          </select>
        </div>
        <i class="bi bi-arrow-right text-primary fw-bold"></i>
        <div class="bb-item">
          <label><i class="bi bi-building-up"></i> To Branch <span class="text-danger">*</span></label>
          <select [(ngModel)]="toBranchId" (ngModelChange)="onToBranchChange($event)" [disabled]="viewOnly">
            <option [ngValue]="null">-- Select Destination Branch --</option>
            <option *ngFor="let b of branches" [ngValue]="b.BranchID" [disabled]="b.BranchID === fromBranchId">
              {{ b.Name }}{{ b.BranchID === fromBranchId ? ' (Same as From Branch)' : '' }}
            </option>
          </select>
        </div>
        <div class="bb-item bb-gst">
          <label><i class="bi bi-receipt"></i> GST Mode</label>
          <div class="gst-toggle" role="group" aria-label="GST Mode">
            <button type="button" [class.active]="gstMode === 'same'" [disabled]="viewOnly" (click)="setGstMode('same')">
              Same GSTIN (No GST)
            </button>
            <button type="button" [class.active]="gstMode === 'different'" [disabled]="viewOnly" (click)="setGstMode('different')">
              Different GSTIN (GST)
            </button>
          </div>
        </div>
        <span *ngIf="branches.length < 2 && !viewOnly" class="bb-warn">
          <i class="bi bi-exclamation-triangle-fill"></i>
          Only {{ branches.length }} active branch found.
          <a routerLink="/branches">Add another branch in Branch Master</a> to transfer stock.
        </span>
        <span *ngIf="branches.length >= 2 || viewOnly" class="bb-hint">
          {{ gstMode === 'same' ? 'Stock transfer only (0% GST). Leave Account blank for no GL entry.' : 'Taxable inter-branch supply (' + header.PartyType + ' GST). Select Branch Ledger in Account.' }}
        </span>
      </div>

      <app-erp-trade-form *ngIf="showForm"
        title="Branch Sales"
        badgeLabel="Inter-Branch Dispatch"
        side="sales"
        docKind="receipt"
        [showOrderRef]="false"
        [showSecondRef]="false"
        [useBatchPicker]="true"
        [viewOnly]="viewOnly"
        [saving]="loading"
        [header]="header"
        [items]="items"
        [charges]="charges"
        [accounts]="accounts"
        [products]="products"
        [units]="units"
        [taxRates]="taxRates"
        [godowns]="godowns"
        [batches]="batches"
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .branch-bar {
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 10px 16px;
      padding: 9px 14px;
      margin-bottom: 8px;
      background: #f0f9ff;
      border: 1px solid #bae6fd;
      border-top: 2px solid #1d8fe1;
      border-radius: 6px;
      font-size: 0.78rem;
    }
    .bb-item {
      display: inline-flex;
      align-items: center;
      gap: 7px;
      label { margin: 0; font-weight: 700; color: #0f2447; white-space: nowrap; }
      select {
        height: 30px;
        min-width: 170px;
        padding: 2px 8px;
        border: 1px solid #cbd5e1;
        border-radius: 4px;
        background: #ffffff;
        font-size: 0.78rem;
        font-weight: 600;
      }
    }
    .bb-hint { margin-left: auto; font-size: 0.72rem; color: #475569; }
    .gst-toggle {
      display: inline-flex;
      border: 1px solid #1d8fe1;
      border-radius: 4px;
      overflow: hidden;
      background: #ffffff;
      button {
        border: 0;
        background: transparent;
        color: #0f2447;
        font-size: 0.72rem;
        font-weight: 700;
        padding: 5px 10px;
        cursor: pointer;
        white-space: nowrap;
        transition: background 0.15s, color 0.15s;
        &.active {
          background: #1d8fe1;
          color: #ffffff;
        }
        &:disabled { opacity: 0.75; cursor: not-allowed; }
        & + button { border-left: 1px solid #bae6fd; }
      }
    }
    .bb-warn {
      margin-left: auto;
      font-size: 0.74rem;
      color: #9a3412;
      background: #ffedd5;
      border: 1px solid #fdba74;
      border-radius: 4px;
      padding: 4px 10px;
      display: inline-flex;
      align-items: center;
      gap: 6px;
      a { color: #1d4ed8; font-weight: 700; text-decoration: underline; }
    }
  `]
})
export class BranchSalesComponent implements OnInit {
  sales: any[] = [];
  branches: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];
  batches: any[] = [];

  fromBranchId: number | null = null;
  toBranchId: number | null = null;
  gstMode: 'same' | 'different' = 'same';
  selectedRowId: number | null = null;
  showForm = false;
  viewOnly = false;
  editingId: number | null = null;
  loading = false;
  error = '';
  success = '';

  header: any = emptyErpHeader({ Status: 'Pending' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'SaleNo', label: 'Transfer No', width: '135px' },
    { key: 'SaleDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'FromBranchName', label: 'From Branch', width: '130px' },
    { key: 'ToBranchName', label: 'To Branch', width: '130px' },
    { key: 'ItemCount', label: 'Items', width: '65px' },
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'PendingQty', label: 'Pending Qty', width: '95px' },
    { key: 'NetAmount', label: 'Value (₹)', type: 'currency', width: '120px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'badge', width: '95px' }
  ];

  constructor(
    private branchTrade: BranchTradeService,
    private branchService: BranchService,
    private salesCycle: SalesCycleService,
    private accountService: AccountInfoService,
    private productService: ProductsService,
    private unitService: UnitService,
    private taxService: TaxRateService,
    private workspaceCtx: WorkspaceContextService
  ) {}

  ngOnInit(): void {
    this.loadSales();
    this.loadBranches();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.salesCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });
    this.loadBatches();
  }

  loadBranches(autoSelect = false): void {
    this.branchService.getAll().subscribe({
      next: (r: any) => {
        const list = r?.data || r || [];
        this.branches = list.map((b: any) => ({ ...b, BranchID: Number(b.BranchID) }));
        if (autoSelect) {
          const ctx = this.workspaceCtx.getContext();
          const ctxBranchId = ctx?.branchId != null ? Number(ctx.branchId) : null;
          this.fromBranchId = this.branches.some(b => b.BranchID === ctxBranchId)
            ? ctxBranchId
            : (this.branches[0]?.BranchID ?? null);
          const other = this.branches.find(b => b.BranchID !== this.fromBranchId) || null;
          this.toBranchId = other ? other.BranchID : null;
          if (other) this.applyToBranchDetails(other);
        }
      }
    });
  }

  onFromBranchChange(branchId: number | null): void {
    this.fromBranchId = branchId != null ? Number(branchId) : null;
    if (this.fromBranchId != null && this.toBranchId === this.fromBranchId) {
      const other = this.branches.find(b => b.BranchID !== this.fromBranchId) || null;
      this.toBranchId = other ? other.BranchID : null;
      this.applyToBranchDetails(other);
    }
  }

  onToBranchChange(branchId: number | null): void {
    this.toBranchId = branchId != null ? Number(branchId) : null;
    const branch = this.branches.find(b => b.BranchID === this.toBranchId) || null;
    this.applyToBranchDetails(branch);
  }

  private applyToBranchDetails(branch: any | null): void {
    if (!branch) {
      this.header.Location = '';
      this.header.DeliveryAt = '';
      return;
    }
    this.header.Location = branch.Place || branch.Name || '';
    this.header.DeliveryAt = [branch.Name, branch.Address1, branch.Place].filter(Boolean).join(', ');
    if (branch.GSTIN) this.header.GSTNo = branch.GSTIN;
    this.syncPartyTypeFromBranches();
  }

  private syncPartyTypeFromBranches(): void {
    const fb = this.branches.find(b => b.BranchID === this.fromBranchId);
    const tb = this.branches.find(b => b.BranchID === this.toBranchId);
    if (!fb || !tb) return;

    const fg = (fb.GSTIN || '').trim().toUpperCase();
    const tg = (tb.GSTIN || '').trim().toUpperCase();
    if (fg && tg) {
      if (fg === tg) {
        this.header.PartyType = 'Local';
        if (this.gstMode !== 'same') this.setGstMode('same');
      } else {
        const sameStateCode = fg.slice(0, 2) === tg.slice(0, 2);
        this.header.PartyType = sameStateCode ? 'Local' : 'Interstate';
        if (this.gstMode === 'same') this.setGstMode('different');
        else this.applyLineTaxSplit();
      }
      return;
    }

    const fs = (fb.State || '').trim().toLowerCase();
    const ts = (tb.State || '').trim().toLowerCase();
    if (fs && ts && fs !== ts) {
      this.header.PartyType = 'Interstate';
      if (this.gstMode === 'same') this.setGstMode('different');
      else this.applyLineTaxSplit();
    } else if (fs && ts && fs === ts && this.gstMode === 'different') {
      this.header.PartyType = 'Local';
      this.applyLineTaxSplit();
    }
  }

  setGstMode(mode: 'same' | 'different'): void {
    this.gstMode = mode;
    if (mode === 'same') {
      this.header.TaxType = 'Exempt';
      for (const it of this.items as any[]) {
        const cur = Number(it.TaxPercent || (Number(it.SGSTPercent || 0) + Number(it.CGSTPercent || 0) + Number(it.IGSTPercent || 0)) || 0);
        if (cur > 0) it._savedTaxPct = cur;
        it.TaxPercent = 0; it.SGSTPercent = 0; it.CGSTPercent = 0; it.IGSTPercent = 0; it.CessPercent = 0;
      }
      for (const c of this.charges as any[]) {
        const cur = Number(c.SGSTPercent || 0) + Number(c.CGSTPercent || 0) + Number(c.IGSTPercent || 0);
        if (cur > 0) c._savedTaxPct = cur;
        c.SGSTPercent = 0; c.CGSTPercent = 0; c.IGSTPercent = 0;
      }
    } else {
      this.header.TaxType = 'GST';
      this.applyLineTaxSplit(true);
    }
  }

  private applyLineTaxSplit(restoreSaved = false): void {
    const isLocal = this.header.PartyType !== 'Interstate';
    for (const it of this.items as any[]) {
      let pct = Number(it.TaxPercent || (Number(it.SGSTPercent || 0) + Number(it.CGSTPercent || 0) + Number(it.IGSTPercent || 0)) || 0);
      if (restoreSaved && pct === 0) pct = Number(it._savedTaxPct || 18);
      it.TaxPercent = pct;
      it.SGSTPercent = isLocal ? Number((pct / 2).toFixed(2)) : 0;
      it.CGSTPercent = isLocal ? Number((pct / 2).toFixed(2)) : 0;
      it.IGSTPercent = isLocal ? 0 : pct;
    }
    for (const c of this.charges as any[]) {
      let pct = Number(c.SGSTPercent || 0) + Number(c.CGSTPercent || 0) + Number(c.IGSTPercent || 0);
      if (restoreSaved && pct === 0) pct = Number(c._savedTaxPct || 0);
      c.SGSTPercent = isLocal ? Number((pct / 2).toFixed(2)) : 0;
      c.CGSTPercent = isLocal ? Number((pct / 2).toFixed(2)) : 0;
      c.IGSTPercent = isLocal ? 0 : pct;
    }
  }

  loadBatches(): void { this.salesCycle.getBatches().subscribe({ next: (r) => this.batches = r.data || [] }); }

  loadSales(): void {
    this.loading = true;
    this.branchTrade.getSales().subscribe({
      next: (r) => { this.sales = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load branch sales'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.editingId = null;
    this.gstMode = 'same';
    this.header = emptyErpHeader({ Status: 'Pending', PaymentMode: 'Transfer', TaxType: 'Exempt' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.setGstMode('same');
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.loadBranches(true);
    this.loadBatches();
    this.branchTrade.getNextSaleNo().subscribe({ next: (r) => this.header.DocNo = r.data?.SaleNo || '' });
  }

  viewSale(row: any): void {
    this.loading = true;
    this.branchTrade.getSaleById(row.BranchSaleID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Received', 'Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.BranchSaleID);
        this.fromBranchId = d.FromBranchID != null ? Number(d.FromBranchID) : null;
        this.toBranchId = d.ToBranchID != null ? Number(d.ToBranchID) : null;
        this.gstMode = (d.TaxType === 'Exempt' || Number(d.TaxAmount || 0) === 0) ? 'same' : 'different';
        this.header = mapHeaderFromApi(d, 'SaleNo', 'SaleDate', 'PartyAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'Quantity'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load branch sale'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (!this.toBranchId) {
      this.error = this.branches.length < 2
        ? 'Please add a second branch in Branch Master before creating a Branch Sale.'
        : 'Please select a Destination (To Branch).';
      return;
    }
    if (this.fromBranchId && this.toBranchId && this.fromBranchId === this.toBranchId) {
      this.error = 'From Branch and To Branch cannot be the same.';
      return;
    }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'SaleNo', 'SaleDate', 'PartyAccountID', 'Quantity');
    payload.FromBranchID = this.fromBranchId;
    payload.ToBranchID = this.toBranchId;
    payload.PartyAccountID = this.header.PartyAccountID || null;
    if (this.gstMode === 'same') {
      payload.TaxType = 'Exempt';
      payload.items = payload.items.map((it: any) => ({ ...it, TaxPercent: 0, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0, CessPercent: 0 }));
      payload.charges = (payload.charges || []).map((c: any) => ({ ...c, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0 }));
    } else {
      payload.TaxType = 'GST';
    }
    (this.editingId ? this.branchTrade.updateSale(this.editingId, payload) : this.branchTrade.createSale(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Branch sale dispatched!';
        this.loading = false;
        this.closeForm();
        this.loadSales();
        this.loadBatches();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving branch sale'; this.loading = false; }
    });
  }

  deleteSale(id: number): void {
    if (!confirm('Delete this Branch Sale? Stock and batch qty will be restored.')) return;
    this.branchTrade.deleteSale(id).subscribe({
      next: () => { this.success = 'Branch sale deleted & stock restored'; this.loadSales(); this.loadBatches(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting branch sale'; }
    });
  }
}
