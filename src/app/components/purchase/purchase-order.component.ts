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
  selector: 'app-purchase-order',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Purchase Orders (Trading)"
        [rows]="orders"
        [columns]="gridColumns"
        idKey="POID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Pending"
        statusInactiveLabel="Completed"
        noticeTitle="Trading Purchase Order Workflow"
        noticeText="Create Purchase Orders with 5-tab ERP detail (Product, Discount, GST/Tax, Other Charges, Account Posting). Pending items feed directly into Inward (GRN) and Purchase Invoice."
        (addNew)="startNew()"
        (editRow)="viewOrder($event)"
        (deleteRow)="deleteOrder($event.POID)"
        (rowSelect)="selectedRowId = $event.POID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Purchase Order"
        badgeLabel="Supplier Purchase Order"
        side="purchase"
        docKind="order"
        [showOrderRef]="false"
        [showSecondRef]="false"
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
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class PurchaseOrderComponent implements OnInit {
  orders: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];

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
    { key: 'PONo', label: 'PO No', width: '135px' },
    { key: 'PODate', label: 'PO Date', type: 'date', width: '105px' },
    { key: 'SupplierName', label: 'Supplier', width: '210px' },
    { key: 'ItemCount', label: 'Items', width: '65px' },
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'PendingQty', label: 'Pending Qty', width: '100px' },
    { key: 'SubTotal', label: 'Taxable (₹)', type: 'currency', width: '115px' },
    { key: 'TaxAmount', label: 'GST (₹)', type: 'currency', width: '100px' },
    { key: 'NetAmount', label: 'Order Amt (₹)', type: 'currency', width: '125px' },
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
    this.loadOrders();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.purchaseCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });
  }

  loadOrders(): void {
    this.loading = true;
    this.purchaseCycle.getPOs().subscribe({
      next: (r) => { this.orders = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load purchase orders'; this.loading = false; }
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
    this.purchaseCycle.getNextPONo().subscribe({ next: (r) => { if (!this.header._billingManaged) this.header.DocNo = r.data?.PONo || ''; } });
  }

  viewOrder(row: any): void {
    this.loading = true;
    this.purchaseCycle.getPOById(row.POID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.POID);
        this.header = mapHeaderFromApi(d, 'PONo', 'PODate', 'SupplierAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'OrderedQty'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load PO'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Supplier Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'PONo', 'PODate', 'SupplierAccountID', 'OrderedQty');
    (this.editingId ? this.purchaseCycle.updatePO(this.editingId, payload) : this.purchaseCycle.createPO(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Purchase order saved!';
        this.loading = false;
        this.closeForm();
        this.loadOrders();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving PO'; this.loading = false; }
    });
  }

  deleteOrder(id: number): void {
    if (!confirm('Delete this Purchase Order?')) return;
    this.purchaseCycle.deletePO(id).subscribe({
      next: () => { this.success = 'Purchase order deleted'; this.loadOrders(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting PO'; }
    });
  }
}
