import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-brand-logo',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="bn-brand" [class.dark]="theme === 'dark'" [class.size-sm]="size === 'sm'" [class.size-lg]="size === 'lg'">
      <div class="bn-icon-wrap" aria-hidden="true">
        <svg viewBox="0 0 64 64" fill="none" class="bn-svg">
          <defs>
            <linearGradient [attr.id]="'bnBg-' + uid" x1="6" y1="4" x2="58" y2="60" gradientUnits="userSpaceOnUse">
              <stop offset="0%" stop-color="#0b3b49" />
              <stop offset="52%" stop-color="#0d9488" />
              <stop offset="100%" stop-color="#2dd4bf" />
            </linearGradient>
            <linearGradient [attr.id]="'bnGloss-' + uid" x1="32" y1="4" x2="32" y2="34" gradientUnits="userSpaceOnUse">
              <stop offset="0%" stop-color="#ffffff" stop-opacity="0.28" />
              <stop offset="100%" stop-color="#ffffff" stop-opacity="0" />
            </linearGradient>
            <linearGradient [attr.id]="'bnAccent-' + uid" x1="18" y1="44" x2="48" y2="16" gradientUnits="userSpaceOnUse">
              <stop offset="0%" stop-color="#99f6e4" />
              <stop offset="100%" stop-color="#ffffff" />
            </linearGradient>
          </defs>

          <rect x="2" y="2" width="60" height="60" rx="16" [attr.fill]="'url(#bnBg-' + uid + ')'" />
          <rect x="3" y="3" width="58" height="58" rx="15" stroke="#ffffff" stroke-opacity="0.24" stroke-width="1.5" />
          <path d="M18 3 H46 C54 3 61 10 61 18 V26 C49 20 34 18 3 26 V18 C3 10 10 3 18 3 Z" [attr.fill]="'url(#bnGloss-' + uid + ')'" />
          <path d="M18 46 V18 L38.5 46 V18"
                stroke="#ffffff" stroke-width="5.2" stroke-linecap="round" stroke-linejoin="round" />
          <path d="M38.5 18 L47 18 V26.5"
                [attr.stroke]="'url(#bnAccent-' + uid + ')'" stroke-width="4" stroke-linecap="round" stroke-linejoin="round" />
          <circle cx="18" cy="18" r="2.1" fill="#5eead4" />
        </svg>
      </div>

      <div class="bn-wordmark" *ngIf="showText">
        <span class="bn-title">
          <span class="t-biz">Biz</span><span class="t-nex">Nex</span><span class="t-erp">ERP</span>
        </span>
        <span class="bn-tagline" *ngIf="showTagline">{{ tagline }}</span>
      </div>
    </div>
  `,
  styles: [`
    .bn-brand {
      display: inline-flex;
      align-items: center;
      gap: 10px;
      user-select: none;
      line-height: 1;
    }

    .bn-icon-wrap {
      width: 38px;
      height: 38px;
      flex-shrink: 0;
      filter: drop-shadow(0 4px 10px rgba(13, 148, 136, 0.25));
    }
    .bn-svg { width: 100%; height: 100%; display: block; }

    .bn-wordmark {
      display: flex;
      flex-direction: column;
      gap: 3px;
    }

    .bn-title {
      display: inline-flex;
      align-items: center;
      font-family: 'Plus Jakarta Sans', 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      font-size: 1.24rem;
      font-weight: 800;
      letter-spacing: -0.03em;
    }
    .t-biz { color: #0f172a; }
    .t-nex {
      background: linear-gradient(135deg, #0d9488 0%, #0ea5a4 55%, #14b8a6 100%);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
    }
    .t-erp {
      margin-left: 6px;
      padding: 2px 6px;
      border-radius: 5px;
      font-size: 0.56rem;
      font-weight: 800;
      letter-spacing: 0.08em;
      background: #e6f7f5;
      color: #0f766e;
      border: 1px solid #99f6e4;
      vertical-align: middle;
    }

    .bn-tagline {
      font-size: 0.68rem;
      font-weight: 600;
      letter-spacing: 0.04em;
      color: #64748b;
    }

    /* Dark theme (Login hero / dark sidebar) */
    .bn-brand.dark .t-biz { color: #ffffff; }
    .bn-brand.dark .t-nex {
      background: linear-gradient(135deg, #5eead4 0%, #2dd4bf 100%);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
    }
    .bn-brand.dark .t-erp {
      background: rgba(45, 212, 191, 0.16);
      color: #99f6e4;
      border-color: rgba(94, 234, 212, 0.35);
    }
    .bn-brand.dark .bn-tagline { color: rgba(203, 213, 225, 0.8); }

    /* Size: Small (Navbar) */
    .bn-brand.size-sm { gap: 8px; }
    .bn-brand.size-sm .bn-icon-wrap { width: 32px; height: 32px; filter: drop-shadow(0 2px 6px rgba(13, 148, 136, 0.2)); }
    .bn-brand.size-sm .bn-title { font-size: 1.05rem; }
    .bn-brand.size-sm .t-erp { font-size: 0.5rem; margin-left: 5px; padding: 1.5px 5px; }

    /* Size: Large (Login Hero) */
    .bn-brand.size-lg { gap: 14px; }
    .bn-brand.size-lg .bn-icon-wrap { width: 50px; height: 50px; filter: drop-shadow(0 8px 20px rgba(45, 212, 191, 0.35)); }
    .bn-brand.size-lg .bn-title { font-size: 1.68rem; }
    .bn-brand.size-lg .t-erp { font-size: 0.64rem; margin-left: 8px; padding: 3px 7px; border-radius: 6px; }
    .bn-brand.size-lg .bn-tagline { font-size: 0.78rem; letter-spacing: 0.03em; }
  `]
})
export class BrandLogoComponent {
  private static nextId = 0;
  readonly uid = BrandLogoComponent.nextId++;

  @Input() theme: 'light' | 'dark' = 'light';
  @Input() size: 'sm' | 'md' | 'lg' = 'md';
  @Input() showText = true;
  @Input() showTagline = false;
  @Input() tagline = 'Smart Business. Complete Control.';
}
