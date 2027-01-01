import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { BrandLogoComponent } from '../../shared/brand-logo/brand-logo.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-forgot-password',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, BrandLogoComponent],
  template: `
    <div class="auth-shell">
      <!-- Left Hero Panel -->
      <section class="hero-panel">
        <div class="hero-glow"></div>
        <div class="hero-brand">
          <app-brand-logo theme="dark" size="lg" [showText]="true" [showTagline]="true"></app-brand-logo>
        </div>

        <div class="hero-content">
          <div class="status-pill"><span class="dot"></span> Account Recovery</div>
          <h1>Recover access<br /><span>quickly &amp; securely.</span></h1>
          <p>
            Verify your registered email address to receive a one-time 6-digit reset code
            and secure recovery link. Reset tokens automatically expire after 15 minutes.
          </p>
          <div class="steps-card">
            <div class="step-row" [class.done]="step > 1" [class.active]="step === 1">
              <span class="num">1</span>
              <div><strong>Verify Registered Email</strong><small>Receive 6-digit code &amp; reset link</small></div>
            </div>
            <div class="step-row" [class.done]="step > 2" [class.active]="step === 2">
              <span class="num">2</span>
              <div><strong>Create New Password</strong><small>Encrypted with salted scrypt hashing</small></div>
            </div>
            <div class="step-row" [class.active]="step === 3">
              <span class="num">3</span>
              <div><strong>Sign Back In</strong><small>Audit-logged &amp; ready immediately</small></div>
            </div>
          </div>
        </div>

        <div class="hero-footer">© 2027 BizNex ERP · Smart Business. Complete Control.</div>
      </section>

      <!-- Right Card Panel -->
      <section class="form-panel">
        <div class="form-card">
          <div class="mobile-brand">
            <app-brand-logo theme="light" size="md" [showText]="true" [showTagline]="true"></app-brand-logo>
          </div>

          <!-- STEP 1: Request Email Reference -->
          <ng-container *ngIf="step === 1">
            <span class="eyebrow"><i class="bi bi-envelope-check"></i> Email Verification</span>
            <h2>Forgot Password</h2>
            <p class="subtitle">Enter the email address registered with your BizNex ERP account.</p>

            <form (ngSubmit)="requestReset()" novalidate>
              <div class="field-group">
                <label for="fp-email">Registered Email Address</label>
                <div class="input-wrap">
                  <i class="bi bi-envelope icon-left"></i>
                  <input id="fp-email" type="email" [(ngModel)]="email" name="email" placeholder="e.g., admin@accsmart.com" autocomplete="email" required />
                </div>
              </div>

              <div *ngIf="error" class="alert-box alert-err"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}</div>

              <button type="submit" class="btn-primary-erp" [disabled]="loading">
                <span *ngIf="!loading"><i class="bi bi-send"></i> Send Reset Reference</span>
                <span *ngIf="loading" class="d-inline-flex align-items-center gap-2"><span class="spinner"></span> Sending...</span>
              </button>
            </form>

            <div class="hint-row">
              Already have a reset code?
              <a href="javascript:void(0)" (click)="step = 2; error = ''">Enter code</a>
            </div>
          </ng-container>

          <!-- STEP 2: Verify Code / Token & Set New Password -->
          <ng-container *ngIf="step === 2">
            <span class="eyebrow"><i class="bi bi-shield-lock"></i> Reset Credentials</span>
            <h2>Set New Password</h2>
            <p class="subtitle" *ngIf="!urlToken">
              Enter the 6-digit code sent to <strong>{{ maskedEmail || email || 'your email' }}</strong>.
            </p>
            <p class="subtitle" *ngIf="urlToken">
              Reset link verified for <strong>{{ email }}</strong>. Choose a strong new password below.
            </p>

            <!-- Local Email Preview Box (shown when SMTP is not configured in .env) -->
            <div *ngIf="previewCode" class="email-preview">
              <div class="ep-title"><i class="bi bi-envelope-paper-fill"></i> Email Preview (Local Dev Mode — No SMTP Configured)</div>
              <div class="ep-body">
                <div>To: <strong>{{ email }}</strong></div>
                <div>6-Digit Reset Code: <code class="otp-pill">{{ previewCode }}</code>
                  <button type="button" class="btn-use" (click)="code = previewCode">Auto-fill</button>
                </div>
                <div class="small text-muted mt-1">Expires in {{ expiresInMinutes }} minutes.</div>
              </div>
            </div>

            <form (ngSubmit)="submitReset()" novalidate>
              <div class="field-group" *ngIf="!urlToken">
                <label for="rp-email">Email Address</label>
                <div class="input-wrap">
                  <i class="bi bi-envelope icon-left"></i>
                  <input id="rp-email" type="email" [(ngModel)]="email" name="resetEmail" placeholder="Registered email" required />
                </div>
              </div>

              <div class="field-group" *ngIf="!urlToken">
                <label for="rp-code">6-Digit Reset Code</label>
                <div class="input-wrap">
                  <i class="bi bi-123 icon-left"></i>
                  <input id="rp-code" type="text" [(ngModel)]="code" name="code" maxlength="6" placeholder="123456" class="otp-input" required />
                </div>
              </div>

              <div class="field-group">
                <label for="rp-new">New Password</label>
                <div class="input-wrap">
                  <i class="bi bi-lock icon-left"></i>
                  <input id="rp-new" [type]="showNew ? 'text' : 'password'" [(ngModel)]="newPassword" name="newPassword" placeholder="Minimum 6 characters" class="has-eye" required />
                  <button type="button" class="eye-btn" (click)="showNew = !showNew">
                    <i class="bi" [class.bi-eye]="!showNew" [class.bi-eye-slash]="showNew"></i>
                  </button>
                </div>
                <div class="strength-bar" *ngIf="newPassword">
                  <div class="fill" [style.width.%]="strengthScore" [ngClass]="strengthClass"></div>
                </div>
                <small class="strength-label" *ngIf="newPassword" [ngClass]="strengthClass">{{ strengthText }}</small>
              </div>

              <div class="field-group">
                <label for="rp-confirm">Confirm New Password</label>
                <div class="input-wrap">
                  <i class="bi bi-lock-fill icon-left"></i>
                  <input id="rp-confirm" [type]="showConfirm ? 'text' : 'password'" [(ngModel)]="confirmPassword" name="confirmPassword" placeholder="Re-enter new password" class="has-eye" required />
                  <button type="button" class="eye-btn" (click)="showConfirm = !showConfirm">
                    <i class="bi" [class.bi-eye]="!showConfirm" [class.bi-eye-slash]="showConfirm"></i>
                  </button>
                </div>
              </div>

              <div *ngIf="error" class="alert-box alert-err"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}</div>

              <button type="submit" class="btn-primary-erp" [disabled]="loading">
                <span *ngIf="!loading"><i class="bi bi-check2-circle"></i> Reset Password</span>
                <span *ngIf="loading" class="d-inline-flex align-items-center gap-2"><span class="spinner"></span> Updating...</span>
              </button>
            </form>

            <div class="hint-row">
              Didn't receive a code?
              <a href="javascript:void(0)" (click)="step = 1; urlToken = ''; error = ''">Request again</a>
            </div>
          </ng-container>

          <!-- STEP 3: Success -->
          <ng-container *ngIf="step === 3">
            <div class="success-view">
              <div class="success-circle"><i class="bi bi-check-lg"></i></div>
              <h2>Password Reset!</h2>
              <p class="subtitle">{{ success || 'Your password has been updated securely.' }}</p>
              <button type="button" class="btn-primary-erp" (click)="goLogin()">
                <i class="bi bi-box-arrow-in-right"></i> Back to Sign In
              </button>
            </div>
          </ng-container>

          <div class="back-link" *ngIf="step !== 3">
            <a routerLink="/login"><i class="bi bi-arrow-left"></i> Back to Sign In</a>
          </div>
        </div>
      </section>
    </div>
  `,
  styles: [`
    .auth-shell { min-height: 100vh; display: grid; grid-template-columns: 46% 54%; background: #f4f7f9; font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
    .hero-panel { position: relative; display: flex; flex-direction: column; justify-content: space-between; padding: 38px 52px; color: #fff; background: linear-gradient(150deg, #06131c 0%, #0b2231 46%, #0d3a44 100%); overflow: hidden; }
    .hero-glow { position: absolute; bottom: -140px; left: -120px; width: 480px; height: 480px; border-radius: 50%; background: radial-gradient(circle, rgba(20,184,166,0.32) 0%, transparent 70%); pointer-events: none; }
    .hero-brand, .hero-content, .hero-footer { position: relative; z-index: 2; }
    .hero-content { max-width: 440px; margin: auto 0; padding: 24px 0; }
    .status-pill { display: inline-flex; align-items: center; gap: 8px; padding: 6px 13px; border-radius: 999px; background: rgba(20,184,166,0.16); border: 1px solid rgba(94,234,212,0.32); font-size: 0.72rem; font-weight: 600; color: #99f6e4; margin-bottom: 18px; }
    .status-pill .dot { width: 7px; height: 7px; border-radius: 50%; background: #2dd4bf; }
    .hero-content h1 { font-family: 'Plus Jakarta Sans', 'Inter', sans-serif; font-size: clamp(2rem, 3vw, 2.7rem); font-weight: 800; line-height: 1.12; margin: 0 0 16px; }
    .hero-content h1 span { background: linear-gradient(125deg, #5eead4, #38bdf8); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
    .hero-content p { font-size: 0.94rem; line-height: 1.65; color: rgba(226,232,240,0.78); margin: 0 0 26px; }
    .steps-card { background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.12); border-radius: 14px; padding: 16px; display: flex; flex-direction: column; gap: 14px; }
    .step-row { display: flex; align-items: center; gap: 12px; opacity: 0.55; transition: opacity 0.2s; }
    .step-row.active, .step-row.done { opacity: 1; }
    .step-row .num { width: 30px; height: 30px; border-radius: 50%; background: rgba(255,255,255,0.14); display: inline-flex; align-items: center; justify-content: center; font-weight: 800; font-size: 0.82rem; flex-shrink: 0; }
    .step-row.active .num { background: #14b8a6; color: #062328; }
    .step-row.done .num { background: #10b981; color: #fff; }
    .step-row strong { display: block; font-size: 0.84rem; }
    .step-row small { font-size: 0.72rem; color: rgba(203,213,225,0.72); }
    .hero-footer { font-size: 0.76rem; color: rgba(203,213,225,0.56); }

    .form-panel { display: flex; align-items: center; justify-content: center; padding: 36px 28px; }
    .form-card { width: 100%; max-width: 450px; background: #fff; border: 1px solid #e2e8f0; border-radius: 18px; padding: 36px 34px 28px; box-shadow: 0 20px 50px rgba(15,23,42,0.06); }
    .mobile-brand { display: none; margin-bottom: 20px; }
    .eyebrow { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 999px; background: #f0fdfa; border: 1px solid #99f6e4; font-size: 0.68rem; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; color: #0f766e; margin-bottom: 12px; }
    h2 { font-family: 'Plus Jakarta Sans', 'Inter', sans-serif; margin: 0 0 6px; font-size: 1.7rem; font-weight: 800; color: #0f172a; }
    .subtitle { margin: 0 0 22px; font-size: 0.88rem; color: #64748b; line-height: 1.5; }

    .email-preview { background: #fffbeb; border: 1px solid #fde68a; border-radius: 10px; padding: 12px 14px; margin-bottom: 18px; font-size: 0.8rem; color: #78350f; }
    .ep-title { font-weight: 700; margin-bottom: 6px; display: flex; align-items: center; gap: 6px; }
    .otp-pill { background: #fff; border: 1px solid #fcd34d; padding: 2px 8px; border-radius: 5px; font-weight: 800; font-size: 0.92rem; letter-spacing: 0.14em; color: #92400e; }
    .btn-use { margin-left: 8px; border: none; background: #d97706; color: #fff; padding: 2px 8px; border-radius: 5px; font-size: 0.72rem; font-weight: 700; cursor: pointer; }

    .field-group { margin-bottom: 16px; }
    .field-group label { display: block; margin-bottom: 6px; font-size: 0.8rem; font-weight: 600; color: #1e293b; }
    .input-wrap { position: relative; }
    .icon-left { position: absolute; left: 13px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 1rem; pointer-events: none; }
    .input-wrap input { width: 100%; height: 44px; padding: 0 14px 0 40px; border: 1.5px solid #cbd5e1; border-radius: 10px; font-size: 0.9rem; background: #f8fafc; color: #0f172a; transition: all 0.16s; }
    .input-wrap input.has-eye { padding-right: 44px; }
    .input-wrap input.otp-input { font-family: monospace; font-size: 1.08rem; letter-spacing: 0.25em; font-weight: 700; }
    .input-wrap input:focus { outline: none; background: #fff; border-color: #0d9488; box-shadow: 0 0 0 3px rgba(13,148,136,0.14); }
    .eye-btn { position: absolute; right: 8px; top: 50%; transform: translateY(-50%); border: none; background: transparent; color: #64748b; width: 32px; height: 32px; border-radius: 6px; cursor: pointer; }
    .eye-btn:hover { background: rgba(13,148,136,0.08); color: #0d9488; }

    .strength-bar { height: 5px; background: #e2e8f0; border-radius: 999px; overflow: hidden; margin-top: 7px; }
    .strength-bar .fill { height: 100%; transition: width 0.2s, background 0.2s; }
    .strength-bar .fill.weak { background: #ef4444; }
    .strength-bar .fill.medium { background: #f59e0b; }
    .strength-bar .fill.strong { background: #10b981; }
    .strength-label { display: block; font-size: 0.72rem; font-weight: 600; margin-top: 3px; }
    .strength-label.weak { color: #dc2626; }
    .strength-label.medium { color: #d97706; }
    .strength-label.strong { color: #059669; }

    .alert-box { display: flex; align-items: flex-start; gap: 8px; padding: 10px 13px; border-radius: 9px; font-size: 0.82rem; font-weight: 500; margin-bottom: 14px; }
    .alert-err { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }

    .btn-primary-erp { width: 100%; height: 46px; border: none; border-radius: 10px; background: linear-gradient(135deg, #0b5d56 0%, #0d9488 60%, #14b8a6 100%); color: #fff; font-weight: 700; font-size: 0.92rem; cursor: pointer; box-shadow: 0 8px 20px rgba(13,148,136,0.26); transition: transform 0.15s; }
    .btn-primary-erp:hover:not(:disabled) { transform: translateY(-1px); }
    .btn-primary-erp:disabled { opacity: 0.7; cursor: not-allowed; }
    .spinner { width: 16px; height: 16px; border: 2px solid rgba(255,255,255,0.35); border-top-color: #fff; border-radius: 50%; animation: spin 0.7s linear infinite; display: inline-block; }
    @keyframes spin { to { transform: rotate(360deg); } }

    .hint-row { margin-top: 16px; text-align: center; font-size: 0.82rem; color: #64748b; }
    .hint-row a { color: #0d9488; font-weight: 700; text-decoration: none; margin-left: 4px; }
    .hint-row a:hover { text-decoration: underline; }
    .back-link { margin-top: 20px; padding-top: 16px; border-top: 1px solid #e2e8f0; text-align: center; }
    .back-link a { color: #334155; font-size: 0.83rem; font-weight: 600; text-decoration: none; }
    .back-link a:hover { color: #0d9488; }

    .success-view { text-align: center; padding: 12px 0; }
    .success-circle { width: 64px; height: 64px; border-radius: 50%; background: #dcfce7; color: #16a34a; display: inline-flex; align-items: center; justify-content: center; font-size: 2rem; margin-bottom: 16px; }

    @media (max-width: 960px) {
      .auth-shell { grid-template-columns: 1fr; }
      .hero-panel { display: none; }
      .form-panel { min-height: 100vh; background: linear-gradient(160deg, #0b2231 0%, #0d3a44 100%); }
      .mobile-brand { display: block; }
    }
  `]
})
export class ForgotPasswordComponent implements OnInit {
  step: 1 | 2 | 3 = 1;
  email = '';
  maskedEmail = '';
  code = '';
  urlToken = '';
  newPassword = '';
  confirmPassword = '';
  previewCode = '';
  expiresInMinutes = 15;
  showNew = false;
  showConfirm = false;
  loading = false;
  error = '';
  success = '';

  constructor(
    private auth: AuthService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.route.queryParams.subscribe(p => {
      if (p['token']) {
        this.urlToken = p['token'];
        this.email = p['email'] || '';
        this.step = 2;
      }
    });
  }

  get strengthScore(): number {
    const p = this.newPassword || '';
    let s = 0;
    if (p.length >= 6) s += 30;
    if (p.length >= 10) s += 20;
    if (/[A-Z]/.test(p) && /[a-z]/.test(p)) s += 25;
    if (/\d/.test(p)) s += 15;
    if (/[^A-Za-z0-9]/.test(p)) s += 10;
    return Math.min(100, s);
  }
  get strengthClass(): string { return this.strengthScore < 45 ? 'weak' : (this.strengthScore < 75 ? 'medium' : 'strong'); }
  get strengthText(): string { return this.strengthClass === 'weak' ? 'Weak password' : (this.strengthClass === 'medium' ? 'Medium strength' : 'Strong password'); }

  requestReset(): void {
    if (!this.email.trim() || !this.email.includes('@')) {
      this.error = 'Please enter a valid registered email address.';
      return;
    }
    this.loading = true;
    this.error = '';
    this.auth.forgotPassword(this.email.trim()).subscribe({
      next: (r) => {
        this.loading = false;
        this.maskedEmail = r.data?.emailMasked || this.email;
        this.previewCode = r.data?.previewCode || '';
        this.expiresInMinutes = r.data?.expiresInMinutes || 15;
        this.step = 2;
      },
      error: (e) => {
        this.loading = false;
        this.error = e.error?.message || 'Unable to send reset reference.';
      }
    });
  }

  submitReset(): void {
    this.error = '';
    if (!this.urlToken && (!this.email.trim() || !this.code.trim())) {
      this.error = 'Please enter your email and 6-digit reset code.';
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
    this.auth.resetPassword({
      email: this.email.trim(),
      code: this.code.trim(),
      token: this.urlToken || undefined,
      newPassword: this.newPassword
    }).subscribe({
      next: (r) => {
        this.loading = false;
        this.success = r.message;
        this.step = 3;
      },
      error: (e) => {
        this.loading = false;
        this.error = e.error?.message || 'Invalid or expired reset code.';
      }
    });
  }

  goLogin(): void {
    this.router.navigate(['/login']);
  }
}
