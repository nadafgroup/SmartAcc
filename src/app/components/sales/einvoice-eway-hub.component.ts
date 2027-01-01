import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { GstConfigService } from '../../services/gst-config.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-einvoice-eway-hub',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-qr-code-scan"></i> E-Invoice (IRN) &amp; E-Way Bill Compliance Hub</h4>
          <button type="button" class="btn btn-sm" style="background:#1d8fe1;color:#fff;border-radius:6px;padding:7px 14px;border:none;" (click)="load()">
            <i class="bi bi-arrow-repeat"></i> Refresh
          </button>
        </div>

        <div class="card-body">
          <div class="alert alert-info py-2 small mb-3">
            <i class="bi bi-info-circle-fill"></i>
            Running in <strong>Sandbox / Offline NIC JSON Mode</strong> (switchable in <em>Administration → Application Settings</em>).
            Generates compliant <strong>NIC v1.1 E-Invoice JSON</strong>, 64-char SHA-256 IRN, 15-digit Ack No., and <strong>E-Way Bill JSON</strong> with Rule 138 validity (200 km/day).
          </div>

          <div class="table-responsive">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Invoice No</th>
                  <th>Date</th>
                  <th>Customer</th>
                  <th>GSTIN</th>
                  <th class="text-end">Amount (₹)</th>
                  <th>E-Invoice Status</th>
                  <th>IRN / Ack No.</th>
                  <th>E-Way Bill</th>
                  <th class="text-center" style="width:260px">Actions</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let inv of invoices">
                  <td><strong>{{ inv.InvoiceNo }}</strong></td>
                  <td class="text-nowrap">{{ inv.InvoiceDate }}</td>
                  <td>{{ inv.CustomerName }}</td>
                  <td><code>{{ inv.GSTNo || 'URP' }}</code></td>
                  <td class="text-end fw-bold">₹{{ inv.NetAmount | number:'1.2-2' }}</td>
                  <td>
                    <span class="badge"
                          [class.bg-success]="inv.EInvoiceStatus === 'Generated'"
                          [class.bg-danger]="inv.EInvoiceStatus === 'Cancelled'"
                          [class.bg-secondary]="inv.EInvoiceStatus !== 'Generated' && inv.EInvoiceStatus !== 'Cancelled'">
                      {{ inv.EInvoiceStatus || 'Pending' }}
                    </span>
                  </td>
                  <td class="small">
                    <div *ngIf="inv.EInvoiceIRN" class="text-truncate" style="max-width:160px;" [title]="inv.EInvoiceIRN">
                      <strong>IRN:</strong> <code>{{ inv.EInvoiceIRN }}</code>
                    </div>
                    <div *ngIf="inv.EInvoiceAckNo"><strong>Ack:</strong> {{ inv.EInvoiceAckNo }}</div>
                    <span *ngIf="!inv.EInvoiceIRN" class="text-muted">—</span>
                  </td>
                  <td class="small">
                    <div *ngIf="inv.EWayBillNo"><strong>{{ inv.EWayBillNo }}</strong></div>
                    <div *ngIf="inv.EWayValidUpto" class="text-muted">Upto: {{ inv.EWayValidUpto | date:'dd/MM/yy' }}</div>
                    <span *ngIf="!inv.EWayBillNo" class="text-muted">—</span>
                  </td>
                  <td class="text-center">
                    <div class="d-flex justify-content-center flex-wrap gap-1">
                      <button *ngIf="inv.EInvoiceStatus !== 'Generated'" type="button" class="btn btn-sm btn-success" (click)="genIRN(inv)" title="Generate IRN">
                        <i class="bi bi-qr-code"></i> IRN
                      </button>
                      <button *ngIf="inv.EInvoiceStatus === 'Generated'" type="button" class="btn btn-sm btn-outline-danger" (click)="cancelIRN(inv)" title="Cancel IRN">
                        <i class="bi bi-x-circle"></i>
                      </button>
                      <a class="btn btn-sm btn-outline-primary" [href]="gst.getEInvoiceJsonUrl(inv.SaleID)" download title="Download NIC E-Invoice JSON">
                        <i class="bi bi-filetype-json"></i>
                      </a>
                      <button type="button" class="btn btn-sm" style="background:#0d9488;color:#fff;" (click)="openEWayModal(inv)">
                        <i class="bi bi-truck"></i> e-Way
                      </button>
                    </div>
                  </td>
                </tr>
                <tr *ngIf="invoices.length === 0">
                  <td colspan="9" class="text-center py-4 text-muted">No Sales Invoices yet. Create a Sales Invoice first to generate E-Invoice IRN or E-Way Bill.</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>

    <!-- E-Way Bill Modal (Exact match to screenshot 5) -->
    <div class="ew-backdrop" *ngIf="showEWay" (click)="showEWay=false">
      <div class="ew-modal" (click)="$event.stopPropagation()">
        <div class="ew-header">
          <h5 class="mb-0"><i class="bi bi-truck"></i> e-Way Bill — {{ eway.DocNo }}</h5>
          <button type="button" class="btn-close" (click)="showEWay=false"></button>
        </div>

        <div class="ew-body">
          <div class="row g-3">
            <div class="col-md-5">
              <div class="p-3 rounded border bg-light h-100 d-flex flex-column justify-content-center">
                <label class="form-label fw-bold">Distance (km) <span class="text-danger">*</span></label>
                <input type="number" class="form-control form-control-lg text-end" [(ngModel)]="eway.DistanceKm" min="1" placeholder="e.g., 120" />
                <small class="text-muted mt-2">
                  Auto validity: <strong>{{ calcValidDays }} day(s)</strong> (200 km / day per GST Rule 138)
                </small>
                <div *ngIf="eway.IRN" class="mt-3 p-2 bg-white border rounded small">
                  <strong>Linked IRN:</strong><br /><code class="text-break">{{ eway.IRN }}</code>
                </div>
              </div>
            </div>

            <div class="col-md-7">
              <div class="row g-2">
                <div class="col-12">
                  <label class="form-label small fw-bold mb-1">Transporter Name</label>
                  <input type="text" class="form-control" [(ngModel)]="eway.Transporter" placeholder="e.g., VRL Logistics" />
                </div>
                <div class="col-12">
                  <label class="form-label small fw-bold mb-1">Transporter ID (GSTIN)</label>
                  <input type="text" class="form-control" [(ngModel)]="eway.TransporterID" placeholder="27AAHCV0000A1Z1" />
                </div>
                <div class="col-md-7">
                  <label class="form-label small fw-bold mb-1">L.R. No.</label>
                  <input type="text" class="form-control" [(ngModel)]="eway.LRNo" placeholder="LR-12345" />
                </div>
                <div class="col-md-5">
                  <label class="form-label small fw-bold mb-1">L.R. Date</label>
                  <input type="date" class="form-control" [(ngModel)]="eway.LRDate" />
                </div>
                <div class="col-12">
                  <label class="form-label small fw-bold mb-1">Truck / Vehicle No.</label>
                  <input type="text" class="form-control" [(ngModel)]="eway.VehicleNo" placeholder="MH-12-AB-1234" />
                </div>
              </div>
            </div>
          </div>

          <hr />

          <div class="row g-2">
            <div class="col-md-4">
              <label class="form-label small fw-bold mb-1">E-Way Bill No.</label>
              <input type="text" class="form-control fw-bold" [(ngModel)]="eway.EWayBillNo" placeholder="Auto on Generate" />
            </div>
            <div class="col-md-4">
              <label class="form-label small fw-bold mb-1">Bill Date</label>
              <input type="datetime-local" class="form-control" [(ngModel)]="eway.BillDate" />
            </div>
            <div class="col-md-4">
              <label class="form-label small fw-bold mb-1">Valid Upto Date</label>
              <input type="datetime-local" class="form-control" [(ngModel)]="eway.ValidUptoDate" readonly />
            </div>
          </div>
        </div>

        <div class="ew-footer">
          <a *ngIf="ewaySaved" class="btn btn-outline-primary btn-sm" [href]="gst.getEWayJsonUrl(eway.DocType, eway.DocID)" download>
            <i class="bi bi-download"></i> Download JSON
          </a>
          <button type="button" class="btn btn-outline-secondary btn-sm" (click)="saveEWay('save')">Save Only</button>
          <button type="button" class="btn btn-info btn-sm text-white" [disabled]="!eway.IRN" (click)="saveEWay('by-irn')" title="Generate E-Way using IRN">
            <i class="bi bi-qr-code"></i> BY IRN
          </button>
          <button type="button" class="btn btn-sm" style="background:#0d9488;color:#fff;" (click)="saveEWay('generate')">
            <i class="bi bi-lightning-charge"></i> Online Execute
          </button>
          <button type="button" class="btn btn-light border btn-sm" (click)="showEWay=false">Close</button>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .ew-backdrop { position: fixed; inset: 0; background: rgba(15,23,42,0.55); z-index: 1060; display: flex; align-items: center; justify-content: center; padding: 20px; }
    .ew-modal { width: 100%; max-width: 780px; background: #fff; border-radius: 12px; overflow: hidden; box-shadow: 0 24px 60px rgba(0,0,0,0.3); }
    .ew-header { padding: 14px 20px; background: #f8fafc; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
    .ew-body { padding: 18px 20px; }
    .ew-footer { padding: 12px 20px; background: #f8fafc; border-top: 1px solid #e2e8f0; display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 8px; }
  `]
})
export class EInvoiceEWayHubComponent implements OnInit {
  invoices: any[] = [];
  showEWay = false;
  ewaySaved = false;
  eway: any = {};
  error = '';
  success = '';

  constructor(public gst: GstConfigService) {}
  ngOnInit(): void { this.load(); }

  get calcValidDays(): number {
    return Math.max(1, Math.ceil((Number(this.eway.DistanceKm) || 1) / 200));
  }

  load(): void {
    this.gst.getGstOverview().subscribe({
      next: (r) => this.invoices = r.data?.invoices || [],
      error: (e) => this.error = e.error?.message || 'Failed to load GST overview'
    });
  }

  genIRN(inv: any): void {
    this.gst.generateEInvoice(inv.SaleID).subscribe({
      next: (r) => { this.success = r.message; this.load(); setTimeout(() => this.success='', 3500); },
      error: (e) => this.error = e.error?.message || 'Failed to generate IRN'
    });
  }

  cancelIRN(inv: any): void {
    const reason = prompt('Enter cancellation reason for IRN:', 'Data entry error');
    if (reason === null) return;
    this.gst.cancelEInvoice(inv.SaleID, reason).subscribe({
      next: (r) => { this.success = r.message; this.load(); setTimeout(() => this.success='', 3500); },
      error: (e) => this.error = e.error?.message || 'Failed to cancel IRN'
    });
  }

  openEWayModal(inv: any): void {
    this.ewaySaved = false;
    const nowLocal = new Date(Date.now() - new Date().getTimezoneOffset() * 60000).toISOString().slice(0, 16);
    this.eway = {
      DocType: 'SalesInvoice', DocID: inv.SaleID, DocNo: inv.InvoiceNo,
      IRN: inv.EInvoiceIRN || '', DistanceKm: 100,
      Transporter: '', TransporterID: '', LRNo: '', LRDate: '', VehicleNo: '',
      EWayBillNo: inv.EWayBillNo || '', BillDate: nowLocal, ValidUptoDate: ''
    };
    this.gst.getEWayBill('SalesInvoice', inv.SaleID).subscribe({
      next: (r) => {
        if (r.data) {
          const d = r.data;
          this.ewaySaved = true;
          this.eway = {
            ...this.eway,
            DistanceKm: d.DistanceKm || 100,
            Transporter: d.Transporter || '',
            TransporterID: d.TransporterID || '',
            LRNo: d.LRNo || '',
            LRDate: d.LRDate ? String(d.LRDate).slice(0, 10) : '',
            VehicleNo: d.VehicleNo || '',
            EWayBillNo: d.EWayBillNo || '',
            BillDate: d.BillDate ? new Date(d.BillDate).toISOString().slice(0, 16) : nowLocal,
            ValidUptoDate: d.ValidUptoDate ? new Date(d.ValidUptoDate).toISOString().slice(0, 16) : ''
          };
        }
        this.showEWay = true;
      }
    });
  }

  saveEWay(mode: 'save' | 'generate' | 'by-irn'): void {
    this.gst.saveEWayBill({ ...this.eway, mode }).subscribe({
      next: (r) => {
        this.ewaySaved = true;
        this.eway.EWayBillNo = r.data.EWayBillNo || '';
        this.eway.ValidUptoDate = r.data.ValidUptoDate ? new Date(r.data.ValidUptoDate).toISOString().slice(0, 16) : '';
        this.success = r.message;
        this.load();
        setTimeout(() => this.success='', 3500);
      },
      error: (e) => this.error = e.error?.message || 'E-Way save failed'
    });
  }
}
