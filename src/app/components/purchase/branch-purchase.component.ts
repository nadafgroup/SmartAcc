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
import { PendingRefModalComponent } from '../../shared/pending-ref-modal/pending-ref-modal.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-branch-purchase',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, DssGridComponent, ErpTradeFormComponent, PendingRefModalComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Branch Purchase (Transfer In)"
        [rows]="purchases"
        [columns]="gridColumns"
        idKey="BranchPurchaseID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Received"
        statusInactiveLabel="Pending"
        noticeTitle="Inter-Branch Transfer Receipt"
        noticeText="Click Branch Sale No. inside the voucher to fetch pending dispatched items from Branch Sales (with Batch, Expiry & Free Qty). Receiving updates stock and marks the Branch Sale as Received."
        (addNew)="startNew()"
        (editRow)="viewPurchase($event)"
        (deleteRow)="deletePurchase($event.BranchPurchaseID)"
        (rowSelect)="selectedRowId = $event.BranchPurchaseID">
      </app-dss-grid>

      <div *ngIf="showForm" class="branch-bar">
        <div class="bb-item">
          <label><i class="bi bi-building-down"></i> From Branch</label>
          <select [(ngModel)]="fromBranchId" (ngModelChange)="onFromBranchChange($event)" [disabled]="viewOnly">
            <option [ngValue]="null">-- Any / Select Source Branch --</option>
            <option *ngFor="let b of branches" [ngValue]="b.BranchID" [disabled]="b.BranchID === toBranchId">
              {{ b.Name }}{{ b.BranchID === toBranchId ? ' (Same as To Branch)' : '' }}
            </option>
          </select>
        </div>
        <i class="bi bi-arrow-right text-primary fw-bold"></i>
        <div class="bb-item">
          <label><i class="bi bi-geo-alt"></i> To Branch</label>
          <select [(ngModel)]="toBranchId" (ngModelChange)="onToBranchChange($event)" [disabled]="viewOnly">
            <option *ngFor="let b of branches" [ngValue]="b.BranchID">{{ b.Name }}</option>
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
          <a routerLink="/branches">Add another branch in Branch Master</a> to receive transfers.
        </span>
        <span *ngIf="branches.length >= 2 || viewOnly" class="bb-hint">
          {{ gstMode === 'same' ? 'Stock transfer only (0% GST). Click Branch Sale No. to pull dispatches.' : 'Taxable inter-branch receipt (' + header.PartyType + ' GST). Click Branch Sale No. to pull dispatches.' }}
        </span>
      </div>

      <app-erp-trade-form *ngIf="showForm"
        title="Branch Purchase"
        badgeLabel="Inter-Branch Receipt"
        side="purchase"
        docKind="receipt"
        [showOrderRef]="true"
        [showSecondRef]="false"
        orderRefLabel="Branch Sale No."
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
        (orderRefClick)="openPendingModal()"
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>

    <!-- Pending Branch Sales Picker (2-Pane Master Theme) -->
    <app-pending-ref-modal
      [open]="showRefModal"
      mode="2pane"
      title="Pending Branch Sales"
      partyLabel="From Branch"
      docLabel="Branch Sale"
      docNoLabel="Transfer No."
      [showBatch]="true"
      partyIdKey="FromBranchID"
      partyNameKey="FromBranchName"
      docIdKey="BranchSaleID"
      docNoKey="SaleNo"
      docDateKey="SaleDate"
      itemIdKey="BranchSaleItemID"
      [loading]="loadingRef"
      [items]="refItems"
      (closeClick)="showRefModal = false"
      (confirmClick)="applyRefItems($event)">
    </app-pending-ref-modal>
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
export class BranchPurchaseComponent implements OnInit {
  purchases: any[] = [];
  branches: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];
  refItems: any[] = [];

  fromBranchId: number | null = null;
  toBranchId: number | null = null;
  gstMode: 'same' | 'different' = 'same';
  selectedRowId: number | null = null;
  showForm = false;
  showRefModal = false;
  loadingRef = false;
  viewOnly = false;
  editingId: number | null = null;
  loading = false;
  error = '';
  success = '';

  header: any = emptyErpHeader({ Status: 'Received' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'PurchaseNo', label: 'Receipt No', width: '135px' },
    { key: 'PurchaseDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'FromBranchName', label: 'From Branch', width: '130px' },
    { key: 'ToBranchName', label: 'To Branch', width: '130px' },
    { key: 'RefBranchSaleNo', label: 'Ref Transfer', width: '125px' },
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'NetAmount', label: 'Value (₹)', type: 'currency', width: '120px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'status', width: '90px' }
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
    this.loadPurchases();
    this.loadBranches();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.salesCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });
  }

  loadBranches(autoSelect = false): void {
    this.branchService.getAll().subscribe({
      next: (r: any) => {
        const list = r?.data || r || [];
        this.branches = list.map((b: any) => ({ ...b, BranchID: Number(b.BranchID) }));
        if (autoSelect) {
          const ctx = this.workspaceCtx.getContext();
          const ctxBranchId = ctx?.branchId != null ? Number(ctx.branchId) : null;
          this.toBranchId = this.branches.some(b => b.BranchID === ctxBranchId)
            ? ctxBranchId
            : (this.branches[0]?.BranchID ?? null);
          this.fromBranchId = null;
        }
      }
    });
  }

  onFromBranchChange(branchId: number | null): void {
    this.fromBranchId = branchId != null ? Number(branchId) : null;
    const branch = this.branches.find(b => b.BranchID === this.fromBranchId) || null;
    this.header.Location = branch ? (branch.Place || branch.Name || '') : '';
    if (branch?.GSTIN) this.header.GSTNo = branch.GSTIN;
    this.syncPartyTypeFromBranches();
  }

  onToBranchChange(branchId: number | null): void {
    this.toBranchId = branchId != null ? Number(branchId) : null;
    if (this.toBranchId != null && this.fromBranchId === this.toBranchId) {
      this.fromBranchId = null;
      this.header.Location = '';
    }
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

  loadPurchases(): void {
    this.loading = true;
    this.branchTrade.getPurchases().subscribe({
      next: (r) => { this.purchases = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load branch purchases'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.editingId = null;
    this.gstMode = 'same';
    this.header = emptyErpHeader({ Status: 'Received', PaymentMode: 'Transfer', TaxType: 'Exempt' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.setGstMode('same');
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.loadBranches(true);
    this.branchTrade.getNextPurchaseNo().subscribe({ next: (r) => this.header.DocNo = r.data?.PurchaseNo || '' });
  }

  openPendingModal(): void {
    this.showRefModal = true;
    this.loadingRef = true;
    this.branchTrade.getPendingSaleItems(this.fromBranchId || undefined).subscribe({
      next: (r) => { this.refItems = (r.data || []).map((x: any) => ({ ...x, _selected: false })); this.loadingRef = false; },
      error: () => { this.refItems = []; this.loadingRef = false; }
    });
  }

  applyRefItems(picked: any[]): void {
    if (!picked || picked.length === 0) { this.showRefModal = false; return; }
    const first = picked[0];
    this.fromBranchId = first.FromBranchID != null ? Number(first.FromBranchID) : null;
    if (first.ToBranchID != null) this.toBranchId = Number(first.ToBranchID);
    const srcBranch = this.branches.find(b => b.BranchID === this.fromBranchId);
    this.header.Location = first.Location || srcBranch?.Place || srcBranch?.Name || '';
    if (first.PartyAccountID) this.header.PartyAccountID = first.PartyAccountID;
    this.header.RefOrderID = first.BranchSaleID;
    this.header.RefOrderNo = Array.from(new Set(picked.map(p => p.SaleNo))).join(', ');
    const isLocal = this.header.PartyType !== 'Interstate';

    this.items = picked.map(p => ({
      ...emptyErpLine(p.GodownName || this.godowns[0]?.GodownName || 'Main Godown'),
      ProductID: p.ProductID, UnitID: p.UnitID || '',
      SourcePOID: p.BranchSaleID, SourcePOItemID: p.BranchSaleItemID, RefLabel: p.SaleNo,
      Cases: Number(p.Cases || 0),
      MRP: Number(p.MRP || 0),
      BatchNo: p.BatchNo || '',
      MfgDate: p.MfgDate ? String(p.MfgDate).slice(0, 10) : '',
      ExpiryDate: p.ExpiryDate ? String(p.ExpiryDate).slice(0, 10) : '',
      Qty: Number(p.PendingQty), FreeQty: Number(p.FreeQty || 0), Rate: Number(p.Rate || 0),
      DiscPer: 'Pct', DiscRate: Number(p.DiscountPercent || 0),
      TaxPercent: Number(p.TaxPercent || 0),
      SGSTPercent: isLocal ? Number(p.TaxPercent || 0) / 2 : 0,
      CGSTPercent: isLocal ? Number(p.TaxPercent || 0) / 2 : 0,
      IGSTPercent: isLocal ? 0 : Number(p.TaxPercent || 0)
    }));
    const hasTax = picked.some(p => Number(p.TaxPercent || 0) > 0);
    this.gstMode = hasTax ? 'different' : 'same';
    this.header.TaxType = hasTax ? 'GST' : 'Exempt';
    this.syncPartyTypeFromBranches();
    this.showRefModal = false;
  }

  viewPurchase(row: any): void {
    this.loading = true;
    this.branchTrade.getPurchaseById(row.BranchPurchaseID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.BranchPurchaseID);
        this.fromBranchId = d.FromBranchID != null ? Number(d.FromBranchID) : null;
        this.toBranchId = d.ToBranchID != null ? Number(d.ToBranchID) : null;
        this.gstMode = (d.TaxType === 'Exempt' || Number(d.TaxAmount || 0) === 0) ? 'same' : 'different';
        this.header = mapHeaderFromApi(d, 'PurchaseNo', 'PurchaseDate', 'PartyAccountID');
        this.header.RefOrderNo = d.RefBranchSaleNo || '';
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'Quantity'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load branch purchase'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (this.fromBranchId && this.toBranchId && this.fromBranchId === this.toBranchId) {
      this.error = 'From Branch and To Branch cannot be the same.';
      return;
    }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'PurchaseNo', 'PurchaseDate', 'PartyAccountID', 'Quantity');
    payload.FromBranchID = this.fromBranchId;
    payload.ToBranchID = this.toBranchId;
    payload.RefBranchSaleID = this.header.RefOrderID || null;
    payload.RefBranchSaleNo = this.header.RefOrderNo || '';
    payload.PartyAccountID = this.header.PartyAccountID || null;
    if (this.gstMode === 'same') {
      payload.TaxType = 'Exempt';
      payload.items = payload.items.map((it: any) => ({ ...it, TaxPercent: 0, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0, CessPercent: 0 }));
      payload.charges = (payload.charges || []).map((c: any) => ({ ...c, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0 }));
    } else {
      payload.TaxType = 'GST';
    }
    payload.items = payload.items.map((it: any, idx: number) => ({
      ...it,
      SourceBranchSaleID: this.items[idx]?.SourcePOID || null,
      SourceBranchSaleItemID: this.items[idx]?.SourcePOItemID || null
    }));

    (this.editingId ? this.branchTrade.updatePurchase(this.editingId, payload) : this.branchTrade.createPurchase(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Branch purchase received!';
        this.loading = false;
        this.closeForm();
        this.loadPurchases();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving branch purchase'; this.loading = false; }
    });
  }

  deletePurchase(id: number): void {
    if (!confirm('Delete this Branch Purchase? Stock and linked Branch Sale status will be reversed.')) return;
    this.branchTrade.deletePurchase(id).subscribe({
      next: () => { this.success = 'Branch purchase deleted & references reversed'; this.loadPurchases(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting branch purchase'; }
    });
  }
}
