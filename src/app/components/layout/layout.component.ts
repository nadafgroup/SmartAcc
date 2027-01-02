import { Component, OnInit, OnDestroy, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterOutlet } from '@angular/router';
import { Subscription } from 'rxjs';
import { NavbarComponent } from '../navbar/navbar.component';
import { SidebarComponent } from '../sidebar/sidebar.component';
import { FinancialYearService, FinancialYear } from '../../services/financial-year.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { SecurityService } from '../../services/security.service';
import { AuthService } from '../../services/auth.service';

export interface WorkspaceModule {
  id: 'master' | 'purchase' | 'sales' | 'finance' | 'admin';
  title: string;
  subtitle: string;
  badge: string;
  icon: string;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-layout',
  standalone: true,
  imports: [CommonModule, RouterOutlet, NavbarComponent, SidebarComponent],
  templateUrl: './layout.component.html',
  styleUrls: ['./layout.component.scss']
})
export class LayoutComponent implements OnInit, OnDestroy {
  activeMenu: string = 'master';
  sidebarOpen: boolean = false;
  sidebarCollapsed: boolean = false;
  modulesDrawerOpen: boolean = false;

  financialYearsList: FinancialYear[] = [];
  financialYears: string[] = ['20262027'];
  selectedYear: string = '20262027';
  orgBranchName: string = '';
  orgFirmName: string = '';
  allowedModules: string[] = ['master', 'purchase', 'sales', 'finance', 'admin'];
  private subs: Subscription[] = [];

  workspaces: WorkspaceModule[] = [
    {
      id: 'master',
      title: 'Masters',
      subtitle: 'Account Ledger, Groups, Catalog & Locations',
      badge: 'MST',
      icon: 'bi-layers-fill'
    },
    {
      id: 'purchase',
      title: 'Purchase',
      subtitle: 'Orders, GRN, Invoices, Debit Notes & Bills',
      badge: 'PUR',
      icon: 'bi-bag-check-fill'
    },
    {
      id: 'sales',
      title: 'Sales',
      subtitle: 'Orders, Challans, Invoices, Credit Notes & Bills',
      badge: 'SAL',
      icon: 'bi-cart-check-fill'
    },
    {
      id: 'finance',
      title: 'Finance',
      subtitle: 'Vouchers, Opening Balances & Financial Reports',
      badge: 'FIN',
      icon: 'bi-coin'
    },
    {
      id: 'admin',
      title: 'Administration',
      subtitle: 'Company Profile, Branches, Security & Audit',
      badge: 'ADM',
      icon: 'bi-shield-check'
    }
  ];

  constructor(
    private fyService: FinancialYearService,
    private workspaceCtx: WorkspaceContextService,
    private securityService: SecurityService,
    private authService: AuthService
  ) {}

  get visibleWorkspaces(): WorkspaceModule[] {
    return this.workspaces.filter(ws => this.allowedModules.includes(ws.id));
  }

  ngOnInit(): void {
    this.subs.push(
      this.workspaceCtx.context$.subscribe((ctx) => {
        if (ctx) {
          this.orgBranchName = ctx.branchName || '';
          this.orgFirmName = ctx.firmName || '';
          if (ctx.yearCode) this.selectedYear = ctx.yearCode;
        }
      }),
      this.securityService.moduleAccessChanged$.subscribe(() => this.loadAllowedModules())
    );
    this.loadAllowedModules();

    this.fyService.getAll().subscribe({
      next: (res: any) => {
        const list: FinancialYear[] = Array.isArray(res) ? res : (res?.data || []);
        if (list.length > 0) {
          this.financialYearsList = list;
          this.financialYears = list.map((fy: FinancialYear) => fy.YearCode || fy.YearName).filter(Boolean);
          const ctx = this.workspaceCtx.getContext();
          this.fyService.setFinancialYears(list, ctx?.yearCode || null);
          const active = this.fyService.getActiveYear();
          this.selectedYear = active ? (active.YearCode || active.YearName) : this.financialYears[0];
        }
      },
      error: () => {}
    });
  }

  ngOnDestroy(): void {
    this.subs.forEach(s => s.unsubscribe());
  }

  private loadAllowedModules(): void {
    const user = this.authService.getCurrentUser();
    const userId = user?.UserID || user?.userId || user?.id;
    const roleId = user?.RoleID || user?.roleId;
    if (!userId) return;
    this.securityService.getMyModules(userId, roleId).subscribe({
      next: (res) => {
        const list: string[] = Array.isArray(res?.data) ? res.data : [];
        if (list.length > 0) {
          this.allowedModules = list;
          if (!this.allowedModules.includes(this.activeMenu)) {
            this.activeMenu = this.allowedModules[0];
          }
        }
      },
      error: () => {}
    });
  }

  onMenuSelected(menuId: string): void {
    this.activeMenu = menuId;
    this.modulesDrawerOpen = false;
  }

  onYearChanged(year: string): void {
    this.selectedYear = year;
    const found = this.financialYearsList.find((fy) => (fy.YearCode || fy.YearName) === year) || null;
    if (found) {
      this.fyService.setActiveYear(found);
      const ctx = this.workspaceCtx.getContext();
      if (ctx) {
        this.workspaceCtx.setContext({
          ...ctx,
          financialYearId: found.FinancialYearID ? Number(found.FinancialYearID) : null,
          yearCode: found.YearCode || found.YearName || ctx.yearCode,
          yearName: found.YearName || found.YearCode || ctx.yearName,
          startDate: found.StartDate || ctx.startDate,
          endDate: found.EndDate || ctx.endDate
        });
      }
    }
  }

  onToggleSidebar(): void {
    if (window.innerWidth <= 768) {
      this.sidebarOpen = !this.sidebarOpen;
    } else {
      this.sidebarCollapsed = !this.sidebarCollapsed;
    }
  }

  onSidebarClose(): void {
    this.sidebarOpen = false;
  }

  toggleModulesDrawer(): void {
    this.modulesDrawerOpen = !this.modulesDrawerOpen;
  }

  closeModulesDrawer(): void {
    this.modulesDrawerOpen = false;
  }
}
