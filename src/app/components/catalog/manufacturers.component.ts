import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-manufacturers',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Manufacturer Info"
        [rows]="rows"
        [columns]="cols"
        idKey="MfgID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Product Manufacturers / Brands"
        noticeText="Maintain manufacturer/company details (Short Name, Full Name, Address, Contact & MFMS Id) linked to Products."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.MfgID)"
        (rowSelect)="selectedId = $event.MfgID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Manufacturer Info" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Manufacturer</h5>
            <div class="row g-3">
              <div class="col-md-3"><label class="form-label">Short Name (Code) <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.MfgCode" placeholder="e.g., SYNGENTA" /></div>
              <div class="col-md-5"><label class="form-label">Full Name <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.MfgName" placeholder="Company full name" /></div>
              <div class="col-md-2"><label class="form-label">Alias</label><input type="text" class="form-control" [(ngModel)]="form.Alias" /></div>
              <div class="col-md-2"><label class="form-label">MFMS Id</label><input type="text" class="form-control" [(ngModel)]="form.MFMSCode" /></div>
              <div class="col-md-6"><label class="form-label">Address</label><input type="text" class="form-control" [(ngModel)]="form.Address" /></div>
              <div class="col-md-2"><label class="form-label">Phone No</label><input type="text" class="form-control" [(ngModel)]="form.Phone" /></div>
              <div class="col-md-2"><label class="form-label">E-Mail</label><input type="email" class="form-control" [(ngModel)]="form.Email" /></div>
              <div class="col-md-2"><label class="form-label">Website</label><input type="text" class="form-control" [(ngModel)]="form.Website" /></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class ManufacturersComponent implements OnInit {
  rows: any[] = [];
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = this.blank();

  cols: DssGridColumn[] = [
    { key: 'MfgCode', label: 'Short Name', width: '150px' },
    { key: 'MfgName', label: 'Company Name', width: '260px' },
    { key: 'Address', label: 'Address', width: '220px' },
    { key: 'Phone', label: 'Phone No', width: '130px' },
    { key: 'MFMSCode', label: 'MFMS Id', width: '110px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(private cat: ProductCatalogService) {}
  ngOnInit(): void { this.load(); }
  blank() { return { MfgCode: '', MfgName: '', Alias: '', Address: '', Phone: '', Email: '', Website: '', MFMSCode: '', IsActive: true }; }
  load(): void { this.loading = true; this.cat.getMfgAll().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.MfgID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  save(): void {
    if (!this.form.MfgCode?.trim() || !this.form.MfgName?.trim()) { this.error = 'Short Name and Full Name are required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.cat.updateMfg(this.editingId, this.form) : this.cat.createMfg(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving manufacturer'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Manufacturer?')) return;
    this.cat.deleteMfg(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
