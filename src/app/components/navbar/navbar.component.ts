import { Component, Output, EventEmitter, Input, HostListener, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { BrandLogoComponent } from '../../shared/brand-logo/brand-logo.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-navbar',
  standalone: true,
  imports: [CommonModule, FormsModule, BrandLogoComponent],
  templateUrl: './navbar.component.html',
  styleUrls: ['./navbar.component.scss']
})
export class NavbarComponent {
  @Output() menuSelected = new EventEmitter<string>();
  @Output() yearChanged = new EventEmitter<string>();
  @Output() toggleSidebar = new EventEmitter<void>();
  @Output() openModules = new EventEmitter<void>();

  @Input() activeMenu: string = 'master';
  @Input() sidebarOpen: boolean = false;
  @Input() financialYears: string[] = ['20262027'];
  @Input() selectedYear: string = '20262027';
  @Input() orgBranchName: string = '';
  @Input() orgFirmName: string = '';

  userName: string = 'ADMIN';
  userRole: string = 'Administrator';
  userMenuOpen: boolean = false;
  notificationCount: number = 0;

  constructor(private authService: AuthService, private router: Router) {
    const user = this.authService.getCurrentUser();
    if (user?.username || user?.fullName) {
      this.userName = String(user.username || user.fullName).toUpperCase();
    }
    if (user?.role) {
      this.userRole = user.role;
    }
  }

  @HostListener('document:click', ['$event'])
  onDocumentClick(event: MouseEvent): void {
    const target = event.target as HTMLElement;
    if (!target.closest('.user-dropdown-wrap')) {
      this.userMenuOpen = false;
    }
  }

  onYearSelect(year: string): void {
    this.yearChanged.emit(year);
  }

  onToggleSidebar(): void {
    this.toggleSidebar.emit();
  }

  onOpenModules(): void {
    this.userMenuOpen = false;
    this.openModules.emit();
  }

  goSelectOrg(): void {
    this.userMenuOpen = false;
    this.router.navigate(['/select-organization']);
  }

  goChangePassword(): void {
    this.userMenuOpen = false;
    this.router.navigate(['/change-password']);
  }

  toggleUserMenu(): void {
    this.userMenuOpen = !this.userMenuOpen;
  }

  logout(): void {
    this.userMenuOpen = false;
    this.authService.logout();
  }
}
