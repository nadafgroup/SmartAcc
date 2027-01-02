import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { PurchaseCycleService } from '../../services/purchase-cycle.service';
import { AccountInfoService } from '../../services/account-info.service';
import { TaxRateService } from '../../services/tax-rate.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { ErpTradeFormComponent, ErpLineItem, ErpChargeRow } from '../../shared/erp-trade-form/erp-trade-form.component';
import { emptyErpHeader, emptyErpLine, mapHeaderFromApi, mapLineFromApi, mapChargesFromApi, buildErpPayload } from '../../shared/erp-trade-form/erp-helpers';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-other-purchase',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, ErpTradeFormComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Other Purchases (Service / Asset / Expense Bills)"
        [rows]="bills"
        [columns]="gridColumns"
        idKey="OtherPurchaseID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        noticeTitle="Non-Trading Bills (Zero Stock Impact)"
        noticeText="Use this page for Service Bills, Fixed Asset purchases, Rent, Electricity, Freight, Software & other non-trading expenses. Posts directly to Ledger Accounts with full GST/Discount/Account Posting tabs."
        (addNew)="startNew()"
        (editRow)="viewBill($event)"
        (deleteRow)="deleteBill($event.OtherPurchaseID)"
        (rowSelect)="selectedRowId = $event.OtherPurchaseID">
      </app-dss-grid>

      <app-erp-trade-form *ngIf="showForm"
        title="Other Purchase (Service / Asset Bill)"
        badgeLabel="Non-Trading Expense"
        side="purchase"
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
export class OtherPurchaseComponent implements OnInit {
  bills: any[] = [];
  accounts: any[] = [];
  taxRates: any[] = [];
  categories = ['Service', 'Fixed Asset', 'Expense', 'Utility', 'Maintenance', 'Other'];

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
    { key: 'BillNo', label: 'Ref No', width: '130px' },
    { key: 'BillDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'Category', label: 'Category', type: 'badge', width: '115px' },
    { key: 'SupplierName', label: 'Vendor / Supplier', width: '205px' },
    { key: 'SupplierBillNo', label: 'Vendor Bill #', width: '120px' },
    { key: 'TaxAmount', label: 'GST (₹)', type: 'currency', width: '100px' },
    { key: 'NetAmount', label: 'Net Amt (₹)', type: 'currency', width: '120px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'status', width: '85px' }
  ];

  constructor(
    private purchaseCycle: PurchaseCycleService,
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
    if (openId > 0) this.viewBill({ OtherPurchaseID: openId });
  }

  loadBills(): void {
    this.loading = true;
    this.purchaseCycle.getOtherPurchases().subscribe({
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
    this.purchaseCycle.getNextOtherBillNo().subscribe({ next: (r) => { if (!this.header._billingManaged) this.header.DocNo = r.data?.BillNo || ''; } });
  }

  viewBill(row: any): void {
    this.loading = true;
    this.purchaseCycle.getOtherPurchaseById(row.OtherPurchaseID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.editingId = isLocked ? null : Number(d.OtherPurchaseID);
        this.currentDocId = d.OtherPurchaseID;
        this.header = mapHeaderFromApi(d, 'BillNo', 'BillDate', 'SupplierAccountID');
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
    if (this.currentDocId) window.open(`/api/print/other-purchase/${this.currentDocId}/pdf`, '_blank');
    else window.print();
  }

  onSubmit(): void {
    if (!this.header.PartyAccountID) { this.error = 'Please select a Vendor / Supplier Account.'; return; }
    this.loading = true;
    this.error = '';
    const payload = buildErpPayload(this.header, this.items, this.charges, 'BillNo', 'BillDate', 'SupplierAccountID', 'Quantity');
    (this.editingId ? this.purchaseCycle.updateOtherPurchase(this.editingId, payload) : this.purchaseCycle.createOtherPurchase(payload)).subscribe({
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
    if (!confirm('Delete this Other Purchase bill and its linked voucher?')) return;
    this.purchaseCycle.deleteOtherPurchase(id).subscribe({
      next: () => { this.success = 'Bill deleted & voucher removed'; this.loadBills(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting bill'; }
    });
  }
}
