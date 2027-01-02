import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { SalesCycleService } from '../../services/sales-cycle.service';
import { AccountInfoService } from '../../services/account-info.service';
import { TaxRateService } from '../../services/tax-rate.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { ErpTradeFormComponent, ErpLineItem, ErpChargeRow } from '../../shared/erp-trade-form/erp-trade-form.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-other-sales',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Other Sales (Service / Asset Sale / Income Bills)"
        [rows]="bills"
        [columns]="gridColumns"
        idKey="OtherSaleID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        noticeTitle="Non-Trading Sales (Zero Stock Impact)"
        noticeText="Use this page for Service Income, Fixed Asset Disposal, Scrap Sales, Commission, Rent & other non-trading income. Posts directly to Ledger Accounts with full GST/Discount/Account Posting tabs."
        (addNew)="startNew()"
        (editRow)="viewBill($event)"
        (deleteRow)="deleteBill($event.OtherSaleID)"
        (rowSelect)="selectedRowId = $event.OtherSaleID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Other Sales (Service / Income Bill)"
        badgeLabel="Non-Trading Income"
        side="sales"
        docKind="other"
        [isNonTrading]="true"
        [showOrderRef]="false"
        [showSecondRef]="false"
        [showCategory]="true"
        [categoryOptions]="categories"
        [viewOnly]="viewOnly"
        [saving]="loading"
        [header]="header"
        [items]="items"
        [charges]="charges"
        [accounts]="accounts"
        [taxRates]="taxRates"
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
export class OtherSalesComponent implements OnInit {
  bills: any[] = [];
  accounts: any[] = [];
  taxRates: any[] = [];
  categories = ['Service', 'Asset Sale', 'Scrap', 'Commission', 'Rent', 'Other'];

  selectedRowId: number | null = null;
  currentDocId: number | null = null;
  showForm = false;
  viewOnly = false;
  editingId: number | null = null;
  loading = false;
  error = '';
  success = '';
  returnUrl: string | null = null;

  header: any = emptyErpHeader({ Category: 'Service' });
  items: ErpLineItem[] = [emptyErpLine()];
  charges: ErpChargeRow[] = [];

  gridColumns: DssGridColumn[] = [
    { key: 'BillNo', label: 'Bill No', width: '130px' },
    { key: 'BillDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'Category', label: 'Category', type: 'badge', width: '120px' },
    { key: 'CustomerName', label: 'Customer', width: '210px' },
    { key: 'TaxAmount', label: 'GST (₹)', type: 'currency', width: '100px' },
    { key: 'NetAmount', label: 'Net Amt (₹)', type: 'currency', width: '120px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'status', width: '85px' }
  ];

  constructor(
    private salesCycle: SalesCycleService,
    private accountService: AccountInfoService,
    private taxService: TaxRateService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadBills();
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.taxService.getAll().subscribe({ next: (r) => this.taxRates = r.data || [] });

    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const openId = Number(qp.get('openId'));
    if (openId > 0) this.viewBill({ OtherSaleID: openId });
  }

  loadBills(): void {
    this.loading = true;
    this.salesCycle.getOtherSales().subscribe({
      next: (r) => { this.bills = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load bills'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.editingId = null;
    this.currentDocId = null;
    this.header = emptyErpHeader({ Category: 'Service' });
    this.items = [emptyErpLine()];
    this.charges = [];
    this.error = '';
    this.showForm = true;
    this.salesCycle.getNextOtherBillNo().subscribe({ next: (r) => { if (!this.header._billingManaged) this.header.DocNo = r.data?.BillNo || ''; } });
  }

  viewBill(row: any): void {
    this.loading = true;
    this.salesCycle.getOtherSaleById(row.OtherSaleID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.OtherSaleID);
        this.currentDocId = d.OtherSaleID;
        this.header = mapHeaderFromApi(d, 'BillNo', 'BillDate', 'CustomerAccountID');
        this.items = (d.items || []).map((it: any) => mapLineFromApi(it, 'Quantity'));
        this.charges = mapChargesFromApi(d.charges || []);
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load bill'; this.loading = false; }
    });
  }

  closeForm(): void {
    if (this.returnUrl) { this.router.navigateByUrl(this.returnUrl); return; }
    this.showForm = false; this.viewOnly = false; this.editingId = null; this.selectedRowId = null;
  }
  onPrint(): void {
    if (this.currentDocId) window.open(`/api/print/other-sales/${this.currentDocId}/pdf`, '_blank');
    else window.print();
  }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Customer Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'BillNo', 'BillDate', 'CustomerAccountID', 'Quantity');
    (this.editingId ? this.salesCycle.updateOtherSale(this.editingId, payload) : this.salesCycle.createOtherSale(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Bill saved & voucher posted!';
        this.loading = false;
        this.closeForm();
        this.loadBills();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving bill'; this.loading = false; }
    });
  }

  deleteBill(id: number): void {
    if (!confirm('Delete this Other Sales bill and its linked voucher?')) return;
    this.salesCycle.deleteOtherSale(id).subscribe({
      next: () => { this.success = 'Bill deleted & voucher removed'; this.loadBills(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting bill'; }
    });
  }
}
