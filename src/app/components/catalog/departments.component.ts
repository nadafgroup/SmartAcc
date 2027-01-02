import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-departments',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Departments (Bill Types)"
        [rows]="rows"
        [columns]="cols"
        idKey="DepartmentID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Billing Departments"
        noticeText="Configure Retail / Wholesale billing departments with bill alias, copy count, default price list, godown and subsidy flag."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.DepartmentID)"
        (rowSelect)="selectedId = $event.DepartmentID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Department" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Department</h5>
            <div class="row g-3">
              <div class="col-md-4"><label class="form-label">Bill Type <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.BillType" placeholder="e.g., Wholesale" /></div>
              <div class="col-md-2"><label class="form-label">Bill Alias</label><input type="text" class="form-control" [(ngModel)]="form.BillAlias" placeholder="e.g., W" /></div>
              <div class="col-md-2"><label class="form-label">Bill Copies</label><input type="number" class="form-control text-end" [(ngModel)]="form.BillCopies" min="1" /></div>
              <div class="col-md-4">
                <label class="form-label">Price List</label>
                <select class="form-select" [(ngModel)]="form.PriceList">
                  <option value="WholeSale">WholeSale</option>
                  <option value="Retail">Retail</option>
                </select>
              </div>
              <div class="col-md-4"><label class="form-label">Bill File / Template</label><input type="text" class="form-control" [(ngModel)]="form.BillFile" placeholder="Optional template file" /></div>
              <div class="col-md-4">
                <label class="form-label">Default Godown</label>
                <select class="form-select" [(ngModel)]="form.GodownID">
                  <option [ngValue]="null">-- None --</option>
                  <option *ngFor="let g of godowns" [ngValue]="g.GodownID">{{ g.GodownName }}</option>
                </select>
              </div>
              <div class="col-md-4 d-flex align-items-end pb-1">
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.IsSubsidyAllowed" /> Subsidy Allowed</label>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class DepartmentsComponent implements OnInit {
  rows: any[] = [];
  godowns: any[] = [];
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = this.blank();

  cols: DssGridColumn[] = [
    { key: 'BillType', label: 'Bill Type', width: '190px' },
    { key: 'BillAlias', label: 'Bill Alias', width: '100px' },
    { key: 'BillCopies', label: 'Bill Copies', type: 'number', width: '110px' },
    { key: 'PriceList', label: 'Price List', type: 'badge', width: '120px' },
    { key: 'GodownName', label: 'Godown', width: '170px' },
    { key: 'IsSubsidyAllowed', label: 'Subsidy', type: 'bool', width: '90px' }
  ];

  constructor(private svc: ExtraMastersService) {}
  ngOnInit(): void {
    this.load();
    this.svc.getGodowns().subscribe({ next: r => this.godowns = r.data || [] });
  }
  blank() { return { BillType: '', BillAlias: '', BillCopies: 3, PriceList: 'WholeSale', BillFile: '', GodownID: null, IsSubsidyAllowed: false, IsActive: true }; }
  load(): void { this.loading = true; this.svc.getDepartments().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.DepartmentID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  save(): void {
    if (!this.form.BillType?.trim()) { this.error = 'Bill Type is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.svc.updateDepartment(this.editingId, this.form) : this.svc.createDepartment(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving department'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Department?')) return;
    this.svc.deleteDepartment(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
