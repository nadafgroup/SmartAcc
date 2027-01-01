import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { VoucherService } from '../../services/voucher.service';
import { AccountInfoService } from '../../services/account-info.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

interface VoucherLineDraft {
  AccountID: number | string;
  DebitAmount: number;
  CreditAmount: number;
  Narration: string;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-vouchers',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Accounting Vouchers (Receipt / Payment / Contra / Journal)"
        [rows]="vouchers"
        [columns]="gridColumns"
        idKey="VoucherID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        noticeTitle="Double-entry accounting rule"
        noticeText="Every voucher must have Total Debit equal to Total Credit. Saved vouchers automatically update Daybook, Ledger, Trial Balance, Profit & Loss, and Balance Sheet."
        (addNew)="startNew()"
        (editRow)="editVoucher($event)"
        (deleteRow)="deleteVoucher($event.VoucherID)"
        (rowSelect)="selectedRowId = $event.VoucherID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar
          title="Voucher Entry"
          [disableNew]="!isEditMode"
          [showEdit]="false"
          [showAttach]="false"
          [saving]="loading"
          [disableSave]="loading || !isBalanced"
          (newClick)="startNew()"
          (saveClick)="onSubmit()"
          (undoClick)="startNew()"
          (printClick)="onPrint()"
          (closeClick)="closeForm()">
        </app-dss-toolbar>

        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi bi-journal-text"></i> {{ isEditMode ? 'Edit' : 'New' }} Voucher Entry</h5>
            <div class="row g-3 mb-3">
              <div class="col-md-3 col-sm-6">
                <label class="form-label">Voucher Type <span class="text-danger">*</span></label>
                <select class="form-select" [(ngModel)]="voucher.VoucherType" (ngModelChange)="onTypeChange($event)">
                  <option *ngFor="let t of voucherTypes" [value]="t">{{ t }}</option>
                </select>
              </div>
              <div class="col-md-3 col-sm-6">
                <label class="form-label">Voucher No <span class="text-danger">*</span></label>
                <input type="text" class="form-control" [(ngModel)]="voucher.VoucherNo" placeholder="Auto-generated" />
              </div>
              <div class="col-md-3 col-sm-6">
                <label class="form-label">Voucher Date <span class="text-danger">*</span></label>
                <input type="date" class="form-control" [(ngModel)]="voucher.VoucherDate" />
              </div>
              <div class="col-md-3 col-sm-6">
                <label class="form-label">Reference No</label>
                <input type="text" class="form-control" [(ngModel)]="voucher.ReferenceNo" placeholder="Cheque / Ref #" />
              </div>
            </div>

            <!-- Double-Entry Lines Table -->
            <div class="table-responsive mb-3">
              <table class="table-modern">
                <thead>
                  <tr>
                    <th style="width: 50px">#</th>
                    <th style="min-width: 240px">Ledger Account</th>
                    <th style="width: 150px" class="text-end">Debit (₹)</th>
                    <th style="width: 150px" class="text-end">Credit (₹)</th>
                    <th>Line Narration</th>
                    <th style="width: 60px"></th>
                  </tr>
                </thead>
                <tbody>
                  <tr *ngFor="let line of lines; let i = index">
                    <td class="text-center">{{ i + 1 }}</td>
                    <td>
                      <select class="form-select" [(ngModel)]="line.AccountID">
                        <option value="">Select Account</option>
                        <option *ngFor="let a of accounts" [ngValue]="a.AccountID">
                          {{ a.AccountCode }} - {{ a.AccountName }}
                        </option>
                      </select>
                    </td>
                    <td>
                      <input type="number" class="form-control text-end" [(ngModel)]="line.DebitAmount" min="0" step="0.01" (input)="onAmountInput(line, 'dr')" />
                    </td>
                    <td>
                      <input type="number" class="form-control text-end" [(ngModel)]="line.CreditAmount" min="0" step="0.01" (input)="onAmountInput(line, 'cr')" />
                    </td>
                    <td>
                      <input type="text" class="form-control" [(ngModel)]="line.Narration" placeholder="Line details..." />
                    </td>
                    <td class="text-center">
                      <button type="button" class="btn-action btn-delete" (click)="removeLine(i)" [disabled]="lines.length <= 2" title="Remove line">
                        <i class="bi bi-trash"></i>
                      </button>
                    </td>
                  </tr>
                </tbody>
                <tfoot>
                  <tr style="background: #f1f5f9; font-weight: 700;">
                    <td colspan="2">
                      <button type="button" class="btn btn-sm" style="background: #0d9488; color: #fff; border-radius: 6px; padding: 5px 12px; border: none;" (click)="addLine()">
                        <i class="bi bi-plus-circle"></i> Add Row
                      </button>
                    </td>
                    <td class="text-end">₹{{ totalDebit | number:'1.2-2' }}</td>
                    <td class="text-end">₹{{ totalCredit | number:'1.2-2' }}</td>
                    <td colspan="2">
                      <span class="badge" [class.badge-active]="isBalanced" [class.badge-dr]="!isBalanced">
                        {{ isBalanced ? 'Balanced' : 'Diff: ₹' + (difference | number:'1.2-2') }}
                      </span>
                    </td>
                  </tr>
                </tfoot>
              </table>
            </div>

            <div class="row g-3">
              <div class="col-12">
                <label class="form-label">Narration / Remarks</label>
                <input type="text" class="form-control" [(ngModel)]="voucher.Narration" placeholder="Overall voucher narration..." />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class VouchersComponent implements OnInit {
  vouchers: any[] = [];
  accounts: any[] = [];
  selectedRowId: number | null = null;
  editId: number | null = null;
  showForm = false;
  isEditMode = false;
  loading = false;
  error = '';
  success = '';
  returnUrl: string | null = null;

  voucherTypes = ['Receipt', 'Payment', 'Contra', 'Journal', 'Sales', 'Purchase', 'PurchaseReturn', 'SalesReturn'];
  voucher: any = this.emptyVoucher();
  lines: VoucherLineDraft[] = this.emptyLines();

  gridColumns: DssGridColumn[] = [
    { key: 'VoucherNo', label: 'Voucher No', width: '150px' },
    { key: 'VoucherDate', label: 'Date', type: 'date', width: '115px' },
    { key: 'VoucherType', label: 'Type', type: 'badge', width: '115px' },
    { key: 'ReferenceNo', label: 'Ref No', width: '110px' },
    { key: 'TotalDebit', label: 'Debit (₹)', type: 'currency', width: '125px' },
    { key: 'TotalCredit', label: 'Credit (₹)', type: 'currency', width: '125px' },
    { key: 'Narration', label: 'Narration', width: '240px' },
    { key: 'Status', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(
    private voucherService: VoucherService,
    private accountService: AccountInfoService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadVouchers();
    this.accountService.getAccounts().subscribe({
      next: (res) => { this.accounts = res.data || []; }
    });

    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const openId = Number(qp.get('openId'));
    if (openId > 0) this.editVoucher({ VoucherID: openId });
  }

  emptyVoucher() {
    return {
      VoucherType: 'Receipt',
      VoucherNo: '',
      VoucherDate: new Date().toISOString().slice(0, 10),
      ReferenceNo: '',
      Narration: '',
      Status: 'Posted'
    };
  }

  emptyLines(): VoucherLineDraft[] {
    return [
      { AccountID: '', DebitAmount: 0, CreditAmount: 0, Narration: '' },
      { AccountID: '', DebitAmount: 0, CreditAmount: 0, Narration: '' }
    ];
  }

  get totalDebit(): number {
    return Number(this.lines.reduce((s, l) => s + Number(l.DebitAmount || 0), 0).toFixed(2));
  }

  get totalCredit(): number {
    return Number(this.lines.reduce((s, l) => s + Number(l.CreditAmount || 0), 0).toFixed(2));
  }

  get difference(): number {
    return Math.abs(this.totalDebit - this.totalCredit);
  }

  get isBalanced(): boolean {
    return this.totalDebit > 0 && this.totalDebit === this.totalCredit;
  }

  onAmountInput(line: VoucherLineDraft, side: 'dr' | 'cr'): void {
    if (side === 'dr' && Number(line.DebitAmount) > 0) line.CreditAmount = 0;
    if (side === 'cr' && Number(line.CreditAmount) > 0) line.DebitAmount = 0;
  }

  addLine(): void { this.lines.push({ AccountID: '', DebitAmount: 0, CreditAmount: 0, Narration: '' }); }
  removeLine(i: number): void { if (this.lines.length > 2) this.lines.splice(i, 1); }

  loadVouchers(): void {
    this.loading = true;
    this.voucherService.getAll().subscribe({
      next: (res) => { this.vouchers = res.data || []; this.loading = false; },
      error: (err) => { this.error = err.error?.message || 'Failed to load vouchers'; this.loading = false; }
    });
  }

  onTypeChange(type: string): void {
    if (!this.isEditMode) {
      this.voucherService.getNextNo(type).subscribe({
        next: (res) => { this.voucher.VoucherNo = res.data?.VoucherNo || ''; }
      });
    }
  }

  startNew(): void {
    this.isEditMode = false;
    this.editId = null;
    this.voucher = this.emptyVoucher();
    this.lines = this.emptyLines();
    this.error = '';
    this.showForm = true;
    this.onTypeChange(this.voucher.VoucherType);
  }

  editVoucher(row: any): void {
    this.loading = true;
    this.voucherService.getById(row.VoucherID).subscribe({
      next: (res) => {
        const d = res.data;
        this.isEditMode = true;
        this.editId = d.VoucherID;
        this.voucher = {
          VoucherType: d.VoucherType,
          VoucherNo: d.VoucherNo,
          VoucherDate: d.VoucherDate ? String(d.VoucherDate).slice(0, 10) : '',
          ReferenceNo: d.ReferenceNo || '',
          Narration: d.Narration || '',
          Status: d.Status || 'Posted'
        };
        this.lines = (d.lines || []).map((l: any) => ({
          AccountID: l.AccountID,
          DebitAmount: Number(l.DebitAmount || 0),
          CreditAmount: Number(l.CreditAmount || 0),
          Narration: l.Narration || ''
        }));
        this.loading = false;
        this.showForm = true;
      },
      error: (err) => { this.error = err.error?.message || 'Failed to load voucher'; this.loading = false; }
    });
  }

  closeForm(): void {
    if (this.returnUrl) { this.router.navigateByUrl(this.returnUrl); return; }
    this.showForm = false; this.isEditMode = false; this.editId = null; this.selectedRowId = null;
  }
  onPrint(): void {
    if (this.editId) window.open(`/api/print/voucher/${this.editId}/pdf`, '_blank');
    else window.print();
  }

  onSubmit(): void {
    if (!this.isBalanced) {
      this.error = 'Voucher must be balanced (Total Debit = Total Credit > 0).';
      return;
    }
    this.loading = true;
    this.error = '';
    const payload = { ...this.voucher, lines: this.lines };
    const req = this.isEditMode && this.editId
      ? this.voucherService.update(this.editId, payload)
      : this.voucherService.create(payload);

    req.subscribe({
      next: (res) => {
        this.success = res.message || 'Voucher saved successfully';
        this.loading = false;
        this.closeForm();
        this.loadVouchers();
        setTimeout(() => this.success = '', 3500);
      },
      error: (err) => { this.error = err.error?.message || 'Error saving voucher'; this.loading = false; }
    });
  }

  deleteVoucher(id: number): void {
    if (!confirm('Delete this voucher and its ledger entries?')) return;
    this.voucherService.delete(id).subscribe({
      next: () => { this.success = 'Voucher deleted'; this.loadVouchers(); setTimeout(() => this.success = '', 2500); },
      error: (err) => { this.error = err.error?.message || 'Error deleting voucher'; }
    });
  }
}
