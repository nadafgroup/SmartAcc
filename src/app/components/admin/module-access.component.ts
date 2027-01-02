import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SecurityService } from '../../services/security.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-module-access',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div class="small text-muted mb-2">
        <span>Security</span> / <span>Permissions</span> / <strong class="text-dark">Module Access</strong>
      </div>

      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-shield-check"></i> Module Access Control</h4>
          <div class="d-flex align-items-center gap-2">
            <button type="button" class="btn-icon-square btn-save-sq" title="Save Module Access" (click)="save()" [disabled]="saving || !selectedUserId">
              <i class="bi bi-floppy"></i>
            </button>
            <button type="button" class="btn-icon-square btn-close-sq" title="Close" (click)="close()">
              <i class="bi bi-x-lg"></i>
            </button>
          </div>
        </div>

        <div class="card-body">
          <div class="filter-bar mb-3">
            <div style="min-width:220px;">
              <label class="form-label mb-1">Role</label>
              <select class="form-select" [(ngModel)]="selectedRoleId" (ngModelChange)="onRoleChange()">
                <option *ngFor="let r of roles" [ngValue]="r.RoleID">{{ r.RoleName }}</option>
              </select>
            </div>
            <div style="min-width:240px;">
              <label class="form-label mb-1">User</label>
              <select class="form-select" [(ngModel)]="selectedUserId" (ngModelChange)="loadAccess()">
                <option *ngFor="let u of filteredUsers" [ngValue]="u.UserID">{{ u.FullName || u.Username }} ({{ u.Username }})</option>
              </select>
            </div>
          </div>

          <div *ngIf="loading" class="text-center py-4"><div class="spinner-modern"></div></div>

          <div class="table-responsive" *ngIf="!loading">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Modules</th>
                  <th style="width:200px;" class="text-center">Access</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let m of modules">
                  <td class="fw-semibold" style="font-size:0.9rem;">{{ m.ModuleName }}</td>
                  <td class="text-center">
                    <input type="checkbox" class="form-check-input" style="width:18px;height:18px;cursor:pointer;" [(ngModel)]="m.HasAccess" />
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .btn-icon-square {
      width: 34px; height: 34px;
      display: inline-flex; align-items: center; justify-content: center;
      border-radius: 6px; background: #fff; cursor: pointer; font-size: 0.95rem;
      transition: all 0.14s ease;
    }
    .btn-save-sq { border: 1.5px solid #16a34a; color: #16a34a; }
    .btn-save-sq:hover:not(:disabled) { background: #16a34a; color: #fff; }
    .btn-save-sq:disabled { opacity: 0.45; cursor: not-allowed; }
    .btn-close-sq { border: 1.5px solid #dc2626; color: #dc2626; }
    .btn-close-sq:hover { background: #dc2626; color: #fff; }
  `]
})
export class ModuleAccessComponent implements OnInit {
  roles: any[] = [];
  users: any[] = [];
  modules: { ModuleKey: string; ModuleName: string; HasAccess: boolean }[] = [];

  selectedRoleId: number | null = null;
  selectedUserId: number | null = null;
  loading = false;
  saving = false;
  error = '';
  success = '';

  constructor(private securityService: SecurityService, private router: Router) {}

  get filteredUsers(): any[] {
    const byRole = this.users.filter(u => !this.selectedRoleId || Number(u.RoleID) === Number(this.selectedRoleId));
    return byRole.length ? byRole : this.users;
  }

  ngOnInit(): void {
    this.securityService.getRoles().subscribe({
      next: (r) => {
        this.roles = r.data || [];
        if (this.roles.length > 0) this.selectedRoleId = Number(this.roles[0].RoleID);
        this.loadUsers();
      },
      error: () => { this.error = 'Failed to load roles.'; }
    });
  }

  loadUsers(): void {
    this.securityService.getUserRoles().subscribe({
      next: (r) => {
        this.users = r.data || [];
        this.onRoleChange();
      },
      error: () => { this.error = 'Failed to load users.'; }
    });
  }

  onRoleChange(): void {
    const list = this.filteredUsers;
    this.selectedUserId = list[0] ? Number(list[0].UserID) : null;
    this.loadAccess();
  }

  loadAccess(): void {
    if (!this.selectedUserId) { this.modules = []; return; }
    this.loading = true;
    this.error = '';
    this.securityService.getModuleAccess(this.selectedUserId, this.selectedRoleId).subscribe({
      next: (r) => {
        this.modules = r.data || [];
        this.loading = false;
      },
      error: () => {
        this.error = 'Failed to load module access.';
        this.loading = false;
      }
    });
  }

  save(): void {
    if (!this.selectedUserId) return;
    this.saving = true;
    this.error = '';
    this.securityService.saveModuleAccess({
      userId: this.selectedUserId,
      roleId: this.selectedRoleId,
      modules: this.modules
    }).subscribe({
      next: (r) => {
        this.modules = r.data || this.modules;
        this.success = 'Module access saved successfully!';
        this.saving = false;
        this.securityService.notifyModuleAccessChanged();
        setTimeout(() => this.success = '', 3000);
      },
      error: (e) => {
        this.error = e.error?.message || 'Failed to save module access.';
        this.saving = false;
      }
    });
  }

  close(): void { this.router.navigate(['/dashboard']); }
}
