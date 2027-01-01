import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterOutlet } from '@angular/router';
import { NavbarComponent } from '../navbar/navbar.component';
import { SidebarComponent } from '../sidebar/sidebar.component';
import { FinancialYearService, FinancialYear } from '../../services/financial-year.service';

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
export class LayoutComponent implements OnInit {
  activeMenu: string = 'master';
  sidebarOpen: boolean = false;
  sidebarCollapsed: boolean = false;
  modulesDrawerOpen: boolean = false;

  financialYearsList: FinancialYear[] = [];
  financialYears: string[] = ['20262027'];
  selectedYear: string = '20262027';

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

  constructor(private fyService: FinancialYearService) {}

  ngOnInit(): void {
    this.fyService.getAll().subscribe({
      next: (res: any) => {
        const list: FinancialYear[] = Array.isArray(res) ? res : (res?.data || []);
        if (list.length > 0) {
          this.financialYearsList = list;
          this.financialYears = list.map((fy: FinancialYear) => fy.YearCode || fy.YearName).filter(Boolean);
          this.fyService.setFinancialYears(list);
          const active = this.fyService.getActiveYear();
          this.selectedYear = active ? (active.YearCode || active.YearName) : this.financialYears[0];
        }
      },
      error: () => {
        // Keep default 20262027 fallback
      }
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
