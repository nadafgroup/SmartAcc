import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-transports',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Transports"
        [rows]="rows"
        [columns]="cols"
        idKey="TransportID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Transport Directory"
        noticeText="Manage transporters used on Delivery Challans, Inwards, Purchase & Sales Invoices and e-Way Bills."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.TransportID)"
        (rowSelect)="selectedId = $event.TransportID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Transports" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Transport</h5>
            <div class="row g-3">
              <div class="col-md-6"><label class="form-label">Transport Name <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.TransportName" /></div>
              <div class="col-md-6"><label class="form-label">Contact No</label><input type="text" class="form-control" [(ngModel)]="form.ContactNo" /></div>
              <div class="col-md-6"><label class="form-label">Address</label><input type="text" class="form-control" [(ngModel)]="form.Address" /></div>
              <div class="col-md-6"><label class="form-label">Narration</label><input type="text" class="form-control" [(ngModel)]="form.Narration" /></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class TransportsComponent implements OnInit {
  rows: any[] = [];
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = this.blank();

  cols: DssGridColumn[] = [
    { key: 'TransportName', label: 'Transport Name', width: '250px' },
    { key: 'Address', label: 'Address', width: '260px' },
    { key: 'ContactNo', label: 'Contact No', width: '150px' },
    { key: 'Narration', label: 'Narration', width: '220px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(private svc: ExtraMastersService) {}
  ngOnInit(): void { this.load(); }
  blank() { return { TransportName: '', Address: '', ContactNo: '', Narration: '', IsActive: true }; }
  load(): void { this.loading = true; this.svc.getTransports().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.TransportID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  save(): void {
    if (!this.form.TransportName?.trim()) { this.error = 'Transport Name is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.svc.updateTransport(this.editingId, this.form) : this.svc.createTransport(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving transport'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Transport?')) return;
    this.svc.deleteTransport(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
