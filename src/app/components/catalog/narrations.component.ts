import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-narrations',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Narration Info"
        [rows]="rows"
        [columns]="cols"
        idKey="NarrationID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Standard Voucher Narrations"
        noticeText="Reusable narration templates synced from DssAgriMaster (e.g., Being Cash Paid Against Purchases)."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.NarrationID)"
        (rowSelect)="selectedId = $event.NarrationID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Narration Info" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Narration</h5>
            <div class="row g-3">
              <div class="col-md-9"><label class="form-label">Narration <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.NarrationText" placeholder="e.g., Being Online Cash Receipt." /></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class NarrationsComponent implements OnInit {
  rows: any[] = [];
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = { NarrationText: '', IsActive: true };

  cols: DssGridColumn[] = [
    { key: 'NarrationText', label: 'Narration', width: '540px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '100px' }
  ];

  constructor(private svc: ExtraMastersService) {}
  ngOnInit(): void { this.load(); }
  load(): void { this.loading = true; this.svc.getNarrations().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = { NarrationText: '', IsActive: true }; this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.NarrationID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  save(): void {
    if (!this.form.NarrationText?.trim()) { this.error = 'Narration text is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.svc.updateNarration(this.editingId, this.form) : this.svc.createNarration(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving narration'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Narration?')) return;
    this.svc.deleteNarration(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
