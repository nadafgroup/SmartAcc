import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { PurchaseInvoiceService } from '../../services/purchase-invoice.service';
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
  selector: 'app-purchase-invoices',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Purchase Invoices (Trading)"
        [rows]="invoices"
        [columns]="gridColumns"
        idKey="PurchaseID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        noticeTitle="5-Tab ERP Purchase Invoice"
        noticeText="Click Order No. or Inward No. inside the voucher to fetch pending items (with Batch, Mfg & Expiry). Includes Discount Info, Taxable Info (SGST/CGST/IGST/Cess), Other Taxable Charges, and live Account Posting."
        (addNew)="startNew()"
        (editRow)="viewInvoice($event)"
        (deleteRow)="deleteInvoice($event.PurchaseID)"
        (rowSelect)="selectedRowId = $event.PurchaseID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Purchase Invoice"
        badgeLabel="Supplier Purchase"
        side="purchase"
        docKind="invoice"
        [showOrderRef]="true"
        [showSecondRef]="true"
        orderRefLabel="Order No."
        secondRefLabel="Inward No."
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
        (orderRefClick)="openRefModal('PO')"
        (secondRefClick)="openRefModal('Inward')"
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>

    <!-- Pending Reference Picker Modal -->
    <div class="ref-backdrop" *ngIf="showRefModal" (click)="showRefModal=false">
      <div class="ref-modal" (click)="$event.stopPropagation()">
        <div class="ref-header">
          <h5 class="mb-0">
            <i class="bi bi-cloud-download"></i> Select Pending {{ refModalType === 'PO' ? 'Purchase Order' : 'Inward / GRN' }} Items
          </h5>
          <button type="button" class="btn-close" (click)="showRefModal=false"></button>
        </div>
        <div class="ref-body">
          <div *ngIf="loadingRef" class="text-center py-4"><div class="spinner-modern"></div></div>
          <table class="table-modern" *ngIf="!loadingRef">
            <thead>
              <tr>
                <th style="width:40px"></th>
                <th>{{ refModalType === 'PO' ? 'PO No' : 'GRN No' }}</th>
                <th>Date</th>
                <th>Supplier</th>
                <th>Product</th>
                <th *ngIf="refModalType==='Inward'">Batch / Exp</th>
                <th class="text-end">Pending</th>
                <th class="text-end">Rate (₹)</th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let r of refItems" (click)="r._selected = !r._selected" style="cursor:pointer;">
                <td><input type="checkbox" class="form-check-input" [(ngModel)]="r._selected" (click)="$event.stopPropagation()" /></td>
                <td><strong>{{ refModalType === 'PO' ? r.PONo : r.InwardNo }}</strong></td>
                <td class="text-nowrap">{{ refModalType === 'PO' ? r.PODate : r.InwardDate }}</td>
                <td>{{ r.SupplierName }}</td>
                <td>{{ r.ProductCode }} - {{ r.ProductName }}</td>
                <td *ngIf="refModalType==='Inward'" class="small">{{ r.BatchNo || '-' }} {{ r.ExpiryDate ? '· ' + r.ExpiryDate : '' }}</td>
                <td class="text-end fw-bold text-primary">{{ r.PendingQty }}</td>
                <td class="text-end">₹{{ r.Rate | number:'1.2-2' }}</td>
              </tr>
              <tr *ngIf="refItems.length === 0">
                <td [attr.colspan]="refModalType==='Inward' ? 8 : 7" class="text-center py-4 text-muted">No pending {{ refModalType }} items found.</td>
              </tr>
            </tbody>
          </table>
        </div>
        <div class="ref-footer">
          <button type="button" class="btn btn-outline-secondary btn-sm" (click)="showRefModal=false">Cancel</button>
          <button type="button" class="btn btn-sm" style="background:#0d9488;color:#fff;" (click)="applyRefItems()">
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
export class PurchaseInvoicesComponent implements OnInit {
  invoices: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];

  selectedRowId: number | null = null;
  currentDocId: number | null = null;
  showForm = false;
  viewOnly = false;
  loading = false;
  error = '';
  success = '';
  returnUrl: string | null = null;

  showRefModal = false;
  refModalType: 'PO' | 'Inward' = 'Inward';
  refItems: any[] = [];
  loadingRef = false;

  header: any = emptyErpHeader({ RefType: 'Direct' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'InvoiceNo', label: 'Invoice No', width: '130px' },
    { key: 'InvoiceDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'SupplierName', label: 'Supplier', width: '195px' },
    { key: 'RefType', label: 'Ref', type: 'badge', width: '80px' },
    { key: 'RefNo', label: 'Ref No', width: '120px' },
    { key: 'SubTotal', label: 'Taxable (₹)', type: 'currency', width: '115px' },
    { key: 'TaxAmount', label: 'GST (₹)', type: 'currency', width: '100px' },
    { key: 'NetAmount', label: 'Net Amt (₹)', type: 'currency', width: '120px' },
    { key: 'Status', label: 'Status', type: 'status', width: '85px' }
  ];

  constructor(
    private purchaseService: PurchaseInvoiceService,
    private purchaseCycle: PurchaseCycleService,
    private accountService: AccountInfoService,
    private productService: ProductsService,
    private unitService: UnitService,
    private taxService: TaxRateService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadInvoices();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.purchaseCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });

    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const openId = Number(qp.get('openId'));
    if (openId > 0) this.viewInvoice({ PurchaseID: openId });
  }

  loadInvoices(): void {
    this.loading = true;
    this.purchaseService.getAll().subscribe({
      next: (r) => { this.invoices = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load invoices'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.currentDocId = null;
    this.header = emptyErpHeader({ RefType: 'Direct' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.purchaseService.getNextNo().subscribe({ next: (r) => this.header.DocNo = r.data?.InvoiceNo || '' });
  }

  openRefModal(type: 'PO' | 'Inward'): void {
    this.refModalType = type;
    this.showRefModal = true;
    this.loadingRef = true;
    const obs = type === 'PO'
      ? this.purchaseCycle.getPendingPOItems(this.header.PartyAccountID || undefined)
      : this.purchaseCycle.getPendingInwardItems(this.header.PartyAccountID || undefined);
    obs.subscribe({
      next: (r) => { this.refItems = (r.data || []).map((x: any) => ({ ...x, _selected: false })); this.loadingRef = false; },
      error: () => { this.refItems = []; this.loadingRef = false; }
    });
  }

  applyRefItems(): void {
    const picked = this.refItems.filter(r => r._selected);
    if (picked.length === 0) { this.showRefModal = false; return; }
    const first = picked[0];
    this.header.PartyAccountID = first.SupplierAccountID;
    this.header.RefType = this.refModalType;
    const refNo = Array.from(new Set(picked.map(r => this.refModalType === 'PO' ? r.PONo : r.InwardNo))).join(', ');
    if (this.refModalType === 'PO') { this.header.RefOrderID = first.POID; this.header.RefOrderNo = refNo; }
    else { this.header.RefSecondID = first.InwardID; this.header.RefSecondNo = refNo; }
    const isLocal = this.header.PartyType !== 'Interstate';

    this.items = picked.map(r => ({
      ...emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown'),
      ProductID: r.ProductID, UnitID: r.UnitID || '',
      SourcePOID: this.refModalType === 'PO' ? r.POID : (r.SourcePOID || null),
      SourcePOItemID: this.refModalType === 'PO' ? r.POItemID : (r.SourcePOItemID || null),
      SourceInwardID: this.refModalType === 'Inward' ? r.InwardID : null,
      SourceInwardItemID: this.refModalType === 'Inward' ? r.InwardItemID : null,
      RefLabel: this.refModalType === 'PO' ? r.PONo : r.InwardNo,
      BatchNo: r.BatchNo || '',
      MfgDate: r.MfgDate ? String(r.MfgDate).slice(0, 10) : '',
      ExpiryDate: r.ExpiryDate ? String(r.ExpiryDate).slice(0, 10) : '',
      Qty: Number(r.PendingQty), Rate: Number(r.Rate || 0),
      DiscPer: 'Pct', DiscRate: Number(r.DiscountPercent || 0),
      TaxPercent: Number(r.TaxPercent || 0),
      SGSTPercent: isLocal ? Number(r.TaxPercent || 0) / 2 : 0,
      CGSTPercent: isLocal ? Number(r.TaxPercent || 0) / 2 : 0,
      IGSTPercent: isLocal ? 0 : Number(r.TaxPercent || 0)
    }));
    this.showRefModal = false;
  }

  viewInvoice(row: any): void {
    this.loading = true;
    this.purchaseService.getById(row.PurchaseID).subscribe({
      next: (r) => {
        const d = r.data;
        this.viewOnly = true;
        this.currentDocId = d.PurchaseID;
        this.header = mapHeaderFromApi(d, 'InvoiceNo', 'InvoiceDate', 'SupplierAccountID');
        this.header.RefType = d.RefType || 'Direct';
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'Quantity'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load invoice'; this.loading = false; }
    });
  }

  closeForm(): void {
    if (this.returnUrl) { this.router.navigateByUrl(this.returnUrl); return; }
    this.showForm = false; this.viewOnly = false; this.selectedRowId = null;
  }
  onPrint(): void {
    if (this.currentDocId) window.open(`/api/print/purchase-invoice/${this.currentDocId}/pdf`, '_blank');
    else window.print();
  }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Supplier Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'InvoiceNo', 'InvoiceDate', 'SupplierAccountID', 'Quantity');
    payload.RefType = this.header.RefType || (this.header.RefSecondNo ? 'Inward' : (this.header.RefOrderNo ? 'PO' : 'Direct'));
    payload.RefID = this.header.RefSecondID || this.header.RefOrderID || null;
    payload.RefNo = this.header.RefSecondNo || this.header.RefOrderNo || '';
    this.purchaseService.create(payload).subscribe({
      next: (r) => {
        this.success = r.message || 'Purchase invoice saved!';
        this.loading = false;
        this.closeForm();
        this.loadInvoices();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving invoice'; this.loading = false; }
    });
  }

  deleteInvoice(id: number): void {
    if (!confirm('Delete this Purchase Invoice? Stock / PO / Inward references and linked voucher will be reversed.')) return;
    this.purchaseService.delete(id).subscribe({
      next: () => { this.success = 'Invoice deleted & references reversed'; this.loadInvoices(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting invoice'; }
    });
  }
}
