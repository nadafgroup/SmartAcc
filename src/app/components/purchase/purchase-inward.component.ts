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
import { PendingRefModalComponent } from '../../shared/pending-ref-modal/pending-ref-modal.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-purchase-inward',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent, PendingRefModalComponent],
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

    <!-- Pending PO Picker Modal (2-Pane dssAgri.NET Style) -->
    <app-pending-ref-modal
      [open]="showPOModal"
      mode="2pane"
      title="Pending Order"
      partyLabel="Supplier"
      docLabel="Order"
      docNoLabel="Order No."
      partyIdKey="SupplierAccountID"
      partyNameKey="SupplierName"
      docIdKey="POID"
      docNoKey="PONo"
      docDateKey="PODate"
      itemIdKey="POItemID"
      [loading]="loadingPending"
      [items]="pendingPOItems"
      (closeClick)="showPOModal = false"
      (confirmClick)="applySelectedPOItems($event)">
    </app-pending-ref-modal>
  `,
  styleUrls: ['../../styles/common.scss']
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
  editingId: number | null = null;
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
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'NetAmount', label: 'Value (₹)', type: 'currency', width: '120px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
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
    this.editingId = null;
    this.header = emptyErpHeader({ Status: 'Pending' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.purchaseCycle.getNextInwardNo().subscribe({ next: (r) => { if (!this.header._billingManaged) this.header.DocNo = r.data?.InwardNo || ''; } });
  }

  openPendingPOModal(): void {
    this.showPOModal = true;
    this.loadingPending = true;
    this.purchaseCycle.getPendingPOItems(this.header.PartyAccountID || undefined).subscribe({
      next: (r) => { this.pendingPOItems = (r.data || []).map((x: any) => ({ ...x, _selected: false })); this.loadingPending = false; },
      error: () => { this.pendingPOItems = []; this.loadingPending = false; }
    });
  }

  applySelectedPOItems(picked: any[]): void {
    if (!picked || picked.length === 0) { this.showPOModal = false; return; }
    const first = picked[0];
    this.header.PartyAccountID = first.SupplierAccountID;
    if (first.Location && !this.header.Location) this.header.Location = first.Location;
    this.header.RefOrderID = first.POID;
    this.header.RefOrderNo = Array.from(new Set(picked.map(p => p.PONo))).join(', ');
    const isLocal = this.header.PartyType !== 'Interstate';
    this.items = picked.map(p => ({
      ...emptyErpLine(p.GodownName || this.godowns[0]?.GodownName || 'Main Godown'),
      ProductID: p.ProductID, UnitID: p.UnitID || '',
      SourcePOID: p.POID, SourcePOItemID: p.POItemID, RefLabel: p.PONo,
      Cases: Number(p.Cases || 0),
      MRP: Number(p.MRP || 0),
      Qty: Number(p.PendingQty), FreeQty: Number(p.FreeQty || 0), Rate: Number(p.Rate || 0),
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
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.InwardID);
        this.header = mapHeaderFromApi(d, 'InwardNo', 'InwardDate', 'SupplierAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'ReceivedQty'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load inward'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null; }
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
    (this.editingId ? this.purchaseCycle.updateInward(this.editingId, payload) : this.purchaseCycle.createInward(payload)).subscribe({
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
