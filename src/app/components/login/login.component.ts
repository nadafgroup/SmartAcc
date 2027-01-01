import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { BrandLogoComponent } from '../../shared/brand-logo/brand-logo.component';

const REMEMBER_KEY = 'accsmart_remember_user';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, BrandLogoComponent],
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.scss']
})
export class LoginComponent implements OnInit {
  username = '';
  password = '';
  rememberMe = true;
  loading = false;
  showPassword = false;
  showForgotInfo = false;
  error = '';
  currentYear = new Date().getFullYear();

  constructor(
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit(): void {
    try {
      const saved = localStorage.getItem(REMEMBER_KEY);
      if (saved) {
        this.username = saved;
        this.rememberMe = true;
      }
    } catch {}
  }

  togglePassword(): void {
    this.showPassword = !this.showPassword;
  }

  fillDemoCredentials(user: string, pass: string): void {
    this.username = user;
    this.password = pass;
    this.error = '';
    this.showForgotInfo = false;
  }

  toggleForgotInfo(event: Event): void {
    event.preventDefault();
    this.showForgotInfo = !this.showForgotInfo;
  }

  onSubmit(): void {
    if (!this.username.trim() || !this.password) {
      this.error = 'Please enter both username and password.';
      return;
    }

    this.loading = true;
    this.error = '';
    this.showForgotInfo = false;

    const cleanUser = this.username.trim();
    this.authService.login(cleanUser, this.password).subscribe({
      next: (response) => {
        this.loading = false;
        if (response.success) {
          try {
            if (this.rememberMe) {
              localStorage.setItem(REMEMBER_KEY, cleanUser);
            } else {
              localStorage.removeItem(REMEMBER_KEY);
            }
          } catch {}
          this.router.navigate(['dashboard']);
        } else {
          this.error = response.message || 'Invalid username or password.';
        }
      },
      error: (err) => {
        this.loading = false;
        this.error = err?.message || 'Invalid username or password.';
      }
    });
  }
}
