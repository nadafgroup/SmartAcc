import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
import { ReportService } from '../../services/report.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, RouterModule],
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.scss']
})
export class DashboardComponent implements OnInit {
  loading = true;
  stats: any[] = [
    { title: 'Active Accounts', value: '0', icon: 'bi-people-fill', color: 'primary', change: 'Ledgers' },
    { title: 'Account Groups', value: '0', icon: 'bi-folder2-open', color: 'success', change: 'Hierarchy' },
    { title: 'Total Vouchers', value: '0', icon: 'bi-journal-text', color: 'warning', change: 'Double-entry' },
    { title: 'Stock Valuation', value: '₹0.00', icon: 'bi-boxes', color: 'danger', change: 'Inventory' }
  ];
  recentVouchers: any[] = [];

  constructor(private reportService: ReportService) {}

  ngOnInit(): void {
    this.loadStats();
  }

  loadStats(): void {
    this.loading = true;
    this.reportService.getDashboardStats().subscribe({
      next: (res) => {
        const d = res.data || {};
        this.stats = [
          { title: 'Active Accounts', value: String(d.totalAccounts ?? 0), icon: 'bi-people-fill', color: 'primary', change: `${d.totalFirms ?? 0} Firm(s)` },
          { title: 'Account Groups', value: String(d.totalGroups ?? 0), icon: 'bi-folder2-open', color: 'success', change: `${d.totalProducts ?? 0} Products` },
          { title: 'Posted Vouchers', value: String(d.totalVouchers ?? 0), icon: 'bi-journal-text', color: 'warning', change: `Vol: ₹${Number(d.voucherVolume || 0).toLocaleString('en-IN')}` },
          { title: 'Stock Valuation', value: `₹${Number(d.stockValue || 0).toLocaleString('en-IN', { minimumFractionDigits: 2 })}`, icon: 'bi-boxes', color: 'danger', change: `Purchases: ${d.totalPurchases ?? 0}` }
        ];
        this.recentVouchers = d.recentVouchers || [];
        this.loading = false;
      },
      error: () => { this.loading = false; }
    });
  }
}
