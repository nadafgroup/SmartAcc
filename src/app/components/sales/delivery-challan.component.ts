import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { SalesCycleService } from '../../services/sales-cycle.service';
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
  selector: 'app-delivery-challan',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent, PendingRefModalComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Delivery Challans (DC)"
        [rows]="challans"
        [columns]="gridColumns"
        idKey="ChallanID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Pending"
        statusInactiveLabel="Completed"
        noticeTitle="SO Reference, Godown & FEFO Batch Dispatch"
        noticeText="Click Order No. inside the voucher to fetch pending Sales Order items. Select Batch (FEFO) on the right panel — stock & batch quantities decrease on dispatch."
        (addNew)="startNew()"
        (editRow)="viewChallan($event)"
        (deleteRow)="deleteChallan($event.ChallanID)"
        (rowSelect)="selectedRowId = $event.ChallanID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Delivery Challan (DC)"
        badgeLabel="Goods Dispatch Note"
        side="sales"
        docKind="receipt"
        [showOrderRef]="true"
        [showSecondRef]="false"
        orderRefLabel="Order No."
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
        (orderRefClick)="openPendingSOModal()"
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>

    <!-- Pending SO Picker Modal (3-Pane dssAgri.NET Style) -->
    <app-pending-ref-modal
      [open]="showSOModal"
      mode="3pane"
      title="Sales Order Pending List"
      partyLabel="Customer"
      docLabel="Order"
      docNoLabel="Order No."
      partyIdKey="CustomerAccountID"
      partyNameKey="CustomerName"
      docIdKey="SOID"
      docNoKey="SONo"
      docDateKey="SODate"
      itemIdKey="SOItemID"
      [loading]="loadingPending"
      [items]="pendingSOItems"
      (closeClick)="showSOModal = false"
      (confirmClick)="applySelectedSOItems($event)">
    </app-pending-ref-modal>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class DeliveryChallanComponent implements OnInit {
  challans: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];
  batches: any[] = [];
  pendingSOItems: any[] = [];

  selectedRowId: number | null = null;
  showForm = false;
  showSOModal = false;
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
    { key: 'ChallanNo', label: 'DC No', width: '130px' },
    { key: 'ChallanDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'CustomerName', label: 'Customer', width: '200px' },
    { key: 'RefSONo', label: 'Ref SO', width: '120px' },
    { key: 'VehicleNo', label: 'Vehicle', width: '115px' },
    { key: 'PendingInvoiceQty', label: 'Pending Bill', width: '105px' },
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'NetAmount', label: 'Value (₹)', type: 'currency', width: '120px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'badge', width: '100px' }
  ];

  constructor(
    private salesCycle: SalesCycleService,
    private accountService: AccountInfoService,
    private productService: ProductsService,
    private unitService: UnitService,
    private taxService: TaxRateService
  ) {}

  ngOnInit(): void {
    this.loadChallans();
    this.loadBatches();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.salesCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });
  }

  loadBatches(): void { this.salesCycle.getBatches().subscribe({ next: (r) => this.batches = r.data || [] }); }

  loadChallans(): void {
    this.loading = true;
    this.salesCycle.getChallans().subscribe({
      next: (r) => { this.challans = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load challans'; this.loading = false; }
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
    this.loadBatches();
    this.salesCycle.getNextChallanNo().subscribe({ next: (r) => { if (!this.header._billingManaged) this.header.DocNo = r.data?.ChallanNo || ''; } });
  }

  openPendingSOModal(): void {
    this.showSOModal = true;
    this.loadingPending = true;
    this.salesCycle.getPendingSOItems(this.header.PartyAccountID || undefined).subscribe({
      next: (r) => { this.pendingSOItems = (r.data || []).map((x: any) => ({ ...x, _selected: false })); this.loadingPending = false; },
      error: () => { this.pendingSOItems = []; this.loadingPending = false; }
    });
  }

  applySelectedSOItems(picked: any[]): void {
    if (!picked || picked.length === 0) { this.showSOModal = false; return; }
    const first = picked[0];
    this.header.PartyAccountID = first.CustomerAccountID;
    if (first.Location && !this.header.Location) this.header.Location = first.Location;
    this.header.RefOrderID = first.SOID;
    this.header.RefOrderNo = Array.from(new Set(picked.map(p => p.SONo))).join(', ');
    const isLocal = this.header.PartyType !== 'Interstate';
    this.items = picked.map(p => ({
      ...emptyErpLine(p.GodownName || this.godowns[0]?.GodownName || 'Main Godown'),
      ProductID: p.ProductID, UnitID: p.UnitID || '',
      SourceSOID: p.SOID, SourceSOItemID: p.SOItemID, RefLabel: p.SONo,
      Cases: Number(p.Cases || 0),
      MRP: Number(p.MRP || 0),
      Qty: Number(p.PendingQty), FreeQty: Number(p.FreeQty || 0), Rate: Number(p.Rate || 0),
      DiscPer: 'Pct', DiscRate: Number(p.DiscountPercent || 0),
      TaxPercent: Number(p.TaxPercent || 0),
      SGSTPercent: isLocal ? Number(p.TaxPercent || 0) / 2 : 0,
      CGSTPercent: isLocal ? Number(p.TaxPercent || 0) / 2 : 0,
      IGSTPercent: isLocal ? 0 : Number(p.TaxPercent || 0)
    }));
    this.showSOModal = false;
  }

  viewChallan(row: any): void {
    this.loading = true;
    this.salesCycle.getChallanById(row.ChallanID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.ChallanID);
        this.header = mapHeaderFromApi(d, 'ChallanNo', 'ChallanDate', 'CustomerAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'DeliveredQty'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load challan'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Customer Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'ChallanNo', 'ChallanDate', 'CustomerAccountID', 'DeliveredQty');
    payload.RefSOID = this.header.RefOrderID;
    payload.RefSONo = this.header.RefOrderNo;
    payload.VehicleNo = this.header.DCNo;
    payload.LRNo = this.header.BillNo;
    (this.editingId ? this.salesCycle.updateChallan(this.editingId, payload) : this.salesCycle.createChallan(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Delivery challan saved!';
        this.loading = false;
        this.closeForm();
        this.loadChallans();
        this.loadBatches();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving challan'; this.loading = false; }
    });
  }

  deleteChallan(id: number): void {
    if (!confirm('Delete this Delivery Challan? Stock, batch qty, and linked SO status will be reversed.')) return;
    this.salesCycle.deleteChallan(id).subscribe({
      next: () => { this.success = 'Challan deleted & stock restored'; this.loadChallans(); this.loadBatches(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting challan'; }
    });
  }
}
