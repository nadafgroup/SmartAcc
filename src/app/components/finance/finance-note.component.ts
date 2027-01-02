import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { FinanceNoteService } from '../../services/finance-note.service';
import { AccountInfoService } from '../../services/account-info.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { AccountPickerComponent } from '../../shared/account-picker/account-picker.component';

interface NoteLineDraft {
  AccountID: number | string;
  TaxableAmount: number;
  SGSTPercent: number;
  SGSTAmount: number;
  CGSTPercent: number;
  CGSTAmount: number;
  IGSTPercent: number;
  IGSTAmount: number;
  TotalAmount: number;
  Narration: string;
  AgainstRef: string;
  LinkedBill: string;
  HSNCode: string;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-finance-note',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent, AccountPickerComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <!-- LIST VIEW -->
      <app-dss-grid *ngIf="!showForm"
        [title]="isCreditNote ? 'Credit Notes (Finance)' : 'Debit Notes (Finance)'"
        [rows]="notes"
        [columns]="gridColumns"
        idKey="NoteID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="Status"
        statusActiveLabel="Posted"
        statusInactiveLabel="Draft"
        [noticeTitle]="isCreditNote ? 'GST Credit Note Posting' : 'GST Debit Note Posting'"
        [noticeText]="isCreditNote
          ? 'Credit Notes credit the selected Party account and debit the income/discount/adjustment accounts plus SGST/CGST/IGST ledgers configured in GST Configuration.'
          : 'Debit Notes debit the selected Party account and credit the expense/discount/adjustment accounts plus SGST/CGST/IGST ledgers configured in GST Configuration.'"
        (addNew)="startNew()"
        (editRow)="viewNote($event)"
        (deleteRow)="deleteNote($event.NoteID)"
        (rowSelect)="selectedRowId = $event.NoteID">
      </app-dss-grid>

      <!-- AUTHENTIC dssAgri.NET STYLE CREDIT / DEBIT NOTE ENTRY -->
      <div *ngIf="showForm" class="note-shell">
        <app-dss-toolbar
          [title]="isCreditNote ? 'Credit Note' : 'Debit Note'"
          [disableNew]="!viewOnly"
          [showEdit]="false"
          [showAttach]="false"
          [saving]="loading"
          [disableSave]="loading || viewOnly"
          (newClick)="startNew()"
          (saveClick)="onSubmit()"
          (undoClick)="startNew()"
          (printClick)="onPrint()"
          (closeClick)="closeForm()">
        </app-dss-toolbar>

        <div class="note-scope-strip">
          <span *ngIf="workspaceCtx.getScopeLabel()" class="scope-pill"><i class="bi bi-building"></i> {{ workspaceCtx.getScopeLabel() }}</span>
          <span class="note-type-tag" [class.tag-cn]="isCreditNote" [class.tag-dn]="!isCreditNote">
            {{ isCreditNote ? 'CREDIT NOTE (Against ' + header.AgainstType + ')' : 'DEBIT NOTE (Against ' + header.AgainstType + ')' }}
          </span>
        </div>

        <!-- HEADER GRID -->
        <div class="note-header">
          <div class="nh-col">
            <div class="nh-row" *ngIf="isCreditNote">
              <label class="text-danger fw-bold">Against</label>
              <select [(ngModel)]="header.AgainstType" [disabled]="viewOnly">
                <option value="General">General</option>
                <option value="Sales">Sales</option>
                <option value="Purchase">Purchase</option>
              </select>
            </div>
            <div class="nh-row">
              <label>{{ isCreditNote ? 'No' : 'DB Note No' }}</label>
              <input type="text" [(ngModel)]="header.NoteNo" [readonly]="viewOnly" />
            </div>
            <div class="nh-row">
              <label>Date</label>
              <input type="date" [(ngModel)]="header.NoteDate" [readonly]="viewOnly" />
            </div>
            <div class="nh-row">
              <label>{{ isCreditNote ? 'Doc No' : 'Voucher No' }}</label>
              <input type="text" [(ngModel)]="header.DocNo" class="doc-highlight" [readonly]="viewOnly" />
            </div>
          </div>

          <div class="nh-col nh-wide">
            <div class="nh-row">
              <label>Account Name</label>
              <app-account-picker
                [accounts]="accounts"
                [(selectedId)]="header.AccountID"
                [preferMgCodes]="[5, 14]"
                [disabled]="viewOnly"
                placeholder="Type party name, city, or code...">
              </app-account-picker>
            </div>
            <div class="nh-row">
              <label>Reason for Issuing</label>
              <select [(ngModel)]="header.Reason" [disabled]="viewOnly">
                <option *ngFor="let r of reasons" [value]="r">{{ r }}</option>
              </select>
            </div>
            <div class="nh-row">
              <label>Memo. No.</label>
              <input type="text" [(ngModel)]="header.MemoNo" placeholder="Optional memo reference" [readonly]="viewOnly" />
            </div>
          </div>

          <div class="nh-col nh-tax">
            <div class="nh-row">
              <label>Tax Type</label>
              <select [(ngModel)]="header.TaxType" [disabled]="viewOnly">
                <option value="GST">GST</option>
                <option value="Exempt">Exempt</option>
                <option value="Non-GST">Non-GST</option>
              </select>
            </div>
            <div class="nh-row">
              <label>GST Under</label>
              <select [(ngModel)]="header.GSTRegType" [disabled]="viewOnly">
                <option value="Regular">Regular</option>
                <option value="Composition">Composition</option>
                <option value="Unregistered">Unregistered</option>
              </select>
            </div>
            <div class="nh-row">
              <label>Cust. Type</label>
              <select [(ngModel)]="header.PartyType" (ngModelChange)="onPartyTypeChange()" [disabled]="viewOnly">
                <option value="Local">Local</option>
                <option value="Interstate">Out Of State</option>
              </select>
            </div>
          </div>

          <div class="nh-col nh-ref">
            <div class="nh-row" *ngIf="!isCreditNote">
              <label class="text-danger fw-bold">Against</label>
              <select [(ngModel)]="header.AgainstType" [disabled]="viewOnly">
                <option value="General">General</option>
                <option value="Sales">Sales</option>
                <option value="Purchase">Purchase</option>
              </select>
            </div>
            <div class="nh-row nh-pair">
              <label>Ref No</label>
              <input type="text" [(ngModel)]="header.RefNo" [readonly]="viewOnly" />
              <label class="w-auto">Bill No</label>
              <input type="text" [(ngModel)]="header.BillNo" [readonly]="viewOnly" />
            </div>
            <div class="nh-row nh-pair">
              <label>Date</label>
              <input type="date" [(ngModel)]="header.RefDate" [readonly]="viewOnly" />
              <label class="w-auto">Date</label>
              <input type="date" [(ngModel)]="header.BillDate" [readonly]="viewOnly" />
            </div>
            <div class="nh-row">
              <label>IRN</label>
              <input type="text" [(ngModel)]="header.EInvoiceIRN" [readonly]="true" placeholder="Auto on E-Invoice" />
            </div>
            <div class="nh-row">
              <label>Ack. No</label>
              <input type="text" [(ngModel)]="header.EInvoiceAckNo" [readonly]="true" />
            </div>
          </div>
        </div>

        <!-- LINE ITEMS GRID (matching screenshot columns exactly) -->
        <div class="note-grid-wrap">
          <table class="note-grid">
            <thead>
              <tr>
                <th style="min-width:220px">Account Name</th>
                <th class="text-end" style="width:108px">Taxable Amt</th>
                <th class="text-end" style="width:62px">SGST%</th>
                <th class="text-end" style="width:88px">SGST</th>
                <th class="text-end" style="width:62px">CGST%</th>
                <th class="text-end" style="width:88px">CGST</th>
                <th class="text-end" style="width:62px">IGST%</th>
                <th class="text-end" style="width:88px">IGST</th>
                <th class="text-end" style="width:110px">{{ isCreditNote ? 'Credit Amt' : 'Debit Amt' }}</th>
                <th style="min-width:155px">Narration</th>
                <th style="width:82px">Against</th>
                <th style="width:92px">Linked</th>
                <th style="width:85px">HSN Code</th>
                <th style="width:36px" *ngIf="!viewOnly"></th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let line of lines; let i = index" [class.selected-row]="selectedLine === i" (click)="selectedLine = i">
                <td>
                  <app-account-picker
                    [accounts]="accounts"
                    [(selectedId)]="line.AccountID"
                    [compact]="true"
                    [preferMgCodes]="[17, 19, 21, 31, 18, 20, 22, 32, 23, 24, 7]"
                    [disabled]="viewOnly"
                    placeholder="Type ledger name...">
                  </app-account-picker>
                </td>
                <td><input type="number" class="text-end" [(ngModel)]="line.TaxableAmount" (input)="recalcLine(line)" step="0.01" [readonly]="viewOnly" /></td>
                <td><input type="number" class="text-end" [(ngModel)]="line.SGSTPercent" (input)="recalcLine(line)" step="0.5" [readonly]="viewOnly || !isLocal" /></td>
                <td><input type="number" class="text-end" [(ngModel)]="line.SGSTAmount" (input)="recalcTotalOnly(line)" step="0.01" [readonly]="viewOnly || !isLocal" /></td>
                <td><input type="number" class="text-end" [(ngModel)]="line.CGSTPercent" (input)="recalcLine(line)" step="0.5" [readonly]="viewOnly || !isLocal" /></td>
                <td><input type="number" class="text-end" [(ngModel)]="line.CGSTAmount" (input)="recalcTotalOnly(line)" step="0.01" [readonly]="viewOnly || !isLocal" /></td>
                <td><input type="number" class="text-end" [(ngModel)]="line.IGSTPercent" (input)="recalcLine(line)" step="0.5" [readonly]="viewOnly || isLocal" /></td>
                <td><input type="number" class="text-end" [(ngModel)]="line.IGSTAmount" (input)="recalcTotalOnly(line)" step="0.01" [readonly]="viewOnly || isLocal" /></td>
                <td class="text-end fw-bold">{{ line.TotalAmount | number:'1.2-2' }}</td>
                <td><input type="text" [(ngModel)]="line.Narration" placeholder="Line narration" [readonly]="viewOnly" /></td>
                <td>
                  <select [(ngModel)]="line.AgainstRef" [disabled]="viewOnly">
                    <option value="None">None</option>
                    <option value="Bill">Bill</option>
                    <option value="New Ref">New Ref</option>
                  </select>
                </td>
                <td><input type="text" [(ngModel)]="line.LinkedBill" placeholder="Bill #" [readonly]="viewOnly" /></td>
                <td><input type="text" [(ngModel)]="line.HSNCode" placeholder="HSN" [readonly]="viewOnly" /></td>
                <td class="text-center" *ngIf="!viewOnly">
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
                    <span><strong>Total</strong></span>
                    <button *ngIf="!viewOnly" type="button" class="btn-add-line" (click)="addLine()">
                      <i class="bi bi-plus-circle"></i> Add Row
                    </button>
                  </div>
                </td>
                <td class="text-end fw-bold">{{ totalTaxable | number:'1.2-2' }}</td>
                <td></td>
                <td class="text-end fw-bold">{{ totalSGST | number:'1.2-2' }}</td>
                <td></td>
                <td class="text-end fw-bold">{{ totalCGST | number:'1.2-2' }}</td>
                <td></td>
                <td class="text-end fw-bold">{{ totalIGST | number:'1.2-2' }}</td>
                <td class="text-end fw-bold text-primary">{{ totalAmount | number:'1.2-2' }}</td>
                <td [attr.colspan]="viewOnly ? 4 : 5"></td>
              </tr>
            </tfoot>
          </table>
        </div>

        <!-- Bottom Linked Bill Reference Strip (matching screenshot cream area) -->
        <div class="note-linked-strip">
          <table class="linked-tbl">
            <thead>
              <tr>
                <th>Vch Type</th>
                <th>Vch No</th>
                <th>Vch Date</th>
                <th>Bill No</th>
                <th>Bill Date</th>
                <th class="text-end">Linked Amt</th>
              </tr>
            </thead>
            <tbody>
              <tr *ngIf="header.RefNo || header.BillNo">
                <td>{{ header.AgainstType }}</td>
                <td>{{ header.RefNo || '-' }}</td>
                <td>{{ header.RefDate || '-' }}</td>
                <td>{{ header.BillNo || '-' }}</td>
                <td>{{ header.BillDate || '-' }}</td>
                <td class="text-end">{{ totalAmount | number:'1.2-2' }}</td>
              </tr>
              <tr *ngIf="!header.RefNo && !header.BillNo">
                <td colspan="6" class="text-muted text-center">No bill linked. Enter Ref No / Bill No above to track reference.</td>
              </tr>
            </tbody>
          </table>
        </div>

        <div class="note-remarks" *ngIf="true">
          <label>Remarks / Overall Narration:</label>
          <input type="text" [(ngModel)]="header.Remarks" placeholder="Optional note remarks..." [readonly]="viewOnly" />
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .note-shell {
      background: #ffffff;
      border: 1px solid #cbd5e1;
      border-top: 2px solid #1d8fe1;
      border-radius: 6px;
      box-shadow: 0 1px 4px rgba(15, 23, 42, 0.05);
      overflow: hidden;
      font-size: 0.78rem;
    }
    .note-scope-strip {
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
    .note-type-tag {
      font-size: 0.72rem;
      font-weight: 800;
      padding: 2px 10px;
      border-radius: 999px;
    }
    .tag-cn { background: #0f2447; color: #ffffff; }
    .tag-dn { background: #dc2626; color: #ffffff; }

    .note-header {
      display: grid;
      grid-template-columns: 0.9fr 1.35fr 0.75fr 1.25fr;
      gap: 12px;
      padding: 12px 14px;
      background: #ffffff;
      border-bottom: 1px solid #e2e8f0;
      @media (max-width: 1180px) { grid-template-columns: 1fr 1fr; }
      @media (max-width: 720px) { grid-template-columns: 1fr; }
    }
    .nh-col { display: flex; flex-direction: column; gap: 6px; }
    .nh-row {
      display: grid;
      grid-template-columns: 98px 1fr;
      align-items: center;
      gap: 6px;
      label { margin: 0; font-size: 0.74rem; font-weight: 600; color: #0f2447; white-space: nowrap; }
      input, select {
        height: 28px;
        padding: 2px 7px;
        border: 1px solid #cbd5e1;
        border-radius: 4px;
        background: #ffffff;
        color: #0f172a;
        font-size: 0.77rem;
        width: 100%;
        outline: none;
        &:focus { border-color: #1d8fe1; box-shadow: 0 0 0 2px rgba(29, 143, 225, 0.16); }
      }
      input[readonly] { background: #f8fafc; color: #475569; }
      .doc-highlight { background: #e0f2fe !important; border-color: #7dd3fc !important; color: #0f2447; font-weight: 700; }
    }
    .nh-pair {
      grid-template-columns: 52px 1fr auto 1fr;
      .w-auto { min-width: 36px; }
    }
    .note-grid-wrap {
      overflow-x: auto;
      background: #f8fafc;
      min-height: 240px;
      max-height: 420px;
    }
    .note-grid {
      width: 100%;
      border-collapse: collapse;
      background: #ffffff;
      th {
        position: sticky;
        top: 0;
        z-index: 2;
        background: #e8f1fb;
        border: 1px solid #cbd5e1;
        padding: 6px 6px;
        font-size: 0.74rem;
        font-weight: 700;
        color: #0f2447;
        white-space: nowrap;
      }
      td {
        border: 1px solid #e2e8f0;
        padding: 3px 4px;
        vertical-align: middle;
        input, select {
          width: 100%;
          height: 25px;
          border: none;
          outline: none;
          padding: 0 4px;
          font-size: 0.76rem;
          color: #0f172a;
          background: transparent;
          &:focus { background: #f0f9ff; border-radius: 3px; }
        }
      }
      tr:hover td { background: #f0f9ff; }
      tr.selected-row td { background: #e0f2fe; }
      tfoot td {
        position: sticky;
        bottom: 0;
        background: #f8fafc;
        border: 1px solid #cbd5e1;
        padding: 6px 6px;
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
    .note-linked-strip {
      background: #f8fafc;
      border-top: 1px solid #cbd5e1;
      padding: 10px 14px;
      min-height: 82px;
      overflow-x: auto;
    }
    .linked-tbl {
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
    .note-remarks {
      display: flex;
      align-items: center;
      gap: 10px;
      padding: 9px 14px;
      background: #ffffff;
      border-top: 1px solid #e2e8f0;
      label { font-weight: 600; color: #0f2447; margin: 0; white-space: nowrap; }
      input {
        flex: 1;
        height: 30px;
        border: 1px solid #cbd5e1;
        border-radius: 4px;
        padding: 2px 8px;
        font-size: 0.78rem;
        outline: none;
        &:focus { border-color: #1d8fe1; box-shadow: 0 0 0 2px rgba(29, 143, 225, 0.16); }
      }
    }
  `]
})
export class FinanceNoteComponent implements OnInit {
  noteType: 'CreditNote' | 'DebitNote' = 'CreditNote';
  notes: any[] = [];
  accounts: any[] = [];
  selectedRowId: number | null = null;
  currentNoteId: number | null = null;
  selectedLine = 0;

  showForm = false;
  viewOnly = false;
  loading = false;
  error = '';
  success = '';
  returnUrl: string | null = null;

  reasons = [
    'Post sale discount',
    'Sales return',
    'Purchase return',
    'Correction in invoice',
    'Deficiency in services',
    'Change in POS',
    'Finalization of provisional assessment',
    'Rate / Quantity difference',
    'Others'
  ];

  header: any = this.emptyHeader();
  lines: NoteLineDraft[] = [this.emptyLine()];

  gridColumns: DssGridColumn[] = [
    { key: 'NoteNo', label: 'Note No', width: '130px' },
    { key: 'NoteDate', label: 'Date', type: 'date', width: '105px' },
    { key: 'AgainstType', label: 'Against', type: 'badge', width: '95px' },
    { key: 'AccountName', label: 'Party Account', width: '215px' },
    { key: 'Reason', label: 'Reason', width: '160px' },
    { key: 'TaxableAmount', label: 'Taxable (₹)', type: 'currency', width: '115px' },
    { key: 'NetAmount', label: 'Net Amt (₹)', type: 'currency', width: '120px' },
    { key: 'BranchName', label: 'Branch', width: '105px' },
    { key: 'YearCode', label: 'Year', width: '90px' },
    { key: 'Status', label: 'Status', type: 'status', width: '85px' }
  ];

  constructor(
    private noteService: FinanceNoteService,
    private accountService: AccountInfoService,
    private route: ActivatedRoute,
    private router: Router,
    public workspaceCtx: WorkspaceContextService
  ) {}

  get isCreditNote(): boolean { return this.noteType === 'CreditNote'; }
  get isLocal(): boolean { return (this.header.PartyType || 'Local') !== 'Interstate'; }
  get totalTaxable(): number { return this.r2(this.lines.reduce((s, l) => s + Number(l.TaxableAmount || 0), 0)); }
  get totalSGST(): number { return this.r2(this.lines.reduce((s, l) => s + Number(l.SGSTAmount || 0), 0)); }
  get totalCGST(): number { return this.r2(this.lines.reduce((s, l) => s + Number(l.CGSTAmount || 0), 0)); }
  get totalIGST(): number { return this.r2(this.lines.reduce((s, l) => s + Number(l.IGSTAmount || 0), 0)); }
  get totalAmount(): number { return this.r2(this.lines.reduce((s, l) => s + Number(l.TotalAmount || 0), 0)); }

  private r2(n: number): number { return Number((Number(n) || 0).toFixed(2)); }

  ngOnInit(): void {
    this.route.data.subscribe(data => {
      this.noteType = data['noteType'] === 'DebitNote' ? 'DebitNote' : 'CreditNote';
      this.showForm = false;
      this.loadNotes();
    });
    this.accountService.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });

    const qp = this.route.snapshot.queryParamMap;
    this.returnUrl = qp.get('returnUrl');
    const openId = Number(qp.get('openId'));
    if (openId > 0) this.viewNote({ NoteID: openId });
  }

  emptyHeader() {
    const today = new Date().toISOString().slice(0, 10);
    return {
      NoteType: this.noteType,
      NoteNo: '',
      DocNo: '',
      NoteDate: today,
      AgainstType: this.noteType === 'DebitNote' ? 'Purchase' : 'Purchase',
      AccountID: '',
      Reason: 'Post sale discount',
      MemoNo: '',
      TaxType: 'GST',
      GSTRegType: 'Regular',
      PartyType: 'Local',
      RefNo: '',
      RefDate: '',
      BillNo: '',
      BillDate: '',
      EInvoiceIRN: '',
      EInvoiceAckNo: '',
      Remarks: ''
    };
  }

  emptyLine(): NoteLineDraft {
    return {
      AccountID: '',
      TaxableAmount: 0,
      SGSTPercent: this.isLocal ? 9 : 0,
      SGSTAmount: 0,
      CGSTPercent: this.isLocal ? 9 : 0,
      CGSTAmount: 0,
      IGSTPercent: this.isLocal ? 0 : 18,
      IGSTAmount: 0,
      TotalAmount: 0,
      Narration: '',
      AgainstRef: 'None',
      LinkedBill: '',
      HSNCode: ''
    };
  }

  loadNotes(): void {
    this.loading = true;
    this.noteService.getAll(this.noteType).subscribe({
      next: (r) => { this.notes = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load notes'; this.loading = false; }
    });
  }

  startNew(): void {
    this.viewOnly = false;
    this.currentNoteId = null;
    this.header = this.emptyHeader();
    this.lines = [this.emptyLine()];
    this.selectedLine = 0;
    this.error = '';
    this.showForm = true;
    this.noteService.getNextNo(this.noteType).subscribe({
      next: (r) => {
        const no = r.data?.NoteNo || '';
        this.header.NoteNo = no;
        this.header.DocNo = no;
      }
    });
  }

  onPartyTypeChange(): void {
    for (const l of this.lines) {
      if (this.isLocal) {
        const rate = l.IGSTPercent || (l.SGSTPercent + l.CGSTPercent) || 18;
        l.SGSTPercent = this.r2(rate / 2);
        l.CGSTPercent = this.r2(rate / 2);
        l.IGSTPercent = 0;
      } else {
        const rate = (l.SGSTPercent + l.CGSTPercent) || l.IGSTPercent || 18;
        l.SGSTPercent = 0;
        l.CGSTPercent = 0;
        l.IGSTPercent = rate;
      }
      this.recalcLine(l);
    }
  }

  recalcLine(l: NoteLineDraft): void {
    const t = Number(l.TaxableAmount || 0);
    if (this.isLocal) {
      l.SGSTAmount = this.r2(t * Number(l.SGSTPercent || 0) / 100);
      l.CGSTAmount = this.r2(t * Number(l.CGSTPercent || 0) / 100);
      l.IGSTAmount = 0;
    } else {
      l.SGSTAmount = 0;
      l.CGSTAmount = 0;
      l.IGSTAmount = this.r2(t * Number(l.IGSTPercent || 0) / 100);
    }
    this.recalcTotalOnly(l);
  }

  recalcTotalOnly(l: NoteLineDraft): void {
    l.TotalAmount = this.r2(Number(l.TaxableAmount || 0) + Number(l.SGSTAmount || 0) + Number(l.CGSTAmount || 0) + Number(l.IGSTAmount || 0));
  }

  addLine(): void {
    this.lines.push(this.emptyLine());
    this.selectedLine = this.lines.length - 1;
  }

  removeLine(i: number): void {
    if (this.lines.length <= 1) return;
    this.lines.splice(i, 1);
    this.selectedLine = Math.max(0, Math.min(this.selectedLine, this.lines.length - 1));
  }

  viewNote(row: any): void {
    this.loading = true;
    this.noteService.getById(row.NoteID).subscribe({
      next: (r) => {
        const d = r.data;
        const isLocked = ['Completed', 'Closed', 'Converted', 'Cancelled'].includes(String(d.Status || '').trim());
        this.viewOnly = isLocked;
        this.currentNoteId = isLocked ? null : Number(d.NoteID);
        this.header = {
          ...this.emptyHeader(),
          ...d,
          NoteDate: d.NoteDate ? String(d.NoteDate).slice(0, 10) : '',
          RefDate: d.RefDate ? String(d.RefDate).slice(0, 10) : '',
          BillDate: d.BillDate ? String(d.BillDate).slice(0, 10) : ''
        };
        this.lines = (d.items || []).map((it: any) => ({
          AccountID: it.AccountID,
          TaxableAmount: Number(it.TaxableAmount || 0),
          SGSTPercent: Number(it.SGSTPercent || 0),
          SGSTAmount: Number(it.SGSTAmount || 0),
          CGSTPercent: Number(it.CGSTPercent || 0),
          CGSTAmount: Number(it.CGSTAmount || 0),
          IGSTPercent: Number(it.IGSTPercent || 0),
          IGSTAmount: Number(it.IGSTAmount || 0),
          TotalAmount: Number(it.TotalAmount || 0),
          Narration: it.Narration || '',
          AgainstRef: it.AgainstRef || 'None',
          LinkedBill: it.LinkedBill || '',
          HSNCode: it.HSNCode || ''
        }));
        if (this.lines.length === 0) this.lines = [this.emptyLine()];
        this.loading = false;
        this.showForm = true;
      },
      error: (e) => { this.error = e.error?.message || 'Failed to load note'; this.loading = false; }
    });
  }

  onSubmit(): void {
    if (!this.header.AccountID) { this.error = 'Please select Party Account Name.'; return; }
    const filled = this.lines.filter(l => l.AccountID && Number(l.TotalAmount || 0) > 0);
    if (filled.length === 0) { this.error = 'Please add at least one account row with an amount.'; return; }
    this.loading = true;
    this.error = '';
    const payload = { ...this.header, NoteType: this.noteType, items: filled };
    (this.currentNoteId ? this.noteService.update(this.currentNoteId, payload) : this.noteService.create(payload)).subscribe({
      next: (r) => {
        this.success = r.message || 'Note saved!';
        this.loading = false;
        this.closeForm();
        this.loadNotes();
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving note'; this.loading = false; }
    });
  }

  deleteNote(id: number): void {
    const label = this.isCreditNote ? 'Credit Note' : 'Debit Note';
    if (!confirm(`Delete this ${label}? Linked accounting voucher will be reversed.`)) return;
    this.noteService.delete(id).subscribe({
      next: () => { this.success = `${label} deleted & voucher reversed`; this.loadNotes(); setTimeout(() => this.success = '', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error deleting note'; }
    });
  }

  closeForm(): void {
    if (this.returnUrl) { this.router.navigateByUrl(this.returnUrl); return; }
    this.showForm = false;
    this.viewOnly = false;
    this.currentNoteId = null;
    this.selectedRowId = null;
  }

  onPrint(): void { window.print(); }
}
