import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { SalesCycleService } from '../../services/sales-cycle.service';
import { AccountInfoService } from '../../services/account-info.service';
import { ProductsService } from '../../services/products.service';
import { UnitService } from '../../services/unit.service';
import { TaxRateService } from '../../services/tax-rate.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { ErpTradeFormComponent, ErpLineItem, ErpChargeRow } from '../../shared/erp-trade-form/erp-trade-form.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-sales-return',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Sales Returns (Credit Notes)"
        [rows]="returns"
        [columns]="gridColumns"
        idKey="ReturnID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        noticeTitle="Stock Restoration, Batch & Credit Note Posting"
        noticeText="Click Invoice Ref inside the voucher to load items (with Batch & Expiry) from a Sales Invoice. Saving restores stock & batch qty and posts a balanced Credit Note."
        (addNew)="startNew()"
        (editRow)="viewReturn($event)"
        (deleteRow)="deleteReturn($event.ReturnID)"
        (rowSelect)="selectedRowId = $event.ReturnID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Sales Return (Credit Note)"
        badgeLabel="Credit Note"
        side="sales"
        docKind="return"
        [showOrderRef]="false"
        [showSecondRef]="true"
        secondRefLabel="Invoice Ref."
        [showReturnReason]="true"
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
        (secondRefClick)="showInvModal=true"
        (newClick)="startNew()"
        (saveClick)="onSubmit()"
        (undoClick)="startNew()"
        (printClick)="onPrint()"
        (closeClick)="closeForm()">
      </app-erp-trade-form>
    </div>

    <!-- Fetch From Sales Invoice Modal -->
    <div class="ref-backdrop" *ngIf="showInvModal" (click)="showInvModal=false">
      <div class="ref-modal" (click)="$event.stopPropagation()">
        <div class="ref-header">
          <h5 class="mb-0"><i class="bi bi-receipt"></i> Select Sales Invoice to Return</h5>
          <button type="button" class="btn-close" (click)="showInvModal=false"></button>
        </div>
        <div class="ref-body">
          <table class="table-modern">
            <thead><tr><th>Invoice No</th><th>Date</th><th>Customer</th><th class="text-end">Amount (₹)</th><th></th></tr></thead>
            <tbody>
              <tr *ngFor="let inv of invoices">
                <td><strong>{{ inv.InvoiceNo }}</strong></td>
                <td>{{ inv.InvoiceDate }}</td>
                <td>{{ inv.CustomerName }}</td>
                <td class="text-end">₹{{ inv.NetAmount | number:'1.2-2' }}</td>
                <td class="text-end"><button type="button" class="btn btn-sm" style="background:#0d9488;color:#fff;" (click)="fetchInvoice(inv.SaleID)">Select</button></td>
              </tr>
              <tr *ngIf="invoices.length === 0"><td colspan="5" class="text-center py-4 text-muted">No sales invoices found.</td></tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .ref-backdrop { position: fixed; inset: 0; background: rgba(15,23,42,0.55); z-index: 1055; display: flex; align-items: center; justify-content: center; padding: 20px; }
    .ref-modal { width: 100%; max-width: 780px; max-height: 75vh; background: #fff; border-radius: 12px; display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 24px 60px rgba(0,0,0,0.28); }
    .ref-header { padding: 14px 20px; background: #f8fafc; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
    .ref-body { padding: 14px 20px; overflow-y: auto; flex: 1; }
  `]
})
export class SalesReturnComponent implements OnInit {
  returns: any[] = [];
  invoices: any[] = [];
  accounts: any[] = [];
  products: any[] = [];
  units: any[] = [];
  taxRates: any[] = [];
  godowns: any[] = [];

  selectedRowId: number | null = null;
  currentDocId: number | null = null;
  showForm = false;
  showInvModal = false;
  viewOnly = false;
  editingId: number | null = null;
  loading = false;
  error = '';
  success = '';
  returnUrl: string | null = null;

  header: any = emptyErpHeader({ Reason: 'Damaged / Defective' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'ReturnNo', label: 'Return No', width: '130px' },
    { key: 'ReturnDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'CustomerName', label: 'Customer', width: '205px' },
    { key: 'SourceInvoiceNo', label: 'Ref Invoice', width: '125px' },
    { key: 'Reason', label: 'Reason', width: '155px' },
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'TaxAmount', label: 'GST (₹)', type: 'currency', width: '100px' },
    { key: 'NetAmount', label: 'CN Amt (₹)', type: 'currency', width: '120px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'status', width: '85px' }
  ];

  constructor(
    private salesCycle: SalesCycleService,
    private accountService: AccountInfoService,
    private productService: ProductsService,
    private unitService: UnitService,
    private taxService: TaxRateService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadReturns();
    this.salesCycle.getInvoices().subscribe({ next: (r) => this.invoices = r.data || [] });
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.salesCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });

    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const openId = Number(qp.get('openId'));
    if (openId > 0) this.viewReturn({ ReturnID: openId });
  }

  loadReturns(): void {
    this.loading = true;
    this.salesCycle.getReturns().subscribe({
      next: (r) => { this.returns = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load returns'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.editingId = null;
    this.currentDocId = null;
    this.header = emptyErpHeader({ Reason: 'Damaged / Defective' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.salesCycle.getNextReturnNo().subscribe({ next: (r) => { if (!this.header._billingManaged) this.header.DocNo = r.data?.ReturnNo || ''; } });
  }

  fetchInvoice(saleId: number): void {
    this.salesCycle.getInvoiceById(saleId).subscribe({
      next: (r) => {
        const d = r.data;
        this.header.PartyAccountID = d.CustomerAccountID;
        this.header.RefSecondID = d.SaleID;
        this.header.RefSecondNo = d.InvoiceNo;
        this.header.PartyType = d.PartyType || 'Local';
        this.items = (d.items || []).map((it: any) => ({
          ...mapLineFromApi(it, 'Quantity'),
          SourceSaleItemID: it.SaleItemID,
          RefLabel: d.InvoiceNo
        }));
        this.showInvModal = false;
      }
    });
  }

  viewReturn(row: any): void {
    this.loading = true;
    this.salesCycle.getReturnById(row.ReturnID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.ReturnID);
        this.currentDocId = d.ReturnID;
        this.header = mapHeaderFromApi(d, 'ReturnNo', 'ReturnDate', 'CustomerAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'ReturnQty'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load return'; this.loading = false; }
    });
  }

  closeForm(): void {
    if (this.returnUrl) { this.router.navigateByUrl(this.returnUrl); return; }
    this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null;
  }
  onPrint(): void {
    if (this.currentDocId) window.open(`/api/print/sales-return/${this.currentDocId}/pdf`, '_blank');
    else window.print();
  }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Customer Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'ReturnNo', 'ReturnDate', 'CustomerAccountID', 'ReturnQty');
    payload.SourceSaleID = this.header.RefSecondID || null;
    payload.SourceInvoiceNo = this.header.RefSecondNo || '';
    (this.editingId ? this.salesCycle.updateReturn(this.editingId, payload) : this.salesCycle.createReturn(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Sales return saved!';
        this.loading = false;
        this.closeForm();
        this.loadReturns();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving return'; this.loading = false; }
    });
  }

  deleteReturn(id: number): void {
    if (!confirm('Delete this Sales Return? Stock and linked Credit Note voucher will be reversed.')) return;
    this.salesCycle.deleteReturn(id).subscribe({
      next: () => { this.success = 'Return deleted & stock reversed'; this.loadReturns(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting return'; }
    });
  }
}
