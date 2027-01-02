import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-godowns',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Godown Info"
        [rows]="rows"
        [columns]="cols"
        idKey="GodownID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Warehouse / Godown Master"
        noticeText="Manage storage godowns used across Product Opening, Inwards, Delivery Challans, Sales and Purchase vouchers."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.GodownID)"
        (rowSelect)="selectedId = $event.GodownID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Godown Info" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Godown</h5>
            <div class="row g-3">
              <div class="col-md-4"><label class="form-label">Godown Name <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.GodownName" placeholder="e.g., Fertiliser Godown" /></div>
              <div class="col-md-2"><label class="form-label">Alias / Code</label><input type="text" class="form-control" [(ngModel)]="form.Alias" placeholder="e.g., 2" /></div>
              <div class="col-md-3">
                <label class="form-label">Godown Place</label>
                <select class="form-select" [(ngModel)]="form.GodownPlace">
                  <option value="Inside Octroi">Inside Octroi</option>
                  <option value="Outside Octroi">Outside Octroi</option>
                </select>
              </div>
              <div class="col-md-3"><label class="form-label">State</label><input type="text" class="form-control" [(ngModel)]="form.State" /></div>
              <div class="col-md-6"><label class="form-label">Address</label><input type="text" class="form-control" [(ngModel)]="form.Address" /></div>
              <div class="col-md-3"><label class="form-label">City</label><input type="text" class="form-control" [(ngModel)]="form.City" /></div>
              <div class="col-md-3"><label class="form-label">PIN Code</label><input type="text" class="form-control" [(ngModel)]="form.Pincode" /></div>
              <div class="col-md-3"><label class="form-label">Phone No.</label><input type="text" class="form-control" [(ngModel)]="form.Phone" /></div>
              <div class="col-md-3"><label class="form-label">Mobile No.</label><input type="text" class="form-control" [(ngModel)]="form.Mobile" /></div>
              <div class="col-md-3"><label class="form-label">Contact Person</label><input type="text" class="form-control" [(ngModel)]="form.ContactPerson" /></div>
              <div class="col-md-3 d-flex align-items-end gap-3 pb-1">
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.ShowForBank" /> Show For Bank</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.IsDefault" /> Default</label>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class GodownsComponent implements OnInit {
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
    { key: 'GodownName', label: 'Godown Name', width: '210px' },
    { key: 'Alias', label: 'Alias', width: '80px' },
    { key: 'GodownPlace', label: 'Godown Place', width: '140px' },
    { key: 'City', label: 'City', width: '130px' },
    { key: 'Address', label: 'Address', width: '220px' },
    { key: 'State', label: 'State', width: '125px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(private svc: ExtraMastersService) {}
  ngOnInit(): void { this.load(); }
  blank() { return { GodownName: '', GodownCode: '', Alias: '', GodownPlace: 'Inside Octroi', Address: '', City: '', Pincode: '', State: 'MAHARASHTRA', Phone: '', Mobile: '', ContactPerson: '', ShowForBank: false, IsDefault: false, IsActive: true }; }
  load(): void { this.loading = true; this.svc.getGodowns().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.GodownID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  save(): void {
    if (!this.form.GodownName?.trim()) { this.error = 'Godown Name is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.svc.updateGodown(this.editingId, this.form) : this.svc.createGodown(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving godown'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Godown?')) return;
    this.svc.deleteGodown(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
