import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { AuthService } from '../../services/auth.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-change-password',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-container">
      <div class="cp-wrap">
        <div class="card-modern">
          <div class="card-header">
            <h4><i class="bi bi-key"></i> Change Password</h4>
            <a routerLink="/forgot-password" class="forgot-inline">
              <i class="bi bi-envelope"></i> Reset via Email instead
            </a>
          </div>

          <div class="card-body">
            <div class="user-banner" *ngIf="user">
              <div class="ub-avatar"><i class="bi bi-person-fill"></i></div>
              <div>
                <strong>{{ user.fullName || user.username }}</strong>
                <div class="small text-muted">{{ user.email || user.username }} &middot; {{ user.role || 'User' }}</div>
              </div>
            </div>

            <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
            <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

            <form (ngSubmit)="onSubmit()" novalidate>
              <div class="mb-3">
                <label class="form-label">Current Password <span class="text-danger">*</span></label>
                <div class="pwd-wrap">
                  <input [type]="showCur ? 'text' : 'password'" class="form-control" [(ngModel)]="currentPassword" name="currentPassword" placeholder="Enter your current password" autocomplete="current-password" required />
                  <button type="button" class="eye-btn" (click)="showCur = !showCur">
                    <i class="bi" [class.bi-eye]="!showCur" [class.bi-eye-slash]="showCur"></i>
                  </button>
                </div>
              </div>

              <div class="mb-3">
                <label class="form-label">New Password <span class="text-danger">*</span></label>
                <div class="pwd-wrap">
                  <input [type]="showNew ? 'text' : 'password'" class="form-control" [(ngModel)]="newPassword" name="newPassword" placeholder="Minimum 6 characters" autocomplete="new-password" required />
                  <button type="button" class="eye-btn" (click)="showNew = !showNew">
                    <i class="bi" [class.bi-eye]="!showNew" [class.bi-eye-slash]="showNew"></i>
                  </button>
                </div>
                <div class="strength-bar" *ngIf="newPassword">
                  <div class="fill" [style.width.%]="strengthScore" [ngClass]="strengthClass"></div>
                </div>
                <div class="rules-list mt-2">
                  <span [class.ok]="newPassword.length >= 6"><i class="bi" [class.bi-check-circle-fill]="newPassword.length>=6" [class.bi-circle]="newPassword.length<6"></i> At least 6 characters</span>
                  <span [class.ok]="hasUpperLower"><i class="bi" [class.bi-check-circle-fill]="hasUpperLower" [class.bi-circle]="!hasUpperLower"></i> Upper &amp; lowercase</span>
                  <span [class.ok]="hasNumber"><i class="bi" [class.bi-check-circle-fill]="hasNumber" [class.bi-circle]="!hasNumber"></i> Contains a number</span>
                </div>
              </div>

              <div class="mb-4">
                <label class="form-label">Confirm New Password <span class="text-danger">*</span></label>
                <div class="pwd-wrap">
                  <input [type]="showConfirm ? 'text' : 'password'" class="form-control" [(ngModel)]="confirmPassword" name="confirmPassword" placeholder="Re-enter your new password" autocomplete="new-password" required />
                  <button type="button" class="eye-btn" (click)="showConfirm = !showConfirm">
                    <i class="bi" [class.bi-eye]="!showConfirm" [class.bi-eye-slash]="showConfirm"></i>
                  </button>
                </div>
                <small class="text-danger" *ngIf="confirmPassword && confirmPassword !== newPassword">Passwords do not match.</small>
              </div>

              <div class="d-flex gap-2">
                <button type="submit" class="btn btn-primary-gradient px-4" [disabled]="loading">
                  <i class="bi bi-shield-check"></i> {{ loading ? 'Updating...' : 'Update Password' }}
                </button>
                <button type="button" class="btn btn-outline-secondary px-3" (click)="resetForm()">Clear</button>
              </div>
            </form>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss'],
  styles: [`
    .cp-wrap { max-width: 560px; margin: 12px auto; }
    .forgot-inline { font-size: 0.8rem; font-weight: 600; color: #0d9488; text-decoration: none; display: inline-flex; align-items: center; gap: 5px; }
    .forgot-inline:hover { text-decoration: underline; }
    .user-banner { display: flex; align-items: center; gap: 12px; padding: 12px 14px; background: #f0fdfa; border: 1px solid #99f6e4; border-radius: 10px; margin-bottom: 18px; }
    .ub-avatar { width: 40px; height: 40px; border-radius: 50%; background: linear-gradient(135deg, #0d9488, #34d399); color: #fff; display: inline-flex; align-items: center; justify-content: center; font-size: 1.2rem; flex-shrink: 0; }
    .pwd-wrap { position: relative; }
    .pwd-wrap .form-control { padding-right: 44px; }
    .eye-btn { position: absolute; right: 6px; top: 50%; transform: translateY(-50%); border: none; background: transparent; color: #64748b; width: 32px; height: 32px; border-radius: 6px; cursor: pointer; }
    .eye-btn:hover { background: rgba(13,148,136,0.08); color: #0d9488; }
    .strength-bar { height: 5px; background: #e2e8f0; border-radius: 999px; overflow: hidden; margin-top: 7px; }
    .strength-bar .fill { height: 100%; transition: width 0.2s, background 0.2s; }
    .strength-bar .fill.weak { background: #ef4444; }
    .strength-bar .fill.medium { background: #f59e0b; }
    .strength-bar .fill.strong { background: #10b981; }
    .rules-list { display: flex; flex-wrap: wrap; gap: 10px 16px; font-size: 0.74rem; color: #94a3b8; }
    .rules-list span { display: inline-flex; align-items: center; gap: 4px; }
    .rules-list span.ok { color: #059669; font-weight: 600; }
  `]
})
export class ChangePasswordComponent {
  user: any;
  currentPassword = '';
  newPassword = '';
  confirmPassword = '';
  showCur = false;
  showNew = false;
  showConfirm = false;
  loading = false;
  error = '';
  success = '';

  constructor(private auth: AuthService) {
    this.user = this.auth.getCurrentUser();
  }

  get hasUpperLower(): boolean { return /[A-Z]/.test(this.newPassword) && /[a-z]/.test(this.newPassword); }
  get hasNumber(): boolean { return /\d/.test(this.newPassword); }
  get strengthScore(): number {
    const p = this.newPassword || '';
    let s = 0;
    if (p.length >= 6) s += 35;
    if (p.length >= 10) s += 20;
    if (this.hasUpperLower) s += 25;
    if (this.hasNumber) s += 20;
    return Math.min(100, s);
  }
  get strengthClass(): string { return this.strengthScore < 45 ? 'weak' : (this.strengthScore < 80 ? 'medium' : 'strong'); }

  resetForm(): void {
    this.currentPassword = '';
    this.newPassword = '';
    this.confirmPassword = '';
    this.error = '';
  }

  onSubmit(): void {
    this.error = '';
    this.success = '';
    if (!this.currentPassword || !this.newPassword) {
      this.error = 'Please fill in both current and new password.';
      return;
    }
    if (this.newPassword.length < 6) {
      this.error = 'New password must be at least 6 characters long.';
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      this.error = 'New password and confirm password do not match.';
      return;
    }
    this.loading = true;
    this.auth.changePassword({
      userId: this.user?.id,
      username: this.user?.username,
      currentPassword: this.currentPassword,
      newPassword: this.newPassword
    }).subscribe({
      next: (r) => {
        this.loading = false;
        this.success = r.message || 'Password changed successfully!';
        this.resetForm();
      },
      error: (e) => {
        this.loading = false;
        this.error = e.error?.message || 'Unable to change password.';
      }
    });
  }
}
