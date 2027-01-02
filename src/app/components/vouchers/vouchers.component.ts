import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { VoucherService } from '../../services/voucher.service';
import { AccountInfoService } from '../../services/account-info.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { AccountPickerComponent } from '../../shared/account-picker/account-picker.component';

interface VoucherLineDraft {
  AccountID: number | string;
  DebitAmount: number;
  CreditAmount: number;
  Amount: number;
  AgainstRef: string;
  LinkedBill: string;
  Narration: string;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-vouchers',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent, AccountPickerComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <!-- LIST VIEW -->
      <app-dss-grid *ngIf="!showForm"
        [title]="gridTitle"
        [rows]="vouchers"
        [columns]="gridColumns"
        idKey="VoucherID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        noticeTitle="Double-entry accounting rule"
        noticeText="Every voucher posts balanced Debit and Credit entries into Daybook, Ledger, Trial Balance, Profit & Loss, and Balance Sheet."
        (addNew)="startNew()"
        (editRow)="editVoucher($event)"
        (deleteRow)="deleteVoucher($event.VoucherID)"
        (rowSelect)="selectedRowId = $event.VoucherID">
      </app-dss-grid>

      <!-- =========================================================
           MODE A: dssAgri.NET SINGLE-HEADER STYLE
           (Receipt / Payment / Contra)
           ========================================================= -->
      <div *ngIf="showForm && isCashBankMode" class="vch-shell">
        <app-dss-toolbar
          [title]="entryTabTitle"
          [disableNew]="!isEditMode"
          [showEdit]="false"
          [showAttach]="false"
          [saving]="loading"
          [disableSave]="loading || !canSaveSingle"
          (newClick)="startNew()"
          (saveClick)="onSubmit()"
          (undoClick)="startNew()"
          (printClick)="onPrint()"
          (closeClick)="closeForm()">
        </app-dss-toolbar>

        <div class="vch-scope-strip">
          <span *ngIf="workspaceCtx.getScopeLabel()" class="scope-pill"><i class="bi bi-building"></i> {{ workspaceCtx.getScopeLabel() }}</span>
          <span class="vch-mode-tag">{{ entryTabTitle }}</span>
        </div>

        <!-- HEADER (Soft gray matching screenshot) -->
        <div class="vch-header-dss">
          <div class="vh-left">
            <div class="vh-row vh-pair">
              <label>{{ noLabel }}</label>
              <input type="text" [(ngModel)]="voucher.ReceiptNo" placeholder="Auto" />
              <label class="w-auto">Ref.No.</label>
              <input type="text" [(ngModel)]="voucher.ReferenceNo" placeholder="Cheque / UTR / Ref" />
            </div>
            <div class="vh-row">
              <label>Date</label>
              <input type="date" [(ngModel)]="voucher.VoucherDate" class="w-date" />
            </div>
            <div class="vh-row">
              <label>{{ cashBankLabel }}</label>
              <div class="w-cash">
                <app-account-picker
                  [accounts]="accounts"
                  [(selectedId)]="headerCashBankId"
                  [onlyMgCodes]="cashBankCodeList"
                  placeholder="Type Cash or Bank name...">
                </app-account-picker>
              </div>
            </div>
          </div>

          <div class="vh-right">
            <div class="vh-vchno-box">
              <label>Voucher No</label>
              <input type="text" [(ngModel)]="voucher.VoucherNo" class="vch-cyan" placeholder="Auto-generated" />
            </div>
            <div class="vh-hint-box">
              <i class="bi bi-keyboard"></i> Type name / city / code · ↑↓ · Enter
            </div>
          </div>
        </div>

        <!-- CLEAN SINGLE-AMOUNT GRID (matching screenshot columns exactly) -->
        <div class="vch-grid-wrap">
          <table class="vch-grid">
            <thead>
              <tr>
                <th style="min-width: 280px">Account Name</th>
                <th class="text-end" style="width: 145px">Amount</th>
                <th style="width: 110px">Against</th>
                <th style="width: 115px">Linked</th>
                <th style="min-width: 240px">Narration</th>
                <th style="width: 40px"></th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let line of lines; let i = index" [class.active-row]="selectedLine === i" (click)="selectedLine = i">
                <td>
                  <app-account-picker
                    [accounts]="accounts"
                    [(selectedId)]="line.AccountID"
                    [compact]="true"
                    [onlyMgCodes]="voucher.VoucherType === 'Contra' ? cashBankCodeList : null"
                    [preferMgCodes]="getSinglePreferCodes()"
                    [excludeId]="voucher.VoucherType === 'Contra' ? headerCashBankId : null"
                    [placeholder]="voucher.VoucherType === 'Contra' ? 'Search Cash / Bank...' : 'Search party / ledger...'">
                  </app-account-picker>
                </td>
                <td>
                  <input type="number" class="text-end fw-semibold" [(ngModel)]="line.Amount" min="0" step="0.01" placeholder="0.00" />
                </td>
                <td>
                  <select [(ngModel)]="line.AgainstRef">
                    <option value="None">None</option>
                    <option value="Bill">Bill</option>
                    <option value="New Ref">New Ref</option>
                    <option value="On Account">On Account</option>
                  </select>
                </td>
                <td>
                  <input type="text" [(ngModel)]="line.LinkedBill" placeholder="Bill #" [disabled]="line.AgainstRef === 'None'" />
                </td>
                <td>
                  <input type="text" [(ngModel)]="line.Narration" placeholder="e.g. Online Cash Received Against Credit Sales." />
                </td>
                <td class="text-center">
                  <button type="button" class="btn-row-del" (click)="removeLine(i)" [disabled]="lines.length <= 1" title="Remove row">
                    <i class="bi bi-x-lg"></i>
                  </button>
                </td>
              </tr>
            </tbody>
            <tfoot>
              <tr>
                <td>
                  <div class="d-flex justify-content-between align-items-center">
                    <strong>Total</strong>
                    <button type="button" class="btn-add-line" (click)="addLine()">
                      <i class="bi bi-plus-circle"></i> Add Row
                    </button>
                  </div>
                </td>
                <td class="text-end fw-bold text-primary">{{ totalSingleAmount | number:'1.2-2' }}</td>
                <td colspan="4" class="small text-muted">
                  {{ postingPreviewLabel }}
                </td>
              </tr>
            </tfoot>
          </table>
        </div>

        <!-- BOTTOM TABS (Bill Detail / GST Output RCM — cream panel matching screenshot) -->
        <div class="vch-bottom-tabs">
          <div class="tab-bar">
            <button type="button" [class.active]="bottomTab === 'bill'" (click)="bottomTab = 'bill'">Bill Detail</button>
            <button type="button" [class.active]="bottomTab === 'rcm'" (click)="bottomTab = 'rcm'">GST Output RCM</button>
          </div>
          <div class="tab-body">
            <table class="bill-tbl" *ngIf="bottomTab === 'bill'">
              <thead>
                <tr>
                  <th>Vch Type</th>
                  <th>Vch</th>
                  <th>Vch Date</th>
                  <th>Bill No</th>
                  <th>Bill Date</th>
                  <th class="text-end">Linked Amt</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let b of linkedBills">
                  <td>{{ voucher.VoucherType }}</td>
                  <td>{{ voucher.VoucherNo }}</td>
                  <td>{{ voucher.VoucherDate }}</td>
                  <td>{{ b.LinkedBill }}</td>
                  <td>{{ voucher.VoucherDate }}</td>
                  <td class="text-end">{{ b.Amount | number:'1.2-2' }}</td>
                </tr>
                <tr *ngIf="linkedBills.length === 0">
                  <td colspan="6" class="text-muted text-center">No bill linked. Change <strong>Against</strong> to <strong>Bill</strong> on a row to track bill references.</td>
                </tr>
              </tbody>
            </table>
            <div *ngIf="bottomTab === 'rcm'" class="p-2 text-muted small">
              Reverse Charge Mechanism (RCM) GST details apply only when linked to unregistered service / GTA bills.
            </div>
          </div>
        </div>
      </div>

      <!-- =========================================================
           MODE B: dssAgri.NET STYLE MULTI-LINE DR / CR ENTRY
           (Journal / All Vouchers / Sales / Purchase / etc.)
           ========================================================= -->
      <div *ngIf="showForm && !isCashBankMode" class="vch-shell">
        <app-dss-toolbar
          [title]="formTitle"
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

        <div class="vch-scope-strip">
          <span *ngIf="workspaceCtx.getScopeLabel()" class="scope-pill"><i class="bi bi-building"></i> {{ workspaceCtx.getScopeLabel() }}</span>
          <span class="vch-mode-tag">{{ voucher.VoucherType.toUpperCase() }}</span>
        </div>

        <!-- HEADER (Soft gray matching Receipt) -->
        <div class="vch-header-dss">
          <div class="vh-left">
            <div class="vh-row vh-pair">
              <label>{{ voucher.VoucherType === 'Journal' ? 'Journal No.' : 'Vch. No.' }}</label>
              <input type="text" [(ngModel)]="voucher.ReceiptNo" placeholder="Auto" />
              <label class="w-auto">Ref.No.</label>
              <input type="text" [(ngModel)]="voucher.ReferenceNo" placeholder="Bill / Ref #" />
            </div>
            <div class="vh-row vh-pair">
              <label>Date</label>
              <input type="date" [(ngModel)]="voucher.VoucherDate" class="w-date" />
              <label class="w-auto">Type</label>
              <select [(ngModel)]="voucher.VoucherType" (ngModelChange)="onTypeChange($event)" [disabled]="!!lockedVoucherType">
                <option *ngFor="let t of voucherTypes" [value]="t">{{ t }}</option>
              </select>
            </div>
            <div class="vh-row">
              <label>Narration</label>
              <input type="text" [(ngModel)]="voucher.Narration" placeholder="Overall voucher narration..." class="w-cash" />
            </div>
          </div>

          <div class="vh-right">
            <div class="vh-vchno-box">
              <label>Voucher No</label>
              <input type="text" [(ngModel)]="voucher.VoucherNo" class="vch-cyan" placeholder="Auto-generated" />
            </div>
            <div class="vh-hint-box">
              <i class="bi bi-keyboard"></i> Type name / city / code · ↑↓ · Enter
            </div>
          </div>
        </div>

        <!-- FULL-WIDTH DR / CR GRID (matching Receipt grid style) -->
        <div class="vch-grid-wrap">
          <table class="vch-grid">
            <thead>
              <tr>
                <th style="min-width: 260px">Account Name</th>
                <th class="text-end" style="width: 120px">Debit</th>
                <th class="text-end" style="width: 120px">Credit</th>
                <th style="width: 105px">Against</th>
                <th style="width: 110px">Linked</th>
                <th style="min-width: 200px">Narration</th>
                <th style="width: 40px"></th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let line of lines; let i = index" [class.active-row]="selectedLine === i" (click)="selectedLine = i">
                <td>
                  <app-account-picker
                    [accounts]="accounts"
                    [(selectedId)]="line.AccountID"
                    [compact]="true"
                    [preferMgCodes]="showAllAccounts ? cashBankCodeList : null"
                    placeholder="Type account name, city, or code...">
                  </app-account-picker>
                </td>
                <td>
                  <input type="number" class="text-end fw-semibold" [(ngModel)]="line.DebitAmount" min="0" step="0.01" (input)="onAmountInput(line, 'dr')" placeholder="0.00" />
                </td>
                <td>
                  <input type="number" class="text-end fw-semibold" [(ngModel)]="line.CreditAmount" min="0" step="0.01" (input)="onAmountInput(line, 'cr')" placeholder="0.00" />
                </td>
                <td>
                  <select [(ngModel)]="line.AgainstRef">
                    <option value="None">None</option>
                    <option value="Bill">Bill</option>
                    <option value="New Ref">New Ref</option>
                    <option value="On Account">On Account</option>
                  </select>
                </td>
                <td>
                  <input type="text" [(ngModel)]="line.LinkedBill" placeholder="Bill #" [disabled]="line.AgainstRef === 'None'" />
                </td>
                <td>
                  <input type="text" [(ngModel)]="line.Narration" placeholder="Line details..." />
                </td>
                <td class="text-center">
                  <button type="button" class="btn-row-del" (click)="removeLine(i)" [disabled]="lines.length <= 2" title="Remove row">
                    <i class="bi bi-x-lg"></i>
                  </button>
                </td>
              </tr>
            </tbody>
            <tfoot>
              <tr>
                <td>
                  <div class="d-flex justify-content-between align-items-center">
                    <strong>Total</strong>
                    <button type="button" class="btn-add-line" (click)="addLine()">
                      <i class="bi bi-plus-circle"></i> Add Row
                    </button>
                  </div>
                </td>
                <td class="text-end fw-bold text-primary">{{ totalDebit | number:'1.2-2' }}</td>
                <td class="text-end fw-bold text-primary">{{ totalCredit | number:'1.2-2' }}</td>
                <td colspan="4">
                  <span class="badge" [class.badge-active]="isBalanced" [class.badge-dr]="!isBalanced">
                    {{ isBalanced ? 'Balanced' : 'Diff: ₹' + (difference | number:'1.2-2') }}
                  </span>
                </td>
              </tr>
            </tfoot>
          </table>
        </div>

        <!-- BOTTOM TABS (matching Receipt cream panel) -->
        <div class="vch-bottom-tabs">
          <div class="tab-bar">
            <button type="button" [class.active]="bottomTab === 'bill'" (click)="bottomTab = 'bill'">Bill Detail</button>
            <button type="button" [class.active]="bottomTab === 'rcm'" (click)="bottomTab = 'rcm'">GST Output RCM</button>
          </div>
          <div class="tab-body">
            <table class="bill-tbl" *ngIf="bottomTab === 'bill'">
              <thead>
                <tr>
                  <th>Vch Type</th>
                  <th>Vch</th>
                  <th>Vch Date</th>
                  <th>Bill No</th>
                  <th>Bill Date</th>
                  <th class="text-end">Linked Amt</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let b of journalLinkedBills">
                  <td>{{ voucher.VoucherType }}</td>
                  <td>{{ voucher.VoucherNo }}</td>
                  <td>{{ voucher.VoucherDate }}</td>
                  <td>{{ b.LinkedBill }}</td>
                  <td>{{ voucher.VoucherDate }}</td>
                  <td class="text-end">{{ (b.DebitAmount || b.CreditAmount) | number:'1.2-2' }}</td>
                </tr>
                <tr *ngIf="journalLinkedBills.length === 0">
                  <td colspan="6" class="text-muted text-center">No bill linked. Change <strong>Against</strong> to <strong>Bill</strong> on a row to track bill references.</td>
                </tr>
              </tbody>
            </table>
            <div *ngIf="bottomTab === 'rcm'" class="p-2 text-muted small">
              Reverse Charge Mechanism (RCM) GST details apply only when linked to unregistered service / GTA bills.
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .vch-shell {
      background: #ffffff;
      border: 1px solid #cbd5e1;
      border-top: 2px solid #1d8fe1;
      border-radius: 6px;
      box-shadow: 0 1px 4px rgba(15, 23, 42, 0.05);
      overflow: hidden;
      font-size: 0.78rem;
    }
    .vch-scope-strip {
      display: flex;
      justify-content: space-between;
      align-items: center;
      flex-wrap: wrap;
      gap: 8px;
      padding: 5px 14px;
      background: #f0f9ff;
      border-bottom: 1px solid #bae6fd;
    }
    .scope-pill {
      display: inline-flex;
      align-items: center;
      gap: 5px;
      padding: 2px 10px;
      border-radius: 999px;
      background: #e0f2fe;
      border: 1px solid #7dd3fc;
      color: #0369a1;
      font-weight: 700;
      font-size: 0.7rem;
    }
    .vch-mode-tag {
      font-size: 0.72rem;
      font-weight: 800;
      padding: 2px 10px;
      border-radius: 999px;
      background: #0f2447;
      color: #ffffff;
      letter-spacing: 0.02em;
    }
    .vch-header-dss {
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      flex-wrap: wrap;
      gap: 14px;
      padding: 12px 14px;
      background: #ffffff;
      border-bottom: 1px solid #e2e8f0;
    }
    .vh-left {
      display: flex;
      flex-direction: column;
      gap: 7px;
      flex: 1;
      min-width: 280px;
    }
    .vh-right {
      display: flex;
      flex-direction: column;
      gap: 7px;
      align-items: flex-end;
      min-width: 210px;
    }
    .vh-row {
      display: grid;
      grid-template-columns: 96px minmax(180px, 340px);
      align-items: center;
      gap: 8px;
      label { margin: 0; font-size: 0.75rem; font-weight: 600; color: #0f2447; white-space: nowrap; }
      input, select {
        height: 30px;
        padding: 2px 8px;
        border: 1px solid #cbd5e1;
        border-radius: 4px;
        background: #ffffff;
        font-size: 0.78rem;
        color: #0f172a;
        width: 100%;
        outline: none;
        &:focus { border-color: #1d8fe1; box-shadow: 0 0 0 2px rgba(29, 143, 225, 0.16); }
      }
      .w-date { max-width: 155px; }
      .w-cash { max-width: 340px; }
    }
    .vh-pair {
      grid-template-columns: 96px 110px auto minmax(120px, 180px);
      .w-auto { min-width: 48px; }
    }
    .vh-vchno-box, .vh-filter-box {
      display: flex;
      flex-direction: column;
      gap: 3px;
      width: 195px;
      label { margin: 0; font-size: 0.73rem; font-weight: 600; color: #0f2447; }
      input {
        height: 30px;
        padding: 2px 8px;
        border: 1px solid #cbd5e1;
        border-radius: 4px;
        font-size: 0.78rem;
        background: #ffffff;
      }
      .vch-cyan {
        background: #e0f2fe !important;
        border-color: #7dd3fc !important;
        font-weight: 700;
        color: #0f2447;
      }
    }
    .vh-hint-box {
      font-size: 0.7rem;
      color: #64748b;
      text-align: right;
    }
    .vch-grid-wrap {
      overflow-x: auto;
      background: #f8fafc;
      min-height: 270px;
      max-height: 440px;
    }
    .vch-grid {
      width: 100%;
      border-collapse: collapse;
      background: #ffffff;
      th {
        position: sticky;
        top: 0;
        z-index: 2;
        background: #e8f1fb;
        border: 1px solid #cbd5e1;
        padding: 6px 8px;
        font-size: 0.74rem;
        font-weight: 700;
        color: #0f2447;
        white-space: nowrap;
      }
      td {
        border: 1px solid #e2e8f0;
        padding: 3px 6px;
        vertical-align: middle;
        input, select {
          width: 100%;
          height: 26px;
          border: none;
          outline: none;
          padding: 0 5px;
          font-size: 0.77rem;
          color: #0f172a;
          background: transparent;
          &:focus { background: #f0f9ff; border-radius: 3px; }
        }
        input:disabled { color: #94a3b8; }
      }
      tr:hover td { background: #f0f9ff; }
      tr.active-row td {
        background: #e0f2fe;
        color: #0f172a;
      }
      tfoot td {
        position: sticky;
        bottom: 0;
        background: #f8fafc;
        border: 1px solid #cbd5e1;
        padding: 6px 8px;
        color: #0f2447;
      }
    }
    .btn-add-line {
      border: none;
      background: #1d8fe1;
      color: #ffffff;
      border-radius: 5px;
      padding: 3px 10px;
      font-size: 0.72rem;
      font-weight: 700;
      cursor: pointer;
      &:hover { background: #157bc4; }
    }
    .btn-row-del {
      border: none;
      background: transparent;
      color: #dc2626;
      cursor: pointer;
      padding: 2px 5px;
      border-radius: 4px;
      &:hover:not(:disabled) { background: #fee2e2; }
    }
    .vch-bottom-tabs {
      border-top: 1px solid #cbd5e1;
      background: #ffffff;
    }
    .tab-bar {
      display: flex;
      background: #f1f5f9;
      border-bottom: 1px solid #cbd5e1;
      button {
        border: none;
        border-right: 1px solid #e2e8f0;
        background: transparent;
        padding: 6px 14px;
        font-size: 0.74rem;
        font-weight: 600;
        color: #475569;
        cursor: pointer;
        &.active {
          background: #ffffff;
          color: #0369a1;
          font-weight: 700;
          box-shadow: 0 -2px 0 #1d8fe1 inset;
        }
      }
    }
    .tab-body {
      padding: 10px 14px;
      min-height: 92px;
      background: #f8fafc;
      overflow-x: auto;
    }
    .bill-tbl {
      width: 100%;
      max-width: 720px;
      border-collapse: collapse;
      background: #ffffff;
      th, td {
        border: 1px solid #cbd5e1;
        padding: 4px 8px;
        font-size: 0.74rem;
      }
      th { background: #e8f1fb; color: #0f2447; font-weight: 700; }
    }
    @media (max-width: 720px) {
      .vh-pair { grid-template-columns: 96px 1fr; }
      .vh-right { align-items: flex-start; width: 100%; }
      .vh-vchno-box, .vh-filter-box { width: 100%; }
    }
  `]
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
  lockedVoucherType: string | null = null;

  headerCashBankId: number | string = '';
  accountFilter = '';
  showAllAccounts = false;
  selectedLine = 0;
  bottomTab: 'bill' | 'rcm' = 'bill';

  // Standard dssAgri / BizNex mg_code (LegacyGrpCode) mapping
  readonly cashBankCodeList = [3, 4, 25];
  private readonly cashBankCodes = new Set([3, 4, 25]);
  private readonly receiptPreferList = [5, 18, 20, 22, 32, 14, 11, 13, 15, 30];
  private readonly paymentPreferList = [14, 17, 19, 21, 31, 5, 7, 8, 10, 13, 15, 30];

  getSinglePreferCodes(): number[] | null {
    if (this.voucher.VoucherType === 'Receipt') return this.receiptPreferList;
    if (this.voucher.VoucherType === 'Payment') return this.paymentPreferList;
    return null;
  }

  voucherTypes = ['Receipt', 'Payment', 'Contra', 'Journal', 'CreditNote', 'DebitNote', 'Sales', 'Purchase', 'PurchaseReturn', 'SalesReturn'];
  voucher: any = this.emptyVoucher();
  lines: VoucherLineDraft[] = this.emptyLines();

  gridColumns: DssGridColumn[] = [
    { key: 'VoucherNo', label: 'Voucher No', width: '150px' },
    { key: 'VoucherDate', label: 'Date', type: 'date', width: '115px' },
    { key: 'VoucherType', label: 'Type', type: 'badge', width: '115px' },
    { key: 'ReferenceNo', label: 'Ref No', width: '110px' },
    { key: 'TotalDebit', label: 'Debit (₹)', type: 'currency', width: '125px' },
    { key: 'TotalCredit', label: 'Credit (₹)', type: 'currency', width: '125px' },
    { key: 'Narration', label: 'Narration', width: '220px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(
    private voucherService: VoucherService,
    private accountService: AccountInfoService,
    private route: ActivatedRoute,
    private router: Router,
    public workspaceCtx: WorkspaceContextService
  ) {}

  get gridTitle(): string {
    return this.lockedVoucherType ? `${this.lockedVoucherType} Vouchers` : 'Accounting Vouchers (All)';
  }

  get formTitle(): string {
    return this.lockedVoucherType ? `${this.lockedVoucherType} Voucher` : 'Voucher Entry';
  }

  get isCashBankMode(): boolean {
    const vt = this.voucher.VoucherType;
    return vt === 'Receipt' || vt === 'Payment' || vt === 'Contra';
  }

  get cashBankAccounts(): any[] {
    return this.accounts.filter(a => this.cashBankCodes.has(Number(a.mg_code || 0)));
  }

  get headerModeTag(): string {
    const acc = this.getAccountMeta(this.headerCashBankId);
    if (!acc) return 'CASH';
    return Number(acc.mg_code) === 3 ? 'CASH' : 'BANK';
  }

  get entryTabTitle(): string {
    return `${this.voucher.VoucherType}(${this.headerModeTag})`;
  }

  get noLabel(): string {
    if (this.voucher.VoucherType === 'Payment') return 'Payment No.';
    if (this.voucher.VoucherType === 'Contra') return 'Contra No.';
    return 'Receipt No.';
  }

  get cashBankLabel(): string {
    if (this.voucher.VoucherType === 'Contra') return 'From A/c.';
    return this.headerModeTag === 'BANK' ? 'Bank A/c.' : 'Cash A/c.';
  }

  get postingPreviewLabel(): string {
    const acc = this.getAccountMeta(this.headerCashBankId);
    const name = acc ? acc.AccountName : 'Cash/Bank A/c';
    if (this.voucher.VoucherType === 'Receipt') return `Auto-posts: Dr ${name} · Cr listed account(s)`;
    if (this.voucher.VoucherType === 'Payment') return `Auto-posts: Dr listed account(s) · Cr ${name}`;
    return `Auto-posts: Dr listed Cash/Bank account(s) · Cr ${name}`;
  }

  get linkedBills(): VoucherLineDraft[] {
    return this.lines.filter(l => l.LinkedBill && Number(l.Amount || 0) > 0);
  }

  get journalLinkedBills(): VoucherLineDraft[] {
    return this.lines.filter(l => l.LinkedBill && (Number(l.DebitAmount || 0) > 0 || Number(l.CreditAmount || 0) > 0));
  }

  get totalSingleAmount(): number {
    return Number(this.lines.reduce((s, l) => s + Number(l.Amount || 0), 0).toFixed(2));
  }

  get canSaveSingle(): boolean {
    return Boolean(this.headerCashBankId)
      && this.lines.some(l => l.AccountID && Number(l.Amount || 0) > 0);
  }

  ngOnInit(): void {
    this.route.data.subscribe((data) => {
      this.lockedVoucherType = data['voucherType'] || null;
      this.showForm = false;
      this.loadVouchers();
    });
    this.accountService.getAccounts().subscribe({
      next: (res) => {
        this.accounts = res.data || [];
        if (this.showForm && this.isCashBankMode && !this.headerCashBankId) {
          this.autoSelectDefaultCash();
        }
      }
    });

    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const openId = Number(qp.get('openId'));
    if (openId > 0) this.editVoucher({ VoucherID: openId });
  }

  private autoSelectDefaultCash(): void {
    const cash = this.cashBankAccounts.find(a => Number(a.mg_code) === 3) || this.cashBankAccounts[0];
    if (cash) this.headerCashBankId = cash.AccountID;
  }

  emptyVoucher() {
    return {
      VoucherType: this.lockedVoucherType || 'Receipt',
      ReceiptNo: '',
      VoucherNo: '',
      VoucherDate: new Date().toISOString().slice(0, 10),
      ReferenceNo: '',
      Narration: '',
      Status: 'Posted'
    };
  }

  emptyLines(): VoucherLineDraft[] {
    return [
      { AccountID: '', DebitAmount: 0, CreditAmount: 0, Amount: 0, AgainstRef: 'None', LinkedBill: '', Narration: '' },
      { AccountID: '', DebitAmount: 0, CreditAmount: 0, Amount: 0, AgainstRef: 'None', LinkedBill: '', Narration: '' }
    ];
  }

  getAccountMeta(accountId: any): any | null {
    if (!accountId) return null;
    return this.accounts.find(a => Number(a.AccountID) === Number(accountId)) || null;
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

  addLine(): void {
    this.lines.push({ AccountID: '', DebitAmount: 0, CreditAmount: 0, Amount: 0, AgainstRef: 'None', LinkedBill: '', Narration: '' });
    this.selectedLine = this.lines.length - 1;
  }

  removeLine(i: number): void {
    const minRows = this.isCashBankMode ? 1 : 2;
    if (this.lines.length > minRows) this.lines.splice(i, 1);
    this.selectedLine = Math.max(0, Math.min(this.selectedLine, this.lines.length - 1));
  }

  loadVouchers(): void {
    this.loading = true;
    const filters = this.lockedVoucherType ? { type: this.lockedVoucherType } : undefined;
    this.voucherService.getAll(filters).subscribe({
      next: (res) => { this.vouchers = res.data || []; this.loading = false; },
      error: (err) => { this.error = err.error?.message || 'Failed to load vouchers'; this.loading = false; }
    });
  }

  onTypeChange(type: string): void {
    if (!this.isEditMode) {
      this.voucherService.getNextNo(type).subscribe({
        next: (res) => {
          this.voucher.VoucherNo = res.data?.VoucherNo || '';
          const m = this.voucher.VoucherNo.match(/(\d+)$/);
          this.voucher.ReceiptNo = m ? String(Number(m[1])) : '';
        }
      });
    }
  }

  startNew(): void {
    this.isEditMode = false;
    this.editId = null;
    this.accountFilter = '';
    this.showAllAccounts = false;
    this.headerCashBankId = '';
    this.bottomTab = 'bill';
    this.voucher = this.emptyVoucher();
    this.lines = this.isCashBankMode
      ? [{ AccountID: '', DebitAmount: 0, CreditAmount: 0, Amount: 0, AgainstRef: 'None', LinkedBill: '', Narration: '' }]
      : this.emptyLines();
    this.selectedLine = 0;
    this.error = '';
    this.showForm = true;
    if (this.isCashBankMode) this.autoSelectDefaultCash();
    this.onTypeChange(this.voucher.VoucherType);
  }

  editVoucher(row: any): void {
    this.loading = true;
    this.voucherService.getById(row.VoucherID).subscribe({
      next: (res) => {
        const d = res.data;
        this.isEditMode = true;
        this.editId = d.VoucherID;
        this.accountFilter = '';
        this.headerCashBankId = '';
        this.voucher = {
          VoucherType: d.VoucherType,
          ReceiptNo: d.VoucherNo,
          VoucherNo: d.VoucherNo,
          VoucherDate: d.VoucherDate ? String(d.VoucherDate).slice(0, 10) : '',
          ReferenceNo: d.ReferenceNo || '',
          Narration: d.Narration || '',
          Status: d.Status || 'Posted'
        };

        const rawLines: any[] = d.lines || [];
        if (this.isCashBankMode && rawLines.length >= 2) {
          // Receipt: header = Dr Cash/Bank line. Payment / Contra: header = Cr Cash/Bank line.
          const wantDrHeader = d.VoucherType === 'Receipt';
          const hdrIdx = rawLines.findIndex(l => (wantDrHeader ? Number(l.DebitAmount) > 0 : Number(l.CreditAmount) > 0));
          const pickedIdx = hdrIdx >= 0 ? hdrIdx : 0;
          this.headerCashBankId = rawLines[pickedIdx].AccountID;
          this.lines = rawLines
            .filter((_, i) => i !== pickedIdx)
            .map(l => ({
              AccountID: l.AccountID,
              DebitAmount: Number(l.DebitAmount || 0),
              CreditAmount: Number(l.CreditAmount || 0),
              Amount: Number(l.DebitAmount || l.CreditAmount || 0),
              AgainstRef: 'None',
              LinkedBill: '',
              Narration: l.Narration || ''
            }));
        } else {
          this.lines = rawLines.map(l => ({
            AccountID: l.AccountID,
            DebitAmount: Number(l.DebitAmount || 0),
            CreditAmount: Number(l.CreditAmount || 0),
            Amount: Number(l.DebitAmount || l.CreditAmount || 0),
            AgainstRef: 'None',
            LinkedBill: '',
            Narration: l.Narration || ''
          }));
        }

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
    let payloadLines: any[] = [];
    if (this.isCashBankMode) {
      if (!this.headerCashBankId) { this.error = 'Please select Cash / Bank Account.'; return; }
      const activeRows = this.lines.filter(l => l.AccountID && Number(l.Amount || 0) > 0);
      if (activeRows.length === 0) { this.error = 'Please enter at least one account row with an Amount > 0.'; return; }
      const total = Number(activeRows.reduce((s, l) => s + Number(l.Amount || 0), 0).toFixed(2));
      const isReceipt = this.voucher.VoucherType === 'Receipt';

      if (isReceipt) {
        payloadLines.push({ AccountID: Number(this.headerCashBankId), DebitAmount: total, CreditAmount: 0, Narration: this.voucher.Narration || activeRows[0].Narration || '' });
        for (const r of activeRows) {
          const nar = r.LinkedBill ? `${r.Narration || ''} [Bill: ${r.LinkedBill}]`.trim() : (r.Narration || '');
          payloadLines.push({ AccountID: Number(r.AccountID), DebitAmount: 0, CreditAmount: Number(Number(r.Amount).toFixed(2)), Narration: nar });
        }
      } else {
        // Payment & Contra: Credit Header Cash/Bank, Debit listed rows
        for (const r of activeRows) {
          const nar = r.LinkedBill ? `${r.Narration || ''} [Bill: ${r.LinkedBill}]`.trim() : (r.Narration || '');
          payloadLines.push({ AccountID: Number(r.AccountID), DebitAmount: Number(Number(r.Amount).toFixed(2)), CreditAmount: 0, Narration: nar });
        }
        payloadLines.push({ AccountID: Number(this.headerCashBankId), DebitAmount: 0, CreditAmount: total, Narration: this.voucher.Narration || activeRows[0].Narration || '' });
      }
      if (!this.voucher.Narration && activeRows[0].Narration) {
        this.voucher.Narration = activeRows[0].Narration;
      }
    } else {
      if (!this.isBalanced) {
        this.error = 'Voucher must be balanced (Total Debit = Total Credit > 0).';
        return;
      }
      payloadLines = this.lines.map(l => ({
        AccountID: Number(l.AccountID),
        DebitAmount: Number(l.DebitAmount || 0),
        CreditAmount: Number(l.CreditAmount || 0),
        Narration: l.LinkedBill ? `${l.Narration || ''} [Bill: ${l.LinkedBill}]`.trim() : (l.Narration || '')
      }));
    }

    this.loading = true;
    this.error = '';
    const payload = { ...this.voucher, lines: payloadLines };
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
