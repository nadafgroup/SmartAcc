import { Component, Input, OnChanges, SimpleChanges, Output, EventEmitter, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink, RouterLinkActive } from '@angular/router';

interface SidebarItem {
  id: string;
  label: string;
  icon: string;
  route: string;
}

interface SidebarGroup {
  title: string;
  icon: string;
  expanded: boolean;
  items: SidebarItem[];
}

interface ModuleConfig {
  title: string;
  badge: string;
  icon: string;
  groups: SidebarGroup[];
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-sidebar',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, RouterLinkActive],
  templateUrl: './sidebar.component.html',
  styleUrls: ['./sidebar.component.scss']
})
export class SidebarComponent implements OnChanges {
  @Input() activeMenu: string = 'master';
  @Input() isOpen: boolean = false;
  @Input() isCollapsed: boolean = false;
  @Output() closeSidebar = new EventEmitter<void>();

  searchTerm: string = '';
  moduleTitle: string = 'Masters';
  moduleBadge: string = 'MST';
  moduleIcon: string = 'bi-layers-fill';
  sidebarGroups: SidebarGroup[] = [];
  filteredGroups: SidebarGroup[] = [];

  private menus: { [key: string]: ModuleConfig } = {
    master: {
      title: 'Masters',
      badge: 'MST',
      icon: 'bi-layers-fill',
      groups: [
        {
          title: 'Chart of Accounts',
          icon: 'bi-person-lines-fill',
          expanded: true,
          items: [
            { id: 'account-info', label: 'Account Ledger', icon: 'bi-person-vcard', route: '/accounts' },
            { id: 'account-groups', label: 'Account Group', icon: 'bi-folder2-open', route: '/groups' },
            { id: 'main-groups', label: 'Main Group', icon: 'bi-diagram-2', route: '/main-groups' },
            { id: 'primary-group', label: 'Primary Group', icon: 'bi-folder', route: '/primary-groups' },
            { id: 'opening-balance', label: 'Account Opening Balance', icon: 'bi-wallet2', route: '/opening-balance' }
          ]
        },
        {
          title: 'Inventory',
          icon: 'bi-box-seam',
          expanded: true,
          items: [
            { id: 'products', label: 'Product Catalog', icon: 'bi-box-seam', route: '/products' },
            { id: 'product-titles', label: 'Product Titles', icon: 'bi-tags', route: '/masters/product-titles' },
            { id: 'manufacturers', label: 'Manufacturer', icon: 'bi-building', route: '/masters/manufacturers' },
            { id: 'technicals', label: 'Technical / Content', icon: 'bi-eyedropper', route: '/masters/technicals' },
            { id: 'units', label: 'Unit Master', icon: 'bi-rulers', route: '/units' },
            { id: 'product-groups', label: 'Product Groups', icon: 'bi-collection', route: '/masters/product-groups' },
            { id: 'godowns', label: 'Godown Info', icon: 'bi-houses', route: '/masters/godowns' },
            { id: 'departments', label: 'Departments', icon: 'bi-diagram-3', route: '/masters/departments' },
            { id: 'price-list', label: 'Price List Update', icon: 'bi-cash-coin', route: '/masters/price-list' },
            { id: 'product-opening', label: 'Product Opening', icon: 'bi-box-arrow-in-right', route: '/masters/product-opening' },
            { id: 'transports', label: 'Transports', icon: 'bi-truck', route: '/masters/transports' },
            { id: 'narrations', label: 'Narration Info', icon: 'bi-chat-left-text', route: '/masters/narrations' }
          ]
        },
        {
          title: 'Taxation',
          icon: 'bi-percent',
          expanded: true,
          items: [
            { id: 'hsn-master', label: 'HSN / SAC Master', icon: 'bi-upc-scan', route: '/masters/hsn' },
            { id: 'gst-rate-update', label: 'GST Rate Item-Wise Update', icon: 'bi-percent', route: '/masters/gst-rate-update' },
            { id: 'tax-rates', label: 'GST / Tax Rate Master', icon: 'bi-calculator', route: '/tax-rates' }
          ]
        },
        {
          title: 'Location',
          icon: 'bi-geo-alt',
          expanded: true,
          items: [
            { id: 'state', label: 'States', icon: 'bi-globe2', route: '/states' },
            { id: 'district', label: 'Districts', icon: 'bi-map', route: '/districts' },
            { id: 'taluka', label: 'Talukas / Tehsils', icon: 'bi-building', route: '/talukas' },
            { id: 'place', label: 'Cities & Villages', icon: 'bi-pin-map', route: '/places' }
          ]
        }
      ]
    },
    purchase: {
      title: 'Purchase',
      badge: 'PUR',
      icon: 'bi-bag-check-fill',
      groups: [
        {
          title: 'Trading Purchases',
          icon: 'bi-bag',
          expanded: true,
          items: [
            { id: 'purchase-order', label: 'Purchase Orders', icon: 'bi-file-earmark-text', route: '/purchase/order' },
            { id: 'purchase-inward', label: 'Goods Receipt (GRN)', icon: 'bi-box-arrow-in-down', route: '/purchase/inward' },
            { id: 'purchase-invoice', label: 'Purchase Invoices', icon: 'bi-receipt', route: '/purchase/invoice' },
            { id: 'purchase-return', label: 'Purchase Returns (Debit Note)', icon: 'bi-arrow-return-left', route: '/purchase/return' },
            { id: 'branch-purchase', label: 'Branch Purchase', icon: 'bi-building-down', route: '/purchase/branch' }
          ]
        },
        {
          title: 'Non-Trading Purchases',
          icon: 'bi-receipt-cutoff',
          expanded: true,
          items: [
            { id: 'other-purchase', label: 'Service & Asset Bills', icon: 'bi-receipt-cutoff', route: '/purchase/other' }
          ]
        },
        {
          title: 'Directory & Reports',
          icon: 'bi-bar-chart',
          expanded: true,
          items: [
            { id: 'suppliers', label: 'Supplier Directory', icon: 'bi-people', route: '/accounts' },
            { id: 'products', label: 'Product Catalog', icon: 'bi-box-seam', route: '/products' },
            { id: 'stock-summary', label: 'Inventory Stock Summary', icon: 'bi-boxes', route: '/reports/stock-summary' },
            { id: 'daybook', label: 'Daily Day Book', icon: 'bi-calendar-day', route: '/reports/daybook' }
          ]
        }
      ]
    },
    sales: {
      title: 'Sales',
      badge: 'SAL',
      icon: 'bi-cart-check-fill',
      groups: [
        {
          title: 'Trading Sales',
          icon: 'bi-cart3',
          expanded: true,
          items: [
            { id: 'sales-quotation', label: 'Sales Quotation', icon: 'bi-file-earmark-ruled', route: '/sales/quotation' },
            { id: 'sales-order', label: 'Sales Orders', icon: 'bi-file-earmark-check', route: '/sales/order' },
            { id: 'delivery-challan', label: 'Delivery Challans (DC)', icon: 'bi-truck', route: '/sales/challan' },
            { id: 'sales-invoice', label: 'Sales Invoices', icon: 'bi-receipt', route: '/sales/invoice' },
            { id: 'sales-return', label: 'Sales Returns (Credit Note)', icon: 'bi-arrow-return-right', route: '/sales/return' },
            { id: 'branch-sales', label: 'Branch Sales', icon: 'bi-building-up', route: '/sales/branch' }
          ]
        },
        {
          title: 'Non-Trading Sales',
          icon: 'bi-cash-stack',
          expanded: true,
          items: [
            { id: 'other-sales', label: 'Service & Income Bills', icon: 'bi-cash-stack', route: '/sales/other' }
          ]
        },
        {
          title: 'Compliance & E-Invoice',
          icon: 'bi-qr-code-scan',
          expanded: true,
          items: [
            { id: 'einvoice-eway', label: 'E-Invoice & E-Way Hub', icon: 'bi-qr-code-scan', route: '/sales/einvoice-eway' }
          ]
        },
        {
          title: 'Directory & Reports',
          icon: 'bi-bar-chart',
          expanded: true,
          items: [
            { id: 'customers', label: 'Customer Directory', icon: 'bi-people', route: '/accounts' },
            { id: 'products', label: 'Product Catalog', icon: 'bi-box-seam', route: '/products' },
            { id: 'stock-summary', label: 'Inventory Stock Summary', icon: 'bi-boxes', route: '/reports/stock-summary' },
            { id: 'daybook', label: 'Daily Day Book', icon: 'bi-calendar-day', route: '/reports/daybook' }
          ]
        }
      ]
    },
    finance: {
      title: 'Finance',
      badge: 'FIN',
      icon: 'bi-coin',
      groups: [
        {
          title: 'Accounting Entries',
          icon: 'bi-journal-plus',
          expanded: true,
          items: [
            { id: 'fin-receipt', label: 'Receipt', icon: 'bi-cash-coin', route: '/finance/receipt' },
            { id: 'fin-payment', label: 'Payment', icon: 'bi-credit-card', route: '/finance/payment' },
            { id: 'fin-contra', label: 'Contra', icon: 'bi-arrow-left-right', route: '/finance/contra' },
            { id: 'fin-journal', label: 'Journal', icon: 'bi-journal-check', route: '/finance/journal' },
            { id: 'fin-credit-note', label: 'Credit Note', icon: 'bi-file-earmark-minus', route: '/finance/credit-note' },
            { id: 'fin-debit-note', label: 'Debit Note', icon: 'bi-file-earmark-plus', route: '/finance/debit-note' },
            { id: 'vouchers', label: 'All Vouchers', icon: 'bi-journal-text', route: '/vouchers' },
            { id: 'opening-balance', label: 'Account Opening Balance', icon: 'bi-wallet2', route: '/opening-balance' }
          ]
        },
        {
          title: 'Financial Statements',
          icon: 'bi-pie-chart',
          expanded: true,
          items: [
            { id: 'daybook', label: 'Daily Day Book', icon: 'bi-calendar-day', route: '/reports/daybook' },
            { id: 'ledger', label: 'Ledger Statement', icon: 'bi-journal-bookmark', route: '/reports/ledger' },
            { id: 'trial-balance', label: 'Trial Balance', icon: 'bi-bar-chart-line', route: '/reports/trial-balance' },
            { id: 'trading-account', label: 'Trading Account', icon: 'bi-arrow-left-right', route: '/reports/trading-account' },
            { id: 'profit-loss', label: 'Profit & Loss Statement', icon: 'bi-graph-up-arrow', route: '/reports/profit-loss' },
            { id: 'balance-sheet', label: 'Balance Sheet', icon: 'bi-bank', route: '/reports/balance-sheet' },
            { id: 'stock-summary', label: 'Inventory Stock Summary', icon: 'bi-boxes', route: '/reports/stock-summary' },
            { id: 'powerbi', label: 'Power BI Analytics Hub', icon: 'bi-bar-chart-steps', route: '/reports/powerbi' }
          ]
        }
      ]
    },
    admin: {
      title: 'Administration',
      badge: 'ADM',
      icon: 'bi-shield-check',
      groups: [
        {
          title: 'Company Setup',
          icon: 'bi-building-gear',
          expanded: true,
          items: [
            { id: 'firm', label: 'Company / Firm Profile', icon: 'bi-building', route: '/firms' },
            { id: 'branches', label: 'Branch Locations', icon: 'bi-diagram-3', route: '/branches' },
            { id: 'financial-year', label: 'Financial Years', icon: 'bi-calendar3', route: '/financial-year' },
            { id: 'sys-config', label: 'GST & Accounting Config', icon: 'bi-gear-wide-connected', route: '/admin/configuration' },
            { id: 'app-settings', label: 'Application Settings', icon: 'bi-sliders2', route: '/admin/app-settings' },
            { id: 'print-settings', label: 'Voucher Print Profiles', icon: 'bi-printer', route: '/admin/print-settings' }
          ]
        },
        {
          title: 'Security & Access',
          icon: 'bi-shield-lock',
          expanded: true,
          items: [
            { id: 'roles', label: 'Security Roles', icon: 'bi-shield-check', route: '/admin/roles' },
            { id: 'module-access', label: 'Module Access Control', icon: 'bi-grid-1x2', route: '/admin/module-access' },
            { id: 'permissions', label: 'Role Permission Matrix', icon: 'bi-key', route: '/admin/permissions' },
            { id: 'users', label: 'User Directory', icon: 'bi-people', route: '/users' },
            { id: 'user-access', label: 'User Access & Credentials', icon: 'bi-person-lock', route: '/admin/user-access' },
            { id: 'change-password', label: 'Change Password', icon: 'bi-key', route: '/change-password' },
            { id: 'audit-logs', label: 'Audit Trail & Logs', icon: 'bi-clock-history', route: '/admin/audit-logs' }
          ]
        }
      ]
    }
  };

  constructor() {
    this.loadMenu('master');
  }

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['activeMenu']) {
      this.loadMenu(this.activeMenu);
    }
  }

  loadMenu(menuId: string): void {
    const cfg = this.menus[menuId] || this.menus['master'];
    this.moduleTitle = cfg.title;
    this.moduleBadge = cfg.badge;
    this.moduleIcon = cfg.icon;
    this.searchTerm = '';
    this.sidebarGroups = cfg.groups.map((g) => ({ ...g }));
    this.applySearch();
  }

  applySearch(): void {
    const q = this.searchTerm.trim().toLowerCase();
    if (!q) {
      this.filteredGroups = this.sidebarGroups;
      return;
    }
    this.filteredGroups = this.sidebarGroups
      .map((g) => ({
        ...g,
        expanded: true,
        items: g.items.filter((i) => i.label.toLowerCase().includes(q))
      }))
      .filter((g) => g.items.length > 0);
  }

  toggleGroup(group: SidebarGroup): void {
    group.expanded = !group.expanded;
  }

  onCloseSidebar(): void {
    this.closeSidebar.emit();
  }
}
