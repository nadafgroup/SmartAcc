import { Routes } from '@angular/router';
import { LoginComponent } from './components/login/login.component';
import { LayoutComponent } from './components/layout/layout.component';

export const routes: Routes = [
  { path: '', redirectTo: '/login', pathMatch: 'full' },
  { path: 'login', component: LoginComponent },
  {
    path: 'forgot-password',
    loadComponent: () => import('./components/auth/forgot-password.component').then((m) => m.ForgotPasswordComponent)
  },
  {
    path: 'select-organization',
    loadComponent: () => import('./components/auth/select-organization.component').then((m) => m.SelectOrganizationComponent)
  },
  {
    path: '',
    component: LayoutComponent,
    children: [
      {
        path: 'dashboard',
        loadComponent: () => import('./components/dashboard/dashboard.component').then((m) => m.DashboardComponent)
      },
      // Masters
      {
        path: 'groups',
        loadComponent: () => import('./components/account-group/account-group.component').then((m) => m.AccountGroupComponent)
      },
      {
        path: 'accounts',
        loadComponent: () => import('./components/account-info/account-info.component').then((m) => m.AccountInfoComponent)
      },
      {
        path: 'primary-groups',
        loadComponent: () => import('./components/primary-group/primary-group.component').then((m) => m.PrimaryGroupComponent)
      },
      {
        path: 'main-groups',
        loadComponent: () => import('./components/main-groups/main-groups.component').then((m) => m.MainGroupsComponent)
      },
      {
        path: 'opening-balance',
        loadComponent: () => import('./components/opening-balance').then((m) => m.OpeningBalanceComponent)
      },
      {
        path: 'states',
        loadComponent: () => import('./components/state/state.component').then((m) => m.StateComponent)
      },
      {
        path: 'districts',
        loadComponent: () => import('./components/district/district.component').then((m) => m.DistrictComponent)
      },
      {
        path: 'talukas',
        loadComponent: () => import('./components/taluka/taluka.component').then((m) => m.TalukaComponent)
      },
      {
        path: 'places',
        loadComponent: () => import('./components/place/place.component').then((m) => m.PlaceComponent)
      },
      {
        path: 'products',
        loadComponent: () => import('./components/products/products.component').then((m) => m.ProductsComponent)
      },
      {
        path: 'masters/product-groups',
        loadComponent: () => import('./components/catalog/product-groups.component').then((m) => m.ProductGroupsComponent)
      },
      {
        path: 'masters/product-titles',
        loadComponent: () => import('./components/catalog/product-titles.component').then((m) => m.ProductTitlesComponent)
      },
      {
        path: 'masters/manufacturers',
        loadComponent: () => import('./components/catalog/manufacturers.component').then((m) => m.ManufacturersComponent)
      },
      {
        path: 'masters/technicals',
        loadComponent: () => import('./components/catalog/product-technicals.component').then((m) => m.ProductTechnicalsComponent)
      },
      {
        path: 'masters/hsn',
        loadComponent: () => import('./components/catalog/hsn-master.component').then((m) => m.HsnMasterComponent)
      },
      {
        path: 'masters/gst-rate-update',
        loadComponent: () => import('./components/catalog/product-gst-rates.component').then((m) => m.ProductGstRatesComponent)
      },
      {
        path: 'masters/godowns',
        loadComponent: () => import('./components/catalog/godowns.component').then((m) => m.GodownsComponent)
      },
      {
        path: 'masters/departments',
        loadComponent: () => import('./components/catalog/departments.component').then((m) => m.DepartmentsComponent)
      },
      {
        path: 'masters/product-opening',
        loadComponent: () => import('./components/catalog/product-opening.component').then((m) => m.ProductOpeningComponent)
      },
      {
        path: 'masters/price-list',
        loadComponent: () => import('./components/catalog/price-list.component').then((m) => m.PriceListComponent)
      },
      {
        path: 'masters/transports',
        loadComponent: () => import('./components/catalog/transports.component').then((m) => m.TransportsComponent)
      },
      {
        path: 'masters/narrations',
        loadComponent: () => import('./components/catalog/narrations.component').then((m) => m.NarrationsComponent)
      },
      {
        path: 'units',
        loadComponent: () => import('./components/units/units.component').then((m) => m.UnitsComponent)
      },
      {
        path: 'tax-rates',
        loadComponent: () => import('./components/tax-rates/tax-rates.component').then((m) => m.TaxRatesComponent)
      },
      // Data Entry (Vouchers, Finance Notes & Purchase)
      {
        path: 'vouchers',
        loadComponent: () => import('./components/vouchers/vouchers.component').then((m) => m.VouchersComponent)
      },
      {
        path: 'finance/receipt',
        data: { voucherType: 'Receipt' },
        loadComponent: () => import('./components/vouchers/vouchers.component').then((m) => m.VouchersComponent)
      },
      {
        path: 'finance/payment',
        data: { voucherType: 'Payment' },
        loadComponent: () => import('./components/vouchers/vouchers.component').then((m) => m.VouchersComponent)
      },
      {
        path: 'finance/contra',
        data: { voucherType: 'Contra' },
        loadComponent: () => import('./components/vouchers/vouchers.component').then((m) => m.VouchersComponent)
      },
      {
        path: 'finance/journal',
        data: { voucherType: 'Journal' },
        loadComponent: () => import('./components/vouchers/vouchers.component').then((m) => m.VouchersComponent)
      },
      {
        path: 'finance/credit-note',
        data: { noteType: 'CreditNote' },
        loadComponent: () => import('./components/finance/finance-note.component').then((m) => m.FinanceNoteComponent)
      },
      {
        path: 'finance/debit-note',
        data: { noteType: 'DebitNote' },
        loadComponent: () => import('./components/finance/finance-note.component').then((m) => m.FinanceNoteComponent)
      },
      {
        path: 'purchase/order',
        loadComponent: () => import('./components/purchase/purchase-order.component').then((m) => m.PurchaseOrderComponent)
      },
      {
        path: 'purchase/inward',
        loadComponent: () => import('./components/purchase/purchase-inward.component').then((m) => m.PurchaseInwardComponent)
      },
      {
        path: 'purchase/invoice',
        loadComponent: () => import('./components/purchase-invoices/purchase-invoices.component').then((m) => m.PurchaseInvoicesComponent)
      },
      {
        path: 'purchase/return',
        loadComponent: () => import('./components/purchase/purchase-return.component').then((m) => m.PurchaseReturnComponent)
      },
      {
        path: 'purchase/other',
        loadComponent: () => import('./components/purchase/other-purchase.component').then((m) => m.OtherPurchaseComponent)
      },
      {
        path: 'purchase/branch',
        loadComponent: () => import('./components/purchase/branch-purchase.component').then((m) => m.BranchPurchaseComponent)
      },
      // Sales (Trading & Non-Trading)
      {
        path: 'sales/quotation',
        loadComponent: () => import('./components/sales/sales-quotation.component').then((m) => m.SalesQuotationComponent)
      },
      {
        path: 'sales/order',
        loadComponent: () => import('./components/sales/sales-order.component').then((m) => m.SalesOrderComponent)
      },
      {
        path: 'sales/challan',
        loadComponent: () => import('./components/sales/delivery-challan.component').then((m) => m.DeliveryChallanComponent)
      },
      {
        path: 'sales/invoice',
        loadComponent: () => import('./components/sales/sales-invoice.component').then((m) => m.SalesInvoiceComponent)
      },
      {
        path: 'sales/return',
        loadComponent: () => import('./components/sales/sales-return.component').then((m) => m.SalesReturnComponent)
      },
      {
        path: 'sales/other',
        loadComponent: () => import('./components/sales/other-sales.component').then((m) => m.OtherSalesComponent)
      },
      {
        path: 'sales/branch',
        loadComponent: () => import('./components/sales/branch-sales.component').then((m) => m.BranchSalesComponent)
      },
      {
        path: 'sales/einvoice-eway',
        loadComponent: () => import('./components/sales/einvoice-eway-hub.component').then((m) => m.EInvoiceEWayHubComponent)
      },
      // Accounting Reports
      {
        path: 'reports/daybook',
        loadComponent: () => import('./components/reports/daybook-report.component').then((m) => m.DaybookReportComponent)
      },
      {
        path: 'reports/ledger',
        loadComponent: () => import('./components/reports/ledger-report.component').then((m) => m.LedgerReportComponent)
      },
      {
        path: 'reports/trial-balance',
        loadComponent: () => import('./components/reports/trial-balance-report.component').then((m) => m.TrialBalanceReportComponent)
      },
      {
        path: 'reports/trading-account',
        loadComponent: () => import('./components/reports/trading-account-report.component').then((m) => m.TradingAccountReportComponent)
      },
      {
        path: 'reports/profit-loss',
        loadComponent: () => import('./components/reports/profit-loss-report.component').then((m) => m.ProfitLossReportComponent)
      },
      {
        path: 'reports/balance-sheet',
        loadComponent: () => import('./components/reports/balance-sheet-report.component').then((m) => m.BalanceSheetReportComponent)
      },
      {
        path: 'reports/stock-summary',
        loadComponent: () => import('./components/reports/stock-summary-report.component').then((m) => m.StockSummaryReportComponent)
      },
      {
        path: 'reports/powerbi',
        loadComponent: () => import('./components/reports/powerbi-hub.component').then((m) => m.PowerBiHubComponent)
      },
      // Admin
      {
        path: 'firms',
        loadComponent: () => import('./components/firm/firm.component').then((m) => m.FirmComponent)
      },
      {
        path: 'branches',
        loadComponent: () => import('./components/branches/branches.component').then((m) => m.BranchesComponent)
      },
      {
        path: 'financial-year',
        loadComponent: () => import('./components/financial-year/financial-year.component').then((m) => m.FinancialYearComponent)
      },
      {
        path: 'users',
        loadComponent: () => import('./components/users/users.component').then((m) => m.UsersComponent)
      },
      {
        path: 'admin/roles',
        loadComponent: () => import('./components/admin/roles.component').then((m) => m.RolesComponent)
      },
      {
        path: 'admin/permissions',
        loadComponent: () => import('./components/admin/role-permissions.component').then((m) => m.RolePermissionsComponent)
      },
      {
        path: 'admin/module-access',
        loadComponent: () => import('./components/admin/module-access.component').then((m) => m.ModuleAccessComponent)
      },
      {
        path: 'admin/user-access',
        loadComponent: () => import('./components/admin/user-access.component').then((m) => m.UserAccessComponent)
      },
      {
        path: 'admin/audit-logs',
        loadComponent: () => import('./components/admin/audit-logs.component').then((m) => m.AuditLogsComponent)
      },
      {
        path: 'change-password',
        loadComponent: () => import('./components/auth/change-password.component').then((m) => m.ChangePasswordComponent)
      },
      {
        path: 'admin/configuration',
        loadComponent: () => import('./components/admin/system-config.component').then((m) => m.SystemConfigComponent)
      },
      {
        path: 'admin/app-settings',
        loadComponent: () => import('./components/admin/app-settings.component').then((m) => m.AppSettingsComponent)
      },
      {
        path: 'admin/print-settings',
        loadComponent: () => import('./components/admin/print-settings.component').then((m) => m.PrintSettingsComponent)
      }
    ]
  },
  { path: '**', redirectTo: '/login' }
];
