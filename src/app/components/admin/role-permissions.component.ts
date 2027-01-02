import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { SecurityService } from '../../services/security.service';
import { PermissionService } from '../../services/permission.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-role-permissions',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-shield-lock"></i> Role Permissions Matrix (RBAC)</h4>
          <button type="button" class="btn btn-primary-gradient" style="height:36px;" (click)="save()" [disabled]="saving || !selectedRoleId">
            <i class="bi bi-floppy-fill"></i> {{ saving ? 'Saving...' : 'Save Permissions' }}
          </button>
        </div>
        <div class="card-body">
          <div class="filter-bar">
            <div style="min-width:260px;">
              <label class="form-label mb-1">Select Role</label>
              <select class="form-select" [(ngModel)]="selectedRoleId" (ngModelChange)="loadPermissions()">
                <option *ngFor="let r of roles" [ngValue]="r.RoleID">{{ r.RoleName }} ({{ r.RoleCode }})</option>
              </select>
            </div>
            <div class="align-self-end d-flex gap-2">
              <button type="button" class="btn btn-sm" style="height:38px; background:#0d9488; color:#fff; border-radius:8px; border:none; padding:0 14px;" (click)="setAll(true)">
                <i class="bi bi-check2-all"></i> Grant All
              </button>
              <button type="button" class="btn btn-sm" style="height:38px; background:#f1f5f9; color:#334155; border-radius:8px; border:1px solid #cbd5e1; padding:0 14px;" (click)="setAll(false)">
                <i class="bi bi-x-circle"></i> Clear All
              </button>
            </div>
          </div>

          <div class="table-responsive">
            <div *ngIf="loading" class="text-center py-5"><div class="spinner-modern"></div></div>
            <table class="table-modern" *ngIf="!loading">
              <thead>
                <tr>
                  <th>Module</th>
                  <th>Category</th>
                  <th class="text-center">View</th>
                  <th class="text-center">Add</th>
                  <th class="text-center">Edit</th>
                  <th class="text-center">Delete</th>
                  <th class="text-center">Print</th>
                  <th class="text-center">Export</th>
                  <th class="text-center">Row</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let p of permissions">
                  <td><strong>{{ p.ModuleName }}</strong> <small class="text-muted">({{ p.Route }})</small></td>
                  <td><span class="badge badge-type">{{ p.Category }}</span></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="p.CanView" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="p.CanAdd" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="p.CanEdit" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="p.CanDelete" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="p.CanPrint" /></td>
                  <td class="text-center"><input type="checkbox" class="form-check-input" [(ngModel)]="p.CanExport" /></td>
                  <td class="text-center">
                    <button type="button" class="btn-action btn-view" title="Toggle all permissions for this module" (click)="toggleRow(p)">
                      <i class="bi bi-check2-square"></i>
                    </button>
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
export class RolePermissionsComponent implements OnInit {
  roles: any[] = [];
  selectedRoleId: number | null = null;
  permissions: any[] = [];
  loading = false;
  saving = false;
  error = '';
  success = '';

  constructor(private sec: SecurityService, private perm: PermissionService) {}

  ngOnInit(): void {
    this.sec.getRoles().subscribe({
      next: (r) => {
        this.roles = r.data || [];
        if (this.roles.length > 0) {
          this.selectedRoleId = this.roles[0].RoleID;
          this.loadPermissions();
        }
      }
    });
  }

  loadPermissions(): void {
    if (!this.selectedRoleId) return;
    this.loading = true;
    this.sec.getPermissions(this.selectedRoleId).subscribe({
      next: (r) => { this.permissions = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load permissions'; this.loading = false; }
    });
  }

  setAll(val: boolean): void {
    for (const p of this.permissions) {
      p.CanView = p.CanAdd = p.CanEdit = p.CanDelete = p.CanPrint = p.CanExport = val;
    }
  }

  toggleRow(p: any): void {
    const allOn = p.CanView && p.CanAdd && p.CanEdit && p.CanDelete && p.CanPrint && p.CanExport;
    const next = !allOn;
    p.CanView = p.CanAdd = p.CanEdit = p.CanDelete = p.CanPrint = p.CanExport = next;
  }

  save(): void {
    if (!this.selectedRoleId) return;
    this.saving = true;
    this.error = '';
    this.sec.savePermissions(this.selectedRoleId, this.permissions).subscribe({
      next: (r) => {
        this.perm.refreshNow();
        this.success = r.message || 'Permissions saved!';
        this.saving = false;
        setTimeout(() => this.success = '', 3000);
      },
      error: (e) => { this.error = e.error?.message || 'Error saving permissions'; this.saving = false; }
    });
  }
}
