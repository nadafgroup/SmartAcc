import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-hsn-master',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="HSN / SAC Master"
        [rows]="rows"
        [columns]="cols"
        idKey="HsnID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="GST HSN / SAC Classification"
        noticeText="Defines default Regular & Composition GST rates (SGST/CGST/IGST) per HSN/SAC code for GSTR-1 HSN summary reporting."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.HsnID)"
        (rowSelect)="selectedId = $event.HsnID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="HSN / SAC Master" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} HSN / SAC</h5>
            <div class="row g-3">
              <div class="col-md-3">
                <label class="form-label">HSN / SAC Code <span class="text-danger">*</span></label>
                <input type="text" class="form-control" [(ngModel)]="form.HSNCode" placeholder="e.g., 380891" />
              </div>
              <div class="col-md-9">
                <label class="form-label">Description</label>
                <input type="text" class="form-control" [(ngModel)]="form.Description" placeholder="Goods or service description" />
              </div>
              <div class="col-md-3">
                <label class="form-label">GST Regular %</label>
                <input type="number" class="form-control text-end" [(ngModel)]="form.GSTRate" (ngModelChange)="syncSplit('reg')" step="0.5" />
              </div>
              <div class="col-md-3"><label class="form-label">SGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.SGSTRate" step="0.25" /></div>
              <div class="col-md-3"><label class="form-label">CGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.CGSTRate" step="0.25" /></div>
              <div class="col-md-3"><label class="form-label">IGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.IGSTRate" step="0.5" /></div>

              <div class="col-md-3">
                <label class="form-label">GST Composition %</label>
                <input type="number" class="form-control text-end" [(ngModel)]="form.CompGSTRate" (ngModelChange)="syncSplit('cmp')" step="0.5" />
              </div>
              <div class="col-md-3"><label class="form-label">Comp SGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.CompSGSTRate" step="0.25" /></div>
              <div class="col-md-3"><label class="form-label">Comp CGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.CompCGSTRate" step="0.25" /></div>
              <div class="col-md-3"><label class="form-label">Comp IGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.CompIGSTRate" step="0.5" /></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class HsnMasterComponent implements OnInit {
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
    { key: 'HSNCode', label: 'HSN / SAC', width: '130px' },
    { key: 'Description', label: 'Description', width: '320px' },
    { key: 'GSTRate', label: 'GST %', width: '80px', align: 'right' },
    { key: 'SGSTRate', label: 'SGST %', width: '80px', align: 'right' },
    { key: 'CGSTRate', label: 'CGST %', width: '80px', align: 'right' },
    { key: 'IGSTRate', label: 'IGST %', width: '80px', align: 'right' },
    { key: 'CompGSTRate', label: 'Comp %', width: '85px', align: 'right' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(private cat: ProductCatalogService) {}
  ngOnInit(): void { this.load(); }
  blank() { return { HSNCode: '', Description: '', GSTRate: 18, SGSTRate: 9, CGSTRate: 9, IGSTRate: 18, CompGSTRate: 0, CompSGSTRate: 0, CompCGSTRate: 0, CompIGSTRate: 0, IsActive: true }; }
  load(): void { this.loading = true; this.cat.getHsnAll().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.HsnID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  syncSplit(mode: 'reg' | 'cmp'): void {
    if (mode === 'reg') { const g = Number(this.form.GSTRate || 0); this.form.SGSTRate = g / 2; this.form.CGSTRate = g / 2; this.form.IGSTRate = g; }
    else { const g = Number(this.form.CompGSTRate || 0); this.form.CompSGSTRate = g / 2; this.form.CompCGSTRate = g / 2; this.form.CompIGSTRate = g; }
  }
  save(): void {
    if (!this.form.HSNCode?.trim()) { this.error = 'HSN / SAC Code is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.cat.updateHsn(this.editingId, this.form) : this.cat.createHsn(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving HSN'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this HSN/SAC record?')) return;
    this.cat.deleteHsn(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
