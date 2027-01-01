import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, FormGroup, Validators, ReactiveFormsModule } from '@angular/forms';
import { SecurityService } from '../../services/security.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-roles',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Roles Master"
        [rows]="roles"
        [columns]="gridColumns"
        idKey="RoleID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        noticeTitle="System roles protection"
        noticeText="System roles (ADMIN, MANAGER, ACCOUNTANT, VIEWER) cannot be deleted, but their module permissions can be customized under Role Permissions."
        (addNew)="startNew()"
        (editRow)="editRole($event)"
        (deleteRow)="deleteRole($event)"
        (rowSelect)="selectedRowId = $event.RoleID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar
          title="Role Information"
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
            <h5><i class="bi bi-shield-check"></i> {{ isEditMode ? 'Edit' : 'Add New' }} Role</h5>
            <form [formGroup]="form" (ngSubmit)="onSubmit()">
              <div class="row g-3">
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Role Code <span class="text-danger">*</span></label>
                  <input type="text" class="form-control" formControlName="RoleCode" placeholder="e.g., AUDITOR" />
                </div>
                <div class="col-md-4 col-sm-6">
                  <label class="form-label">Role Name <span class="text-danger">*</span></label>
                  <input type="text" class="form-control" formControlName="RoleName" placeholder="e.g., External Auditor" />
                </div>
                <div class="col-md-3 col-sm-6">
                  <label class="form-label">Status</label>
                  <div class="form-switch">
                    <input class="form-check-input" type="checkbox" formControlName="IsActive" id="roleActive" />
                    <label class="form-check-label" for="roleActive">
                      <span class="badge" [class.badge-active]="form.get('IsActive')?.value" [class.badge-inactive]="!form.get('IsActive')?.value">
                        {{ form.get('IsActive')?.value ? 'Active' : 'Inactive' }}
                      </span>
                    </label>
                  </div>
                </div>
                <div class="col-12">
                  <label class="form-label">Description</label>
                  <input type="text" class="form-control" formControlName="Description" placeholder="Describe access scope for this role..." />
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
export class RolesComponent implements OnInit {
  roles: any[] = [];
  selectedRowId: number | null = null;
  editId: number | null = null;
  showForm = false;
  isEditMode = false;
  loading = false;
  error = '';
  success = '';
  form: FormGroup;

  gridColumns: DssGridColumn[] = [
    { key: 'RoleCode', label: 'Role Code', width: '130px' },
    { key: 'RoleName', label: 'Role Name', width: '175px' },
    { key: 'Description', label: 'Description', width: '320px' },
    { key: 'UserCount', label: 'Users', type: 'number', width: '80px' },
    { key: 'AllowedModules', label: 'Modules', type: 'number', width: '95px' },
    { key: 'IsSystem', label: 'System', type: 'bool', width: '90px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '95px' }
  ];

  constructor(private fb: FormBuilder, private sec: SecurityService) {
    this.form = this.fb.group({
      RoleCode: ['', Validators.required],
      RoleName: ['', Validators.required],
      Description: [''],
      IsActive: [true]
    });
  }

  ngOnInit(): void { this.load(); }

  load(): void {
    this.loading = true;
    this.sec.getRoles().subscribe({
      next: (r) => { this.roles = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load roles'; this.loading = false; }
    });
  }

  startNew(): void { this.isEditMode = false; this.editId = null; this.resetForm(); this.showForm = true; }
  editRole(row: any): void { this.isEditMode = true; this.editId = row.RoleID; this.form.patchValue(row); this.showForm = true; }
  closeForm(): void { this.showForm = false; this.isEditMode = false; this.editId = null; this.selectedRowId = null; this.resetForm(); }
  resetForm(): void { this.form.reset({ RoleCode: '', RoleName: '', Description: '', IsActive: true }); this.error = ''; }
  onPrint(): void { window.print(); }

  onSubmit(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); this.error = 'Role code and name are required.'; return; }
    this.loading = true;
    const req = this.isEditMode && this.editId
      ? this.sec.updateRole(this.editId, this.form.value)
      : this.sec.createRole(this.form.value);
    req.subscribe({
      next: (r) => {
        this.success = r.message || 'Role saved';
        this.loading = false;
        this.closeForm();
        this.load();
        setTimeout(() => this.success = '', 3000);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving role'; this.loading = false; }
    });
  }

  deleteRole(row: any): void {
    if (row.IsSystem) { this.error = 'System roles cannot be deleted.'; return; }
    if (!confirm(`Delete role "${row.RoleName}"?`)) return;
    this.sec.deleteRole(row.RoleID).subscribe({
      next: () => { this.success = 'Role deleted'; this.load(); setTimeout(() => this.success = '', 2500); },
      error: (e) => { this.error = e.error?.message || 'Error deleting role'; }
    });
  }
}
