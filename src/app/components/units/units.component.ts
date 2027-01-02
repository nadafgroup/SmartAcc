import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, FormGroup, Validators, ReactiveFormsModule } from '@angular/forms';
import { UnitService, Unit } from '../../services/unit.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-units',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Unit Master"
        [rows]="units"
        [columns]="gridColumns"
        idKey="UnitID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        noticeTitle="Unit of measure settings"
        noticeText="Units are used across Purchase Invoices and Product inventory calculations."
        (addNew)="startNew()"
        (editRow)="editUnit($event)"
        (deleteRow)="deleteUnit($event.UnitID)"
        (rowSelect)="selectedRowId = $event.UnitID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar
          title="Unit Information"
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
            <h5><i class="bi bi-rulers"></i> {{ isEditMode ? 'Edit' : 'Add New' }} Unit</h5>
            <form [formGroup]="form" (ngSubmit)="onSubmit()">
              <div class="row g-3">
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Unit Code <span class="text-danger">*</span></label>
                  <input type="text" class="form-control" formControlName="UnitCode" placeholder="e.g., NOS, KG" />
                </div>
                <div class="col-md-4 col-sm-6">
                  <label class="form-label">Unit Name <span class="text-danger">*</span></label>
                  <input type="text" class="form-control" formControlName="UnitName" placeholder="e.g., Numbers / Pieces" />
                </div>
                <div class="col-md-2 col-sm-6">
                  <label class="form-label">Decimal Places</label>
                  <input type="number" class="form-control" formControlName="DecimalPlaces" min="0" max="4" />
                </div>
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">UQC (GST Unit Code)</label>
                  <input type="text" class="form-control" formControlName="UQC" placeholder="e.g., KGS-Kilograms" />
                </div>
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">MFMS Id</label>
                  <input type="text" class="form-control" formControlName="MFMSCode" placeholder="Optional MFMS code" />
                </div>
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Status</label>
                  <div class="form-switch">
                    <input class="form-check-input" type="checkbox" formControlName="IsActive" id="unitActive" />
                    <label class="form-check-label" for="unitActive">
                      <span class="badge" [class.badge-active]="form.get('IsActive')?.value" [class.badge-inactive]="!form.get('IsActive')?.value">
                        {{ form.get('IsActive')?.value ? 'Active' : 'Inactive' }}
                      </span>
                    </label>
                  </div>
                </div>
                <div class="col-md-6 col-sm-12">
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
export class UnitsComponent implements OnInit {
  units: Unit[] = [];
  selectedRowId: number | null = null;
  editId: number | null = null;
  showForm = false;
  isEditMode = false;
  loading = false;
  error = '';
  success = '';
  form: FormGroup;

  gridColumns: DssGridColumn[] = [
    { key: 'UnitCode', label: 'Unit Code', width: '110px' },
    { key: 'UnitName', label: 'Unit Name', width: '200px' },
    { key: 'UQC', label: 'UQC', width: '150px' },
    { key: 'MFMSCode', label: 'MFMS Id', width: '120px' },
    { key: 'DecimalPlaces', label: 'Decimals', type: 'number', width: '90px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '100px' }
  ];

  constructor(private fb: FormBuilder, private unitService: UnitService) {
    this.form = this.fb.group({
      UnitCode: ['', Validators.required],
      UnitName: ['', Validators.required],
      UQC: [''],
      MFMSCode: [''],
      DecimalPlaces: [2],
      IsActive: [true],
      Remarks: ['']
    });
  }

  ngOnInit(): void { this.load(); }

  load(): void {
    this.loading = true;
    this.unitService.getAll().subscribe({
      next: (res) => { this.units = res.data || []; this.loading = false; },
      error: (err) => { this.error = err.error?.message || 'Failed to load units'; this.loading = false; }
    });
  }

  startNew(): void { this.isEditMode = false; this.editId = null; this.resetForm(); this.showForm = true; }
  editUnit(u: Unit): void { this.isEditMode = true; this.editId = u.UnitID || null; this.form.patchValue(u); this.showForm = true; }
  closeForm(): void { this.showForm = false; this.isEditMode = false; this.editId = null; this.selectedRowId = null; this.resetForm(); }
  resetForm(): void { this.form.reset({ UnitCode: '', UnitName: '', UQC: '', MFMSCode: '', DecimalPlaces: 2, IsActive: true, Remarks: '' }); this.error = ''; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); this.error = 'Please fill all required fields.'; return; }
    this.loading = true;
    const req = this.isEditMode && this.editId
      ? this.unitService.update(this.editId, this.form.value)
      : this.unitService.create(this.form.value);
    req.subscribe({
      next: (res) => {
        this.success = res.message || 'Saved successfully';
        this.loading = false;
        this.closeForm();
        this.load();
        setTimeout(() => this.success = '', 3000);
      },
      error: (err) => { this.error = err.error?.message || 'Error saving unit'; this.loading = false; }
    });
  }

  deleteUnit(id: number): void {
    if (!confirm('Delete this unit?')) return;
    this.unitService.delete(id).subscribe({
      next: () => { this.success = 'Unit deleted'; this.load(); setTimeout(() => this.success = '', 2500); },
      error: (err) => { this.error = err.error?.message || 'Error deleting unit'; }
    });
  }
}
