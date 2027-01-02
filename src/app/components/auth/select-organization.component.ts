import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { HttpClient } from '@angular/common/http';
import { forkJoin } from 'rxjs';
import { BrandLogoComponent } from '../../shared/brand-logo/brand-logo.component';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { FinancialYearService, FinancialYear } from '../../services/financial-year.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-select-organization',
  standalone: true,
  imports: [CommonModule, FormsModule, BrandLogoComponent],
  template: `
    <div class="org-shell">
      <div class="org-card">
        <div class="org-left">
          <div class="org-brand">
            <app-brand-logo size="md" theme="light" [showText]="true"></app-brand-logo>
          </div>

          <h2>Select Your Organization</h2>
          <p class="org-sub">Choose your active firm, branch, and financial year to continue.</p>

          <div *ngIf="error" class="org-alert"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}</div>

          <div class="org-field">
            <label for="orgFirm">Organization</label>
            <select id="orgFirm" class="form-select" [(ngModel)]="selectedFirmId" (ngModelChange)="onFirmChange()" [disabled]="loading">
              <option *ngFor="let f of firms" [ngValue]="f.FirmID">{{ f.TradeName || f.LegalName }}</option>
            </select>
          </div>

          <div class="org-field">
            <label for="orgBranch">Branch</label>
            <select id="orgBranch" class="form-select" [(ngModel)]="selectedBranchId" [disabled]="loading">
              <option *ngFor="let b of filteredBranches" [ngValue]="b.BranchID">{{ b.Name }}</option>
              <option *ngIf="filteredBranches.length === 0" [ngValue]="null">Main Branch</option>
            </select>
          </div>

          <div class="org-field">
            <label for="orgYear">Financial Year</label>
            <select id="orgYear" class="form-select" [(ngModel)]="selectedYearId" [disabled]="loading">
              <option *ngFor="let fy of filteredYears" [ngValue]="fy.FinancialYearID">{{ fy.YearCode || fy.YearName }}</option>
            </select>
          </div>

          <button type="button" class="btn-org-submit" (click)="onSubmit()" [disabled]="loading || !selectedFirmId">
            <span *ngIf="!loading">Submit</span>
            <span *ngIf="loading">Loading...</span>
          </button>
        </div>

        <div class="org-right" aria-hidden="true">
          <svg viewBox="0 0 380 300" xmlns="http://www.w3.org/2000/svg" class="org-illustration">
            <ellipse cx="195" cy="175" rx="145" ry="96" fill="#eef2ff" />
            <rect x="64" y="138" width="48" height="36" rx="4" fill="#94a3b8" />
            <rect x="118" y="138" width="48" height="36" rx="4" fill="#64748b" />
            <rect x="64" y="96" width="48" height="36" rx="4" fill="#64748b" />
            <rect x="118" y="96" width="48" height="36" rx="4" fill="#475569" />
            <rect x="91" y="54" width="48" height="36" rx="4" fill="#94a3b8" />
            <rect x="64" y="180" width="48" height="36" rx="4" fill="#475569" />
            <rect x="118" y="180" width="48" height="36" rx="4" fill="#64748b" />
            <rect x="52" y="219" width="128" height="8" rx="4" fill="#334155" />
            <circle cx="72" cy="233" r="10" fill="#1e293b" />
            <circle cx="158" cy="233" r="10" fill="#1e293b" />
            <path d="M180 219 L206 116 L224 116" fill="none" stroke="#1e293b" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" />
            <circle cx="242" cy="68" r="13" fill="#0f2447" />
            <path d="M226 86 C238 80 258 84 264 106 L278 168 L254 174 L240 128 L216 122 L226 86 Z" fill="#0d9488" />
            <path d="M236 168 L224 236 L242 238 L258 176 Z" fill="#1a3a70" />
            <path d="M258 168 L272 236 L290 236 L276 170 Z" fill="#0f2447" />
            <ellipse cx="226" cy="240" rx="14" ry="5" fill="#0f172a" />
            <ellipse cx="284" cy="240" rx="14" ry="5" fill="#0f172a" />
            <path d="M35 245 Q55 215 62 245 Q72 222 80 245" fill="#14b8a6" opacity="0.65" />
          </svg>
        </div>
      </div>
    </div>
  `,
  styles: [`
    .org-shell {
      min-height: 100vh;
      min-height: 100dvh;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 20px;
      background: linear-gradient(155deg, #dbeafe 0%, #e0f2fe 50%, #f0fdfa 100%);
    }
    .org-card {
      width: 100%;
      max-width: 920px;
      background: #f8fafc;
      border-radius: 16px;
      box-shadow: 0 20px 50px rgba(15, 36, 71, 0.14);
      border: 1px solid #e2e8f0;
      display: grid;
      grid-template-columns: 1fr 1fr;
      overflow: hidden;
    }
    .org-left {
      padding: 40px 44px;
      background: #ffffff;
      display: flex;
      flex-direction: column;
      gap: 12px;
    }
    .org-brand { margin-bottom: 6px; }
    h2 {
      margin: 0;
      font-size: 1.45rem;
      font-weight: 800;
      color: #0f2447;
      letter-spacing: -0.02em;
    }
    .org-sub {
      margin: -4px 0 8px;
      font-size: 0.84rem;
      color: #64748b;
    }
    .org-alert {
      padding: 9px 12px;
      border-radius: 8px;
      background: #fef2f2;
      border: 1px solid #fecaca;
      color: #991b1b;
      font-size: 0.82rem;
    }
    .org-field {
      display: flex;
      flex-direction: column;
      gap: 5px;
      label {
        font-size: 0.8rem;
        font-weight: 600;
        color: #334155;
      }
      select {
        height: 44px;
        font-size: 0.9rem;
        font-weight: 600;
        border-radius: 8px;
        border: 1.5px solid #cbd5e1;
        background-color: #f8fafc;
      }
    }
    .btn-org-submit {
      margin-top: 12px;
      height: 46px;
      border: none;
      border-radius: 999px;
      background: linear-gradient(135deg, #0f172a 0%, #0f2447 100%);
      color: #ffffff;
      font-size: 0.94rem;
      font-weight: 700;
      cursor: pointer;
      box-shadow: 0 8px 20px rgba(15, 23, 42, 0.2);
      transition: transform 0.14s ease, filter 0.14s ease;
      &:hover:not(:disabled) { transform: translateY(-1px); filter: brightness(1.08); }
      &:disabled { opacity: 0.6; cursor: not-allowed; }
    }
    .org-right {
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 28px;
      background: #f8fafc;
    }
    .org-illustration { width: 100%; max-width: 380px; height: auto; }
    @media (max-width: 780px) {
      .org-card { grid-template-columns: 1fr; max-width: 440px; }
      .org-right { display: none; }
      .org-left { padding: 30px 24px; }
    }
  `]
})
export class SelectOrganizationComponent implements OnInit {
  firms: any[] = [];
  branches: any[] = [];
  years: FinancialYear[] = [];

  selectedFirmId: number | null = null;
  selectedBranchId: number | null = null;
  selectedYearId: number | null = null;
  loading = true;
  error = '';

  constructor(
    private http: HttpClient,
    private router: Router,
    private workspaceCtx: WorkspaceContextService,
    private fyService: FinancialYearService
  ) {}

  get filteredBranches(): any[] {
    const match = this.branches.filter(b => !this.selectedFirmId || Number(b.FirmID) === Number(this.selectedFirmId));
    return match.length ? match : this.branches;
  }

  get filteredYears(): FinancialYear[] {
    const match = this.years.filter(y => !this.selectedFirmId || Number(y.FirmID) === Number(this.selectedFirmId));
    return match.length ? match : this.years;
  }

  ngOnInit(): void {
    forkJoin({
      firms: this.http.get<any>('/api/firms'),
      branches: this.http.get<any>('/api/branches'),
      years: this.fyService.getAll()
    }).subscribe({
      next: ({ firms, branches, years }) => {
        this.firms = Array.isArray(firms) ? firms : (firms?.data || []);
        this.branches = Array.isArray(branches) ? branches : (branches?.data || []);
        this.years = Array.isArray(years) ? years : (years?.data || []);

        const prev = this.workspaceCtx.getContext();
        const defaultFirm = (prev && this.firms.find(f => Number(f.FirmID) === Number(prev.firmId))) || this.firms[0];
        this.selectedFirmId = defaultFirm ? Number(defaultFirm.FirmID) : null;
        this.onFirmChange(prev);
        this.loading = false;
      },
      error: () => {
        this.error = 'Failed to load organizations. Please check server connection.';
        this.loading = false;
      }
    });
  }

  onFirmChange(prev?: any): void {
    const bList = this.filteredBranches;
    const prevBranch = prev ? bList.find(b => Number(b.BranchID) === Number(prev.branchId)) : null;
    this.selectedBranchId = prevBranch ? Number(prevBranch.BranchID) : (bList[0] ? Number(bList[0].BranchID) : null);

    const yList = this.filteredYears;
    const prevYear = prev ? yList.find(y => Number(y.FinancialYearID) === Number(prev.financialYearId)) : null;
    const currentYear = yList.find(y => y.IsCurrent);
    const chosenY = prevYear || currentYear || yList[0];
    this.selectedYearId = chosenY?.FinancialYearID ? Number(chosenY.FinancialYearID) : null;
  }

  onSubmit(): void {
    const firm = this.firms.find(f => Number(f.FirmID) === Number(this.selectedFirmId));
    const branch = this.filteredBranches.find(b => Number(b.BranchID) === Number(this.selectedBranchId));
    const fy = this.filteredYears.find(y => Number(y.FinancialYearID) === Number(this.selectedYearId)) || null;

    if (!firm) {
      this.error = 'Please select an organization.';
      return;
    }

    this.workspaceCtx.setContext({
      firmId: Number(firm.FirmID),
      firmName: firm.TradeName || firm.LegalName || 'Organization',
      branchId: branch ? Number(branch.BranchID) : null,
      branchName: branch ? branch.Name : 'Main Branch',
      financialYearId: fy?.FinancialYearID ? Number(fy.FinancialYearID) : null,
      yearCode: fy?.YearCode || fy?.YearName || '20262027',
      yearName: fy?.YearName || fy?.YearCode || '20262027',
      startDate: fy?.StartDate || '',
      endDate: fy?.EndDate || ''
    });

    if (fy) {
      this.fyService.setFinancialYears(this.years, fy.YearCode || fy.YearName);
    }

    this.router.navigate(['/dashboard']);
  }
}
