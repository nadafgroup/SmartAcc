import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, FormGroup, Validators, ReactiveFormsModule } from '@angular/forms';
import { TaxRateService, TaxRate } from '../../services/tax-rate.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-tax-rates',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="GST / Tax Rate Master"
        [rows]="taxRates"
        [columns]="gridColumns"
        idKey="TaxID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        noticeTitle="Tax slab configuration"
        noticeText="CGST and SGST auto-split equally from Rate %. Used on Purchase Invoices."
        (addNew)="startNew()"
        (editRow)="editTax($event)"
        (deleteRow)="deleteTax($event.TaxID)"
        (rowSelect)="selectedRowId = $event.TaxID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar
          title="Tax Rate Information"
          [disableNew]="!isEditMode"
          [showEdit]="false"
          [showAttach]="false"
          [saving]="loading"
          [disableSave]="loading"
          (newClick)="startNew()"
          (saveClick)="onSubmit()"
          (undoClick)="resetForm()"
          (printClick)="onPrint()"
          (closeClick)="closeForm()">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi bi-percent"></i> {{ isEditMode ? 'Edit' : 'Add New' }} Tax Rate</h5>
            <form [formGroup]="form" (ngSubmit)="onSubmit()">
              <div class="row g-3">
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Tax Code <span class="text-danger">*</span></label>
                  <input type="text" class="form-control" formControlName="TaxCode" placeholder="e.g., GST18" />
                </div>
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Tax Name <span class="text-danger">*</span></label>
                  <input type="text" class="form-control" formControlName="TaxName" placeholder="e.g., GST 18%" />
                </div>
                <div class="col-md-2 col-sm-6">
                  <label class="form-label">Rate % <span class="text-danger">*</span></label>
                  <input type="number" class="form-control" formControlName="RatePercent" step="0.01" (input)="onRateChange()" />
                </div>
                <div class="col-md-2 col-sm-6">
                  <label class="form-label">CGST %</label>
                  <input type="number" class="form-control" formControlName="CGSTPercent" step="0.01" />
                </div>
                <div class="col-md-2 col-sm-6">
                  <label class="form-label">SGST %</label>
                  <input type="number" class="form-control" formControlName="SGSTPercent" step="0.01" />
                </div>
                <div class="col-md-2 col-sm-6">
                  <label class="form-label">IGST %</label>
                  <input type="number" class="form-control" formControlName="IGSTPercent" step="0.01" />
                </div>
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Status</label>
                  <div class="form-switch">
                    <input class="form-check-input" type="checkbox" formControlName="IsActive" id="taxActive" />
                    <label class="form-check-label" for="taxActive">
                      <span class="badge" [class.badge-active]="form.get('IsActive')?.value" [class.badge-inactive]="!form.get('IsActive')?.value">
                        {{ form.get('IsActive')?.value ? 'Active' : 'Inactive' }}
                      </span>
                    </label>
                  </div>
                </div>
                <div class="col-md-7 col-sm-12">
                  <label class="form-label">Remarks</label>
                  <input type="text" class="form-control" formControlName="Remarks" placeholder="Optional notes..." />
                </div>
              </div>
            </form>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class TaxRatesComponent implements OnInit {
  taxRates: TaxRate[] = [];
  selectedRowId: number | null = null;
  editId: number | null = null;
  showForm = false;
  isEditMode = false;
  loading = false;
  error = '';
  success = '';
  form: FormGroup;

  gridColumns: DssGridColumn[] = [
    { key: 'TaxCode', label: 'Tax Code', width: '120px' },
    { key: 'TaxName', label: 'Tax Name', width: '210px' },
    { key: 'RatePercent', label: 'Rate %', type: 'currency', width: '100px' },
    { key: 'CGSTPercent', label: 'CGST %', type: 'currency', width: '100px' },
    { key: 'SGSTPercent', label: 'SGST %', type: 'currency', width: '100px' },
    { key: 'IGSTPercent', label: 'IGST %', type: 'currency', width: '100px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '95px' }
  ];

  constructor(private fb: FormBuilder, private taxService: TaxRateService) {
    this.form = this.fb.group({
      TaxCode: ['', Validators.required],
      TaxName: ['', Validators.required],
      RatePercent: [18, Validators.required],
      CGSTPercent: [9],
      SGSTPercent: [9],
      IGSTPercent: [18],
      IsActive: [true],
      Remarks: ['']
    });
  }

  ngOnInit(): void { this.load(); }

  load(): void {
    this.loading = true;
    this.taxService.getAll().subscribe({
      next: (res) => { this.taxRates = res.data || []; this.loading = false; },
      error: (err) => { this.error = err.error?.message || 'Failed to load tax rates'; this.loading = false; }
    });
  }

  onRateChange(): void {
    const rate = Number(this.form.get('RatePercent')?.value || 0);
    this.form.patchValue({ CGSTPercent: rate / 2, SGSTPercent: rate / 2, IGSTPercent: rate });
  }

  startNew(): void { this.isEditMode = false; this.editId = null; this.resetForm(); this.showForm = true; }
  editTax(t: TaxRate): void { this.isEditMode = true; this.editId = t.TaxID || null; this.form.patchValue(t); this.showForm = true; }
  closeForm(): void { this.showForm = false; this.isEditMode = false; this.editId = null; this.selectedRowId = null; this.resetForm(); }
  resetForm(): void { this.form.reset({ TaxCode: '', TaxName: '', RatePercent: 0, CGSTPercent: 0, SGSTPercent: 0, IGSTPercent: 0, IsActive: true, Remarks: '' }); this.error = ''; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); this.error = 'Please fill all required fields.'; return; }
    this.loading = true;
    const req = this.isEditMode && this.editId
      ? this.taxService.update(this.editId, this.form.value)
      : this.taxService.create(this.form.value);
    req.subscribe({
      next: (res) => {
        this.success = res.message || 'Saved successfully';
        this.loading = false;
        this.closeForm();
        this.load();
        setTimeout(() => this.success = '', 3000);
      },
      error: (err) => { this.error = err.error?.message || 'Error saving tax rate'; this.loading = false; }
    });
  }

  deleteTax(id: number): void {
    if (!confirm('Delete this tax rate?')) return;
    this.taxService.delete(id).subscribe({
      next: () => { this.success = 'Tax rate deleted'; this.load(); setTimeout(() => this.success = '', 2500); },
      error: (err) => { this.error = err.error?.message || 'Error deleting tax rate'; }
    });
  }
}
