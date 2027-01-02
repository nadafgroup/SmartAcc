import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { GstConfigService } from '../../services/gst-config.service';
import { AccountInfoService } from '../../services/account-info.service';
import { AccountPickerComponent } from '../../shared/account-picker/account-picker.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-system-config',
  standalone: true,
  imports: [CommonModule, FormsModule, AccountPickerComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-gear-wide-connected"></i> GST &amp; Accounting Configuration</h4>
          <button type="button" class="btn btn-primary-gradient" style="height:36px;" [disabled]="saving" (click)="save()">
            <i class="bi bi-floppy"></i> {{ saving ? 'Updating...' : 'Update Configuration' }}
          </button>
        </div>

        <div class="card-body">
          <!-- General & GST Ledger Mapping -->
          <div class="cfg-box mb-3">
            <div class="cfg-title">General &amp; GST Ledger Accounts</div>
            <div class="row g-2">
              <div class="col-lg-4 col-md-6">
                <div class="cfg-row"><label>Depreciation A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.DepreciationAccountID ?? ''" (selectedIdChange)="cfg.DepreciationAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>Stock Transfer A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.StockTransferAccountID ?? ''" (selectedIdChange)="cfg.StockTransferAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>Default SAC Code</label><input class="form-control" [(ngModel)]="cfg.DefaultSACCode" placeholder="998313" /></div>
                <div class="cfg-row"><label>Default GST %</label><input type="number" class="form-control text-end" [(ngModel)]="cfg.DefaultGSTPercent" step="0.5" /></div>
              </div>
              <div class="col-lg-4 col-md-6">
                <div class="cfg-row"><label>SGST A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SGSTAccountID ?? ''" (selectedIdChange)="cfg.SGSTAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>CGST A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.CGSTAccountID ?? ''" (selectedIdChange)="cfg.CGSTAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>IGST A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.IGSTAccountID ?? ''" (selectedIdChange)="cfg.IGSTAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>ITC Not Eligible</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.ITCNotEligibleAccountID ?? ''" (selectedIdChange)="cfg.ITCNotEligibleAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
              </div>
              <div class="col-lg-4 col-md-6">
                <div class="cfg-row"><label>SGST-RCM A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SGSTRCMAccountID ?? ''" (selectedIdChange)="cfg.SGSTRCMAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>CGST-RCM A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.CGSTRCMAccountID ?? ''" (selectedIdChange)="cfg.CGSTRCMAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>IGST-RCM A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.IGSTRCMAccountID ?? ''" (selectedIdChange)="cfg.IGSTRCMAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>GST Input RCM A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.GSTInputRCMAccountID ?? ''" (selectedIdChange)="cfg.GSTInputRCMAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>Cess Account</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.CessAccountID ?? ''" (selectedIdChange)="cfg.CessAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
              </div>
            </div>

            <div class="row g-3 mt-1 pt-2 border-top">
              <div class="col-md-5">
                <div class="small fw-bold text-muted mb-1">Closing Stock Valuation</div>
                <div class="d-flex align-items-center gap-3 flex-wrap">
                  <select class="form-select" style="width:180px;" [(ngModel)]="cfg.ClosingStockType">
                    <option value="Last Purchase">Last Purchase</option>
                    <option value="Average Cost">Average Cost</option>
                    <option value="FIFO">FIFO</option>
                  </select>
                  <label class="form-check form-check-inline mb-0"><input class="form-check-input" type="radio" [value]="true" [(ngModel)]="cfg.ClosingStockAuto" name="csAuto" /> Auto</label>
                  <label class="form-check form-check-inline mb-0"><input class="form-check-input" type="radio" [value]="false" [(ngModel)]="cfg.ClosingStockAuto" name="csAuto" /> Manual</label>
                </div>
              </div>
              <div class="col-md-7">
                <div class="small fw-bold text-muted mb-1">Rounding Off</div>
                <div class="d-flex align-items-center gap-3 flex-wrap">
                  <div style="width:260px;"><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.RoundOffAccountID ?? ''" (selectedIdChange)="cfg.RoundOffAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                  <label class="form-check mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.RoundOffAuto" /> Auto</label>
                  <div class="d-inline-flex align-items-center gap-1"><span class="small fw-semibold">Mid Point</span><input type="number" class="form-control text-end" style="width:70px;" [(ngModel)]="cfg.RoundOffMidPoint" /></div>
                </div>
              </div>
            </div>

            <div class="mt-3 pt-2 border-top d-flex flex-wrap gap-4">
              <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.EnableGodownWise" /> Godown-Wise Stock</label>
              <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.ShowStockOnOutward" /> Show Stock Summary on Outward</label>
              <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.EnableBatchExpiry" /> Batch / Lot &amp; Expiry</label>
              <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.EnableCostCenter" /> Cost Center</label>
            </div>
          </div>

          <!-- Purchase & Sales Defaults -->
          <div class="row g-3 mb-3">
            <div class="col-lg-5">
              <div class="cfg-box h-100">
                <div class="cfg-title">Purchase Defaults &amp; TDS</div>
                <div class="cfg-row"><label>Debit Note A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.PurDebitNoteAccountID ?? ''" (selectedIdChange)="cfg.PurDebitNoteAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>Rebate A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.PurRebateAccountID ?? ''" (selectedIdChange)="cfg.PurRebateAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>P &amp; F A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.PurPFAccountID ?? ''" (selectedIdChange)="cfg.PurPFAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>Freight A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.PurFreightAccountID ?? ''" (selectedIdChange)="cfg.PurFreightAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>TCS Receivable</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.PurTCSReceivableAccountID ?? ''" (selectedIdChange)="cfg.PurTCSReceivableAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="cfg-row"><label>TDS Payable</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.PurTDSPayableAccountID ?? ''" (selectedIdChange)="cfg.PurTDSPayableAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                <div class="row g-2 mt-1">
                  <div class="col-7"><label class="small fw-bold">TDS Limit (₹)</label><input type="number" class="form-control text-end" [(ngModel)]="cfg.PurTDSLimit" /></div>
                  <div class="col-5"><label class="small fw-bold">TDS Rate %</label><input type="number" class="form-control text-end" step="0.01" [(ngModel)]="cfg.PurTDSRate" /></div>
                </div>
              </div>
            </div>

            <div class="col-lg-7">
              <div class="cfg-box h-100">
                <div class="cfg-title">Sales Defaults &amp; TCS Criteria</div>
                <div class="row g-3">
                  <div class="col-md-7">
                    <div class="cfg-row"><label>Credit / Debit Note</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SalDebitNoteAccountID ?? ''" (selectedIdChange)="cfg.SalDebitNoteAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                    <div class="cfg-row"><label>Rebate A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SalRebateAccountID ?? ''" (selectedIdChange)="cfg.SalRebateAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                    <div class="cfg-row"><label>P &amp; F A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SalPFAccountID ?? ''" (selectedIdChange)="cfg.SalPFAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                    <div class="cfg-row"><label>Freight A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SalFreightAccountID ?? ''" (selectedIdChange)="cfg.SalFreightAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                    <div class="cfg-row"><label>TCS Payable</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="cfg.SalTCSPayableAccountID ?? ''" (selectedIdChange)="cfg.SalTCSPayableAccountID = $event === '' ? null : $event" placeholder="Search account..."></app-account-picker></div>
                  </div>
                  <div class="col-md-5">
                    <div class="p-2 rounded border bg-light">
                      <div class="small fw-bold mb-2 text-primary">TCS Criteria</div>
                      <label class="small fw-semibold">Criteria</label>
                      <select class="form-select mb-2" [(ngModel)]="cfg.SalTCSCriteria">
                        <option value="Sales Invoice">Sales Invoice</option>
                        <option value="Receipt Basis">Receipt Basis</option>
                      </select>
                      <label class="small fw-semibold">TCS Limit (₹)</label>
                      <input type="number" class="form-control text-end mb-2" [(ngModel)]="cfg.SalTCSLimit" />
                      <label class="small fw-semibold">TCS With PAN %</label>
                      <input type="number" class="form-control text-end mb-2" step="0.01" [(ngModel)]="cfg.SalTCSWithPAN" />
                      <label class="small fw-semibold">TCS W/O PAN %</label>
                      <input type="number" class="form-control text-end" step="0.01" [(ngModel)]="cfg.SalTCSWithoutPAN" />
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Billing Options -->
          <div class="cfg-box">
            <div class="cfg-title">Billing Options</div>
            <div class="row g-3 align-items-center">
              <div class="col-md-5 d-flex flex-wrap gap-3">
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.RateInDC" /> Rate in D.C.</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.SalesRateNegotiable" /> Sales Rate Negotiable</label>
                <div class="d-inline-flex align-items-center gap-2"><span class="small fw-bold">Max Rate %</span><input type="number" class="form-control text-end" style="width:80px;" [(ngModel)]="cfg.MaxRatePercent" /></div>
              </div>
              <div class="col-md-7 d-flex flex-wrap gap-3">
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.BillDeptWise" /> Dept. Wise</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.BillGroupWise" /> Group Wise</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.BillClientWiseDept" /> Client-Wise Dept.</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.BillBookWise" /> Bill No (Book Wise)</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.BillCashCredit" /> Cash / Credit</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="cfg.SalesRateInclGST" /> Sales Rate Incl. GST</label>
              </div>
              <div class="col-12 small text-muted pt-1">
                <i class="bi bi-info-circle"></i>
                <strong>Dept. Wise</strong> adds Department selector &amp; FY numbering (e.g. <code>R-PINV-0001</code>) on Purchase Inward/Invoice/Return/Other and Sales Challan/Invoice/Return/Other (not Purchase Order, Sales Quotation, Sales Order, or Finance).
                <strong>Group Wise</strong> adds Product Group selector, item filtering &amp; numbering (e.g. <code>R-F-SINV-0001</code>) <em>only</em> on Sales Invoice &amp; Sales Return.
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .cfg-box { background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 10px; padding: 14px 16px; }
    .cfg-title { font-size: 0.84rem; font-weight: 800; color: #0f766e; text-transform: uppercase; letter-spacing: 0.04em; margin-bottom: 10px; border-bottom: 1px solid #e2e8f0; padding-bottom: 6px; }
    .cfg-row { display: grid; grid-template-columns: 128px 1fr; align-items: center; gap: 8px; margin-bottom: 6px; }
    .cfg-row label { font-size: 0.78rem; font-weight: 600; color: #334155; margin: 0; }
    .cfg-row .form-select, .cfg-row .form-control { height: 32px; font-size: 0.8rem; padding: 2px 8px; }
  `]
})
export class SystemConfigComponent implements OnInit {
  cfg: any = {};
  accounts: any[] = [];
  saving = false;
  error = '';
  success = '';

  constructor(private gst: GstConfigService, private acc: AccountInfoService) {}

  ngOnInit(): void {
    this.acc.getAccounts().subscribe({ next: (r) => this.accounts = r.data || [] });
    this.gst.getSystemConfig().subscribe({
      next: (r) => this.cfg = r.data || {},
      error: (e) => this.error = e.error?.message || 'Failed to load configuration'
    });
  }

  save(): void {
    this.saving = true;
    this.error = '';
    this.gst.saveSystemConfig(this.cfg).subscribe({
      next: (r) => {
        this.cfg = r.data;
        this.success = r.message || 'Configuration saved!';
        this.saving = false;
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Save failed'; this.saving = false; }
    });
  }
}
