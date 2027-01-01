import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { SecurityService } from '../../services/security.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-user-access',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-person-lock"></i> User Access, Roles &amp; Password Control</h4>
          <button type="button" class="btn-action-toolbar" style="background:#1d8fe1;color:#fff;border-color:#1d8fe1;" (click)="load()">
            <i class="bi bi-arrow-repeat"></i> Refresh
          </button>
        </div>
        <div class="card-body">
          <div class="table-responsive">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Username</th>
                  <th>Full Name</th>
                  <th>Email</th>
                  <th style="min-width:190px;">Assigned Role</th>
                  <th class="text-center">Failed Tries</th>
                  <th class="text-center">Lock Status</th>
                  <th>Last Login</th>
                  <th class="text-center">Actions</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let u of users">
                  <td><strong>{{ u.Username }}</strong></td>
                  <td>{{ u.FullName }}</td>
                  <td>{{ u.Email || '-' }}</td>
                  <td>
                    <select class="form-select" [(ngModel)]="u.RoleID" (ngModelChange)="assignRole(u)">
                      <option *ngFor="let r of roles" [ngValue]="r.RoleID">{{ r.RoleName }}</option>
                    </select>
                  </td>
                  <td class="text-center">{{ u.FailedLoginAttempts || 0 }}</td>
                  <td class="text-center">
                    <span class="badge" [class.badge-dr]="u.IsLocked" [class.badge-active]="!u.IsLocked">
                      {{ u.IsLocked ? 'Locked' : 'Active' }}
                    </span>
                  </td>
                  <td>{{ u.LastLoginDate ? (u.LastLoginDate | date:'dd/MM/yy HH:mm') : 'Never' }}</td>
                  <td class="text-center">
                    <button type="button" class="btn-action btn-edit" title="Reset Password" (click)="openReset(u)">
                      <i class="bi bi-key-fill"></i>
                    </button>
                    <button type="button" class="btn-action" [class.btn-delete]="!u.IsLocked" [class.btn-view]="u.IsLocked"
                            [title]="u.IsLocked ? 'Unlock User' : 'Lock User'" (click)="toggleLock(u)">
                      <i class="bi" [class.bi-lock-fill]="!u.IsLocked" [class.bi-unlock-fill]="u.IsLocked"></i>
                    </button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>

          <!-- Inline Reset Password Box -->
          <div *ngIf="resetUser" class="form-section mt-4">
            <h5><i class="bi bi-key"></i> Reset Password for <strong>{{ resetUser.Username }}</strong> (Salted scrypt Hash)</h5>
            <div class="row g-3 align-items-end">
              <div class="col-md-4">
                <label class="form-label">New Password <span class="text-danger">*</span></label>
                <input type="password" class="form-control" [(ngModel)]="newPassword" placeholder="Minimum 4 characters" autocomplete="new-password" />
              </div>
              <div class="col-md-4 d-flex gap-2">
                <button type="button" class="btn btn-primary-gradient" style="height:40px;" (click)="confirmReset()">
                  <i class="bi bi-check-lg"></i> Update Password
                </button>
                <button type="button" class="btn btn-secondary-gradient" style="height:40px;" (click)="resetUser = null; newPassword = ''">
                  Cancel
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class UserAccessComponent implements OnInit {
  users: any[] = [];
  roles: any[] = [];
  resetUser: any = null;
  newPassword = '';
  error = '';
  success = '';

  constructor(private sec: SecurityService) {}

  ngOnInit(): void {
    this.sec.getRoles().subscribe({ next: (r) => this.roles = r.data || [] });
    this.load();
  }

  load(): void {
    this.sec.getUserRoles().subscribe({
      next: (r) => this.users = r.data || [],
      error: (e) => this.error = e.error?.message || 'Failed to load user access'
    });
  }

  assignRole(u: any): void {
    this.sec.assignUserRole(u.UserID, u.RoleID).subscribe({
      next: (r) => { this.success = r.message || 'Role updated'; setTimeout(() => this.success = '', 2500); },
      error: (e) => this.error = e.error?.message || 'Failed to assign role'
    });
  }

  toggleLock(u: any): void {
    this.sec.toggleLock(u.UserID, !u.IsLocked).subscribe({
      next: (r) => {
        this.success = r.message;
        this.load();
        setTimeout(() => this.success = '', 2500);
      },
      error: (e) => this.error = e.error?.message || 'Failed to update lock status'
    });
  }

  openReset(u: any): void {
    this.resetUser = u;
    this.newPassword = '';
    this.error = '';
  }

  confirmReset(): void {
    if (!this.resetUser || this.newPassword.length < 4) {
      this.error = 'Password must be at least 4 characters.';
      return;
    }
    this.sec.resetPassword(this.resetUser.UserID, this.newPassword).subscribe({
      next: (r) => {
        this.success = r.message || 'Password updated securely';
        this.resetUser = null;
        this.newPassword = '';
        this.load();
        setTimeout(() => this.success = '', 3000);
      },
      error: (e) => this.error = e.error?.message || 'Password reset failed'
    });
  }
}
