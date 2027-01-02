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
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-sales-quotation',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Sales Quotations"
        [rows]="quotations"
        [columns]="gridColumns"
        idKey="QuotationID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Open"
        statusInactiveLabel="Closed"
        noticeTitle="Customer Quotation Workflow"
        noticeText="Quotations prepare price offers with full GST, Discount, and Charge calculations. Zero stock or accounting ledger impact until converted to a Sales Order / Invoice."
        (addNew)="startNew()"
        (editRow)="viewQuotation($event)"
        (deleteRow)="deleteQuotation($event.QuotationID)"
        (rowSelect)="selectedRowId = $event.QuotationID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Sales Quotation"
        badgeLabel="Customer Quotation"
        side="sales"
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
export class SalesQuotationComponent implements OnInit {
  quotations: any[] = [];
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

  header: any = emptyErpHeader({ Status: 'Open' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'QuotationNo', label: 'Quotation No', width: '135px' },
    { key: 'QuotationDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'CustomerName', label: 'Customer', width: '215px' },
    { key: 'ItemCount', label: 'Items', width: '65px' },
    { key: 'TotalFreeQty', label: 'Free Qty', width: '80px' },
    { key: 'SubTotal', label: 'Taxable (₹)', type: 'currency', width: '115px' },
    { key: 'TaxAmount', label: 'GST (₹)', type: 'currency', width: '100px' },
    { key: 'NetAmount', label: 'Quote Amt (₹)', type: 'currency', width: '125px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'badge', width: '90px' }
  ];

  constructor(
    private salesCycle: SalesCycleService,
    private accountService: AccountInfoService,
    private productService: ProductsService,
    private unitService: UnitService,
    private taxService: TaxRateService
  ) {}

  ngOnInit(): void {
    this.loadQuotations();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.productService.getAll().subscribe({ next: (r) => this.products = Array.isArray(r) ? r : [] });
    this.unitService.getAll().subscribe({ next: (r) => this.units = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });
    this.salesCycle.getGodowns().subscribe({ next: (r) => this.godowns = r.data || [] });
  }

  loadQuotations(): void {
    this.loading = true;
    this.salesCycle.getQuotations().subscribe({
      next: (r) => { this.quotations = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load sales quotations'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.editingId = null;
    this.header = emptyErpHeader({ Status: 'Open' });
    this.items = [emptyErpLine(this.godowns[0]?.GodownName || 'Main Godown')];
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.salesCycle.getNextQuotationNo().subscribe({ next: (r) => this.header.DocNo = r.data?.QuotationNo || '' });
  }

  viewQuotation(row: any): void {
    this.loading = true;
    this.salesCycle.getQuotationById(row.QuotationID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.QuotationID);
        this.header = mapHeaderFromApi(d, 'QuotationNo', 'QuotationDate', 'CustomerAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'QuotedQty'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load quotation'; this.loading = false; }
    });
  }

  closeForm(): void { this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Customer Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'QuotationNo', 'QuotationDate', 'CustomerAccountID', 'QuotedQty');
    payload.ValidUntil = this.header.DueDate || null;
    (this.editingId ? this.salesCycle.updateQuotation(this.editingId, payload) : this.salesCycle.createQuotation(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Sales quotation created!';
        this.loading = false;
        this.closeForm();
        this.loadQuotations();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving quotation'; this.loading = false; }
    });
  }

  deleteQuotation(id: number): void {
    if (!confirm('Delete this Sales Quotation?')) return;
    this.salesCycle.deleteQuotation(id).subscribe({
      next: () => { this.success = 'Sales quotation deleted'; this.loadQuotations(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting quotation'; }
    });
  }
}
