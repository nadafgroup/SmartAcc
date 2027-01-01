import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-powerbi-hub',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="copiedMsg" class="alert-modern alert-success">
        <i class="bi bi-check-circle-fill"></i> {{ copiedMsg }}
      </div>

      <!-- Header Card -->
      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-bar-chart-steps"></i> Power BI Analytics Hub <span class="badge-count">{{ views.length }} Live Views</span></h4>
        </div>
        <div class="card-body">
          <!-- Connection Info Banner -->
          <div class="row g-3 mb-4">
            <div class="col-md-4">
              <div class="p-3 rounded border" style="background:#f0fdfa; border-color:#99f6e4 !important;">
                <small class="text-muted fw-bold d-block">POSTGRESQL DIRECT CONNECTOR</small>
                <div class="fw-bold mt-1" style="color:#0f2447;">Server: <code>localhost:5432</code></div>
                <div class="small text-muted">Database: <code>AccSmartDB</code> &middot; User: <code>postgres</code></div>
              </div>
            </div>
            <div class="col-md-4">
              <div class="p-3 rounded border bg-light">
                <small class="text-muted fw-bold d-block">DAX MEASURES FILE</small>
                <div class="fw-bold mt-1">powerbi/AccSmart-PowerBI-Measures.dax</div>
                <div class="small text-muted">Ready-to-paste Net Profit, TB Check &amp; Stock measures</div>
              </div>
            </div>
            <div class="col-md-4">
              <div class="p-3 rounded border bg-light">
                <small class="text-muted fw-bold d-block">SETUP GUIDE</small>
                <div class="fw-bold mt-1">powerbi/POWERBI-SETUP.md</div>
                <div class="small text-muted">Step-by-step PostgreSQL &amp; Web Feed instructions</div>
              </div>
            </div>
          </div>

          <!-- Views Table -->
          <div class="table-responsive mb-4">
            <table class="table-modern">
              <thead>
                <tr>
                  <th>Report</th>
                  <th>PostgreSQL View</th>
                  <th class="text-center">Rows</th>
                  <th>Power BI Web Feed URL (No Driver Needed)</th>
                  <th class="text-center">Export</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let v of views">
                  <td><strong>{{ formatTitle(v.key) }}</strong></td>
                  <td><code>{{ v.view }}</code></td>
                  <td class="text-center"><span class="badge badge-posted">{{ v.rows }}</span></td>
                  <td>
                    <div class="d-flex align-items-center gap-2">
                      <code class="small">{{ fullUrl(v.csvUrl) }}</code>
                      <button type="button" class="btn-action btn-view" title="Copy URL" (click)="copy(fullUrl(v.csvUrl))">
                        <i class="bi bi-clipboard"></i>
                      </button>
                    </div>
                  </td>
                  <td class="text-center">
                    <a class="btn-action btn-edit" [href]="v.csvUrl" download title="Download CSV for Power BI">
                      <i class="bi bi-file-earmark-spreadsheet"></i>
                    </a>
                    <a class="btn-action btn-view" [href]="v.jsonUrl" target="_blank" title="Open JSON Feed">
                      <i class="bi bi-filetype-json"></i>
                    </a>
                  </td>
                </tr>
                <tr *ngIf="loading"><td colspan="5" class="text-center py-4 text-muted">Loading Power BI views...</td></tr>
              </tbody>
            </table>
          </div>

          <!-- Embed Published Power BI Report -->
          <div class="form-section">
            <h5><i class="bi bi-window-fullscreen"></i> Embed Published Power BI Report</h5>
            <div class="row g-2 align-items-end">
              <div class="col-md-8">
                <label class="form-label">Power BI Service Embed URL</label>
                <input
                  type="url"
                  class="form-control"
                  [(ngModel)]="embedUrlInput"
                  placeholder="https://app.powerbi.com/view?r=..." />
              </div>
              <div class="col-md-4 d-flex gap-2">
                <button type="button" class="btn btn-primary-gradient" style="height:40px;" (click)="saveEmbed()">
                  <i class="bi bi-play-circle"></i> Load Embed
                </button>
                <button *ngIf="safeEmbedUrl" type="button" class="btn btn-secondary-gradient" style="height:40px;" (click)="clearEmbed()">
                  Clear
                </button>
              </div>
            </div>

            <div *ngIf="safeEmbedUrl" class="mt-3 border rounded overflow-hidden" style="height: 580px;">
              <iframe [src]="safeEmbedUrl" width="100%" height="100%" frameborder="0" allowfullscreen="true"></iframe>
            </div>
            <div *ngIf="!safeEmbedUrl" class="mt-3 p-4 rounded border text-center text-muted" style="background:#f8fafc;">
              <i class="bi bi-bar-chart-line" style="font-size:2rem;color:#0d9488;"></i>
              <p class="mb-0 mt-2 small">
                Connect Power BI Desktop using <strong>PostgreSQL (localhost:5432 / AccSmartDB)</strong> or the <strong>Web CSV URLs</strong> above,
                publish your report to Power BI Service, and paste its embed URL here to view it live inside BizNex ERP.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class PowerBiHubComponent implements OnInit {
  views: any[] = [];
  loading = false;
  copiedMsg = '';
  embedUrlInput = '';
  safeEmbedUrl: SafeResourceUrl | null = null;
  private storageKey = 'accsmart_powerbi_embed_url';

  constructor(private http: HttpClient, private sanitizer: DomSanitizer) {}

  ngOnInit(): void {
    this.loading = true;
    this.http.get<any>('/api/reports/bi-views').subscribe({
      next: (res) => { this.views = res.data || []; this.loading = false; },
      error: () => { this.loading = false; }
    });

    const saved = localStorage.getItem(this.storageKey);
    if (saved) {
      this.embedUrlInput = saved;
      this.safeEmbedUrl = this.sanitizer.bypassSecurityTrustResourceUrl(saved);
    }
  }

  formatTitle(key: string): string {
    return key.split('-').map((w) => w.charAt(0).toUpperCase() + w.slice(1)).join(' ');
  }

  fullUrl(rel: string): string {
    return `http://localhost:3000${rel}`;
  }

  copy(text: string): void {
    navigator.clipboard?.writeText(text).then(() => {
      this.copiedMsg = `Copied Power BI URL: ${text}`;
      setTimeout(() => this.copiedMsg = '', 2500);
    });
  }

  saveEmbed(): void {
    const url = this.embedUrlInput.trim();
    if (!url || !/^https?:\/\//i.test(url)) return;
    localStorage.setItem(this.storageKey, url);
    this.safeEmbedUrl = this.sanitizer.bypassSecurityTrustResourceUrl(url);
  }

  clearEmbed(): void {
    localStorage.removeItem(this.storageKey);
    this.embedUrlInput = '';
    this.safeEmbedUrl = null;
  }
}
