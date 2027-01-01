import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { PurchaseCycleService } from '../../services/purchase-cycle.service';
import { AccountInfoService } from '../../services/account-info.service';
import { ProductsService } from '../../services/products.service';
import { UnitService } from '../../services/unit.service';
import { TaxRateService } from '../../services/tax-rate.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { ErpTradeFormComponent, ErpLineItem, ErpChargeRow } from '../../shared/erp-trade-form/erp-trade-form.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-purchase-inward',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Purchase Inward / GRN"
        [rows]="inwards"
        [columns]="gridColumns"
        idKey="InwardID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Pending"
        statusInactiveLabel="Completed"
        noticeTitle="PO Reference, Godown, Batch & Expiry Receipt"
        noticeText="Click Order No. inside the voucher to fetch pending Purchase Order items. Enter Godown, Batch/Lot, Mfg & Expiry Dates on the right panel — stock updates immediately upon receipt."
        (addNew)="startNew()"
        (editRow)="viewInward($event)"
        (deleteRow)="deleteInward($event.InwardID)"
        (rowSelect)="selectedRowId = $event.InwardID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Purchase Inward (GRN)"
        badgeLabel="Goods Receipt Note"
        side="purchase"
        docKind="receipt"
        [showOrderRef]="true"
        [showSecondRef]="false"
        orderRefLabel="Order No."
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
        (orderRefClick)="openPendingPOModal()"
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>

    <!-- Pending PO Picker Modal -->
    <div class="ref-backdrop" *ngIf="showPOModal" (click)="showPOModal=false">
      <div class="ref-modal" (click)="$event.stopPropagation()">
        <div class="ref-header">
          <h5 class="mb-0"><i class="bi bi-cloud-download"></i> Select Pending Purchase Order Items</h5>
          <button type="button" class="btn-close" (click)="showPOModal=false"></button>
        </div>
        <div class="ref-body">
          <div *ngIf="loadingPending" class="text-center py-4"><div class="spinner-modern"></div></div>
          <table class="table-modern" *ngIf="!loadingPending">
            <thead>
              <tr><th style="width:40px"></th><th>PO No</th><th>Date</th><th>Supplier</th><th>Product</th><th class="text-end">Ordered</th><th class="text-end">Pending</th><th class="text-end">Rate (₹)</th></tr>
            </thead>
            <tbody>
              <tr *ngFor="let p of pendingPOItems" (click)="p._selected = !p._selected" style="cursor:pointer;">
                <td><input type="checkbox" class="form-check-input" [(ngModel)]="p._selected" (click)="$event.stopPropagation()" /></td>
                <td><strong>{{ p.PONo }}</strong></td>
                <td class="text-nowrap">{{ p.PODate }}</td>
                <td>{{ p.SupplierName }}</td>
                <td>{{ p.ProductCode }} - {{ p.ProductName }}</td>
                <td class="text-end">{{ p.OrderedQty }}</td>
                <td class="text-end fw-bold text-primary">{{ p.PendingQty }}</td>
                <td class="text-end">₹{{ p.Rate | number:'1.2-2' }}</td>
              </tr>
              <tr *ngIf="pendingPOItems.length === 0"><td colspan="8" class="text-center py-4 text-muted">No pending Purchase Order items found.</td></tr>
            </tbody>
          </table>
        </div>
        <div class="ref-footer">
          <button type="button" class="btn btn-outline-secondary btn-sm" (click)="showPOModal=false">Cancel</button>
          <button type="button" class="btn btn-sm" style="background:#0d9488;color:#fff;" (click)="applySelectedPOItems()">
            <i class="bi bi-check2-circle"></i> Fetch Selected Items
          </button>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .ref-backdrop { position: fixed; inset: 0; background: rgba(15,23,42,0.55); z-index: 1055; display: flex; align-items: center; justify-content: center; padding: 20px; }
    .ref-modal { width: 100%; max-width: 960px; max-height: 82vh; background: #fff; border-radius: 12px; display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 24px 60px rgba(0,0,0,0.28); }
    .ref-header { padding: 14px 20px; background: #f8fafc; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
    .ref-body { padding: 14px 20px; overflow-y: auto; flex: 1; }
    .ref-footer { padding: 12px 20px; background: #f8fafc; border-top: 1px solid #e2e8f0; display: flex; justify-content: flex-end; gap: 10px; }
  `]
})
export class PurchaseInwardComponent implements OnInit {
  inwards: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];
  pendingPOItems: any[] = [];

  selectedRowId: number | null = null;
  showForm = false;
  showPOModal = false;
  loadingPending = false;
  viewOnly = false;
  loading = false;
  error = '';
  success = '';

  header: any = emptyErpHeader({ Status: 'Pending' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'InwardNo', label: 'GRN No', width: '130px' },
    { key: 'InwardDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'SupplierName', label: 'Supplier', width: '200px' },
    { key: 'RefPONo', label: 'Ref PO', width: '120px' },
    { key: 'ChallanNo', label: 'Challan No', width: '105px' },
    { key: 'PendingInvoiceQty', label: 'Pending Bill', width: '105px' },
    { key: 'NetAmount', label: 'Value (₹)', type: 'currency', width: '120px' },
    { key: 'Status', label: 'Status', type: 'badge', width: '100px' }
  ];

  constructor(
    private purchaseCycle: PurchaseCycleService,
    private accountService: AccountInfoService,
    private productService: ProductsService,
    private unitService: UnitService,
    private taxService: TaxRateService
  ) {}

  ngOnInit(): void {
    this.loadInwards();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.purchaseCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });
  }

  loadInwards(): void {
    this.loading = true;
    this.purchaseCycle.getInwards().subscribe({
      next: (r) => { this.inwards = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load inwards'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.header = emptyErpHeader({ Status: 'Pending' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.purchaseCycle.getNextInwardNo().subscribe({ next: (r) => this.header.DocNo = r.data?.InwardNo || '' });
  }

  openPendingPOModal(): void {
    this.showPOModal = true;
    this.loadingPending = true;
    this.purchaseCycle.getPendingPOItems(this.header.PartyAccountID || undefined).subscribe({
      next: (r) => { this.pendingPOItems = (r.data || []).map((x: any) => ({ ...x, _selected: false })); this.loadingPending = false; },
      error: () => { this.pendingPOItems = []; this.loadingPending = false; }
    });
  }

  applySelectedPOItems(): void {
    const picked = this.pendingPOItems.filter(p => p._selected);
    if (picked.length === 0) { this.showPOModal = false; return; }
    const first = picked[0];
    this.header.PartyAccountID = first.SupplierAccountID;
    this.header.RefOrderID = first.POID;
    this.header.RefOrderNo = Array.from(new Set(picked.map(p => p.PONo))).join(', ');
    const isLocal = this.header.PartyType !== 'Interstate';
    this.items = picked.map(p => ({
      ...emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown'),
      ProductID: p.ProductID, UnitID: p.UnitID || '',
      SourcePOID: p.POID, SourcePOItemID: p.POItemID, RefLabel: p.PONo,
      Qty: Number(p.PendingQty), Rate: Number(p.Rate || 0),
      DiscPer: 'Pct', DiscRate: Number(p.DiscountPercent || 0),
      TaxPercent: Number(p.TaxPercent || 0),
      SGSTPercent: isLocal ? Number(p.TaxPercent || 0) / 2 : 0,
      CGSTPercent: isLocal ? Number(p.TaxPercent || 0) / 2 : 0,
      IGSTPercent: isLocal ? 0 : Number(p.TaxPercent || 0)
    }));
    this.showPOModal = false;
  }

  viewInward(row: any): void {
    this.loading = true;
    this.purchaseCycle.getInwardById(row.InwardID).subscribe({
      next: (r) => {
        const d = r.data;
        this.viewOnly = true;
        this.header = mapHeaderFromApi(d, 'InwardNo', 'InwardDate', 'SupplierAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'ReceivedQty'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load inward'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Supplier Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'InwardNo', 'InwardDate', 'SupplierAccountID', 'ReceivedQty');
    payload.RefPOID = this.header.RefOrderID;
    payload.RefPONo = this.header.RefOrderNo;
    payload.ChallanNo = this.header.BillNo;
    payload.ChallanDate = this.header.BillDate;
    payload.VehicleNo = this.header.DCNo;
    this.purchaseCycle.createInward(payload).subscribe({
      next: (r) => {
        this.success = r.message || 'Inward GRN saved!';
        this.loading = false;
        this.closeForm();
        this.loadInwards();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving inward'; this.loading = false; }
    });
  }

  deleteInward(id: number): void {
    if (!confirm('Delete this Inward GRN? Stock, batch qty, and linked PO status will be reversed.')) return;
    this.purchaseCycle.deleteInward(id).subscribe({
      next: () => { this.success = 'Inward deleted & reversed'; this.loadInwards(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting inward'; }
    });
  }
}
