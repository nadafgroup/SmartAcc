import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { GstConfigService } from '../../services/gst-config.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-app-settings',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-sliders2"></i> Application Settings</h4>
          <button type="button" class="btn btn-primary-gradient" style="height:36px;" [disabled]="saving" (click)="save()">
            <i class="bi bi-floppy"></i> {{ saving ? 'Updating...' : 'Update' }}
          </button>
        </div>

        <div class="card-body">
          <div class="table-responsive">
            <table class="table-modern">
              <thead>
                <tr>
                  <th style="width:55%">Parameter</th>
                  <th style="width:45%">Value</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let s of settings">
                  <td class="fw-semibold">{{ s.ParamLabel }}</td>
                  <td>
                    <select *ngIf="s.InputType === 'boolean' || s.InputType === 'select'" class="form-select" [(ngModel)]="s.ParamValue">
                      <option *ngFor="let opt of splitOpts(s.Options)" [value]="opt">{{ opt }}</option>
                    </select>
                    <input *ngIf="s.InputType === 'number'" type="number" class="form-control" [(ngModel)]="s.ParamValue" />
                    <input *ngIf="s.InputType === 'text'" type="text" class="form-control" [(ngModel)]="s.ParamValue" />
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class AppSettingsComponent implements OnInit {
  settings: any[] = [];
  saving = false;
  error = '';
  success = '';

  constructor(private gst: GstConfigService) {}
  ngOnInit(): void {
    this.gst.getAppSettings().subscribe({
      next: (r) => this.settings = r.data || [],
      error: (e) => this.error = e.error?.message || 'Failed to load settings'
    });
  }

  splitOpts(opts: string): string[] {
    return (opts || 'True,False').split(',').map(s => s.trim());
  }

  save(): void {
    this.saving = true;
    this.error = '';
    this.gst.saveAppSettings(this.settings).subscribe({
      next: (r) => {
        this.settings = r.data || this.settings;
        this.success = r.message || 'Settings updated!';
        this.saving = false;
        setTimeout(() => this.success = '', 3500);
      },
      error: (e) => { this.error = e.error?.message || 'Save failed'; this.saving = false; }
    });
  }
}
