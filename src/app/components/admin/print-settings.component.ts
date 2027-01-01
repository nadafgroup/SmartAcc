import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { GstConfigService } from '../../services/gst-config.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-print-settings',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-printer"></i> Voucher Print Profiles</h4>
          <div class="d-flex gap-2">
            <button type="button" class="btn btn-sm" style="background:#0d9488;color:#fff;border-radius:6px;padding:7px 14px;border:none;" (click)="addRow()">
              <i class="bi bi-plus-circle"></i> Add Profile
            </button>
            <button type="button" class="btn btn-primary-gradient" style="height:36px;" [disabled]="saving" (click)="save()">
              <i class="bi bi-floppy"></i> {{ saving ? 'Saving...' : 'Save to User Profile' }}
            </button>
          </div>
        </div>

        <div class="card-body">
          <div class="table-responsive">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Voucher</th>
                  <th>Bill Type</th>
                  <th>Tax Type</th>
                  <th>Template</th>
                  <th>Printer</th>
                  <th style="width:90px">Paper</th>
                  <th class="text-center">Landscape</th>
                  <th class="text-center">Prompt</th>
                  <th class="text-center">Preview</th>
                  <th style="width:72px">Copies</th>
                  <th style="width:46px"></th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let row of rows">
                  <td>
                    <select class="form-select form-select-sm" [(ngModel)]="row.VoucherType">
                      <option *ngFor="let vt of voucherTypes" [value]="vt">{{ vt }}</option>
                    </select>
                  </td>
                  <td><input class="form-control form-control-sm" [(ngModel)]="row.BillType" /></td>
                  <td>
                    <select class="form-select form-select-sm" [(ngModel)]="row.TaxType">
                      <option value="GST">GST</option><option value="IGST">IGST</option><option value="Exempt">Exempt</option>
                    </select>
                  </td>
                  <td><input class="form-control form-control-sm" [(ngModel)]="row.TemplateName" /></td>
                  <td><input class="form-control form-control-sm" [(ngModel)]="row.PrinterName" /></td>
                  <td>
                    <select class="form-select form-select-sm" [(ngModel)]="row.PaperSize">
                      <option value="A4">A4</option><option value="A5">A5</option><option value="Thermal">Thermal</option>
                    </select>
                  </td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="row.IsLandscape" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="row.PromptPrint" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="row.ShowPreview" /></td>
                  <td><input type="number" class="form-control form-control-sm text-end" min="1" [(ngModel)]="row.Copies" /></td>
                  <td class="text-center">
                    <button type="button" class="btn-action btn-delete" (click)="removeRow(row)"><i class="bi bi-trash"></i></button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class PrintSettingsComponent implements OnInit {
  rows: any[] = [];
  voucherTypes = ['Sales Invoice', 'Delivery Challan', 'Sales Return', 'Purchase Order', 'Purchase Invoice', 'Purchase Return', 'Other Purchase', 'Other Sales', 'Receipt', 'Payment', 'Credit Note', 'Debit Note'];
  saving = false;
  error = '';
  success = '';

  constructor(private gst: GstConfigService) {}
  ngOnInit(): void { this.load(); }

  load(): void {
    this.gst.getPrintSettings().subscribe({
      next: (r) => this.rows = r.data || [],
      error: (e) => this.error = e.error?.message || 'Failed to load print profiles'
    });
  }

  addRow(): void {
    this.gst.addPrintSetting({ VoucherType: 'Sales Invoice', TaxType: 'GST', PaperSize: 'A4', Copies: 1 }).subscribe({
      next: (r) => { this.rows.push(r.data); this.success = 'Profile added'; setTimeout(() => this.success='', 2500); }
    });
  }

  save(): void {
    this.saving = true;
    this.gst.savePrintSettings(this.rows).subscribe({
      next: (r) => { this.rows = r.data; this.success = r.message || 'Saved!'; this.saving = false; setTimeout(() => this.success='', 3000); },
      error: (e) => { this.error = e.error?.message || 'Save failed'; this.saving = false; }
    });
  }

  removeRow(row: any): void {
    if (!confirm(`Delete print profile for ${row.VoucherType}?`)) return;
    this.gst.deletePrintSetting(row.PrintID).subscribe({
      next: () => { this.rows = this.rows.filter(r => r.PrintID !== row.PrintID); }
    });
  }
}
