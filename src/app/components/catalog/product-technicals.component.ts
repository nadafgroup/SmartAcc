import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-product-technicals',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Technical / Content Info"
        [rows]="rows"
        [columns]="cols"
        idKey="TechID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Technical / Chemical Content Master"
        noticeText="Defines active ingredients / compositions (e.g., Glyphosate 41% SL, 00:00:50) linked to Product Titles."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.TechID)"
        (rowSelect)="selectedId = $event.TechID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Technical / Content Info" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Technical Content</h5>
            <div class="row g-3">
              <div class="col-md-8"><label class="form-label">Technical / Content Name <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.TechName" placeholder="e.g., Thiamethoxam 25% WG" /></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class ProductTechnicalsComponent implements OnInit {
  rows: any[] = [];
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = { TechName: '', IsActive: true };

  cols: DssGridColumn[] = [
    { key: 'TechName', label: 'Technical / Content Name', width: '480px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '100px' }
  ];

  constructor(private cat: ProductCatalogService) {}
  ngOnInit(): void { this.load(); }
  load(): void { this.loading = true; this.cat.getTechAll().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = { TechName: '', IsActive: true }; this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.TechID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  save(): void {
    if (!this.form.TechName?.trim()) { this.error = 'Technical Name is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.cat.updateTech(this.editingId, this.form) : this.cat.createTech(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving technical content'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Technical Content?')) return;
    this.cat.deleteTech(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
