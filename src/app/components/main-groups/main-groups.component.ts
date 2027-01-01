import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-main-groups',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Main Account Groups (mst002)"
        [rows]="rows"
        [columns]="gridColumns"
        idKey="MainGroupID"
        [loading]="loading"
        [selectedId]="selectedRowId"
        statusKey="IsActive"
        noticeTitle="Linked to Primary Account Groups (mst001)"
        noticeText="Every Main Group references a Primary Account Group from DssAgriMaster.dbo.mst001. Account Groups (mst003) link underneath these groups."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.MainGroupID)"
        (rowSelect)="selectedRowId = $event.MainGroupID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar
          title="Main Account Group (mst002)"
          [disableNew]="!isEditMode"
          [showEdit]="false"
          [showAttach]="false"
          [saving]="loading"
          (newClick)="startNew()"
          (saveClick)="save()"
          (undoClick)="close()"
          (printClick)="onPrint()"
          (closeClick)="close()">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi bi-diagram-2"></i> {{ isEditMode ? 'Edit' : 'Add New' }} Main Group</h5>
            <div class="row g-3">
              <div class="col-md-3">
                <label class="form-label">Group Code <span class="text-danger">*</span></label>
                <input class="form-control" [(ngModel)]="form.MainGroupCode" placeholder="e.g., GRP033" />
              </div>
              <div class="col-md-4">
                <label class="form-label">Main Group Name <span class="text-danger">*</span></label>
                <input class="form-control" [(ngModel)]="form.MainGroupName" placeholder="e.g., Sundry Debtors" />
              </div>
              <div class="col-md-3">
                <label class="form-label">Primary Account Group (mst001) <span class="text-danger">*</span></label>
                <select class="form-select" [(ngModel)]="form.PrimaryGroupID">
                  <option [ngValue]="null">Select Primary Group</option>
                  <option *ngFor="let p of primaryGroups" [ngValue]="p.PrimaryGroupID">{{ p.PrimaryGroupName }}</option>
                </select>
              </div>
              <div class="col-md-2">
                <label class="form-label">Sr. No</label>
                <input type="number" class="form-control text-end" [(ngModel)]="form.SrNo" />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class MainGroupsComponent implements OnInit {
  rows: any[] = [];
  primaryGroups: any[] = [];
  selectedRowId: number | null = null;
  showForm = false;
  isEditMode = false;
  loading = false;
  error = '';
  success = '';
  form: any = { MainGroupID: null, MainGroupCode: '', MainGroupName: '', PrimaryGroupID: null, SrNo: 0, IsActive: true };

  gridColumns: DssGridColumn[] = [
    { key: 'MainGroupCode', label: 'Code', width: '110px' },
    { key: 'MainGroupName', label: 'Main Group Name (mst002)', width: '240px' },
    { key: 'PrimaryGroupName', label: 'Primary Group (mst001)', width: '220px' },
    { key: 'NatureOfAccount', label: 'Nature', type: 'badge', width: '120px' },
    { key: 'SubGroupCount', label: 'Sub-Groups', width: '100px' },
    { key: 'SrNo', label: 'Sr. No', width: '80px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(private http: HttpClient) {}
  ngOnInit(): void {
    this.load();
    this.http.get<any>('/api/primary-groups').subscribe({ next: (r) => this.primaryGroups = r.data || r || [] });
  }

  load(): void {
    this.loading = true;
    this.http.get<any>('/api/main-groups').subscribe({
      next: (r) => { this.rows = r.data || []; this.loading = false; },
      error: (e) => { this.error = e.error?.message || 'Failed to load main groups'; this.loading = false; }
    });
  }

  startNew(): void {
    this.isEditMode = false;
    this.form = { MainGroupID: null, MainGroupCode: '', MainGroupName: '', PrimaryGroupID: null, SrNo: 0, IsActive: true };
    this.showForm = true;
  }

  edit(row: any): void {
    this.isEditMode = true;
    this.form = { ...row };
    this.showForm = true;
  }

  close(): void { this.showForm = false; this.isEditMode = false; this.selectedRowId = null; }
  onPrint(): void { window.print(); }

  save(): void {
    if (!this.form.MainGroupCode || !this.form.MainGroupName || !this.form.PrimaryGroupID) {
      this.error = 'Code, Name, and Primary Account Group are required.';
      return;
    }
    this.loading = true;
    const req = this.isEditMode
      ? this.http.put<any>(`/api/main-groups/${this.form.MainGroupID}`, this.form)
      : this.http.post<any>('/api/main-groups', this.form);
    req.subscribe({
      next: (r) => { this.success = r.message || 'Saved!'; this.loading = false; this.close(); this.load(); setTimeout(() => this.success='', 3000); },
      error: (e) => { this.error = e.error?.message || 'Error saving'; this.loading = false; }
    });
  }

  remove(id: number): void {
    if (!confirm('Delete this Main Account Group?')) return;
    this.http.delete<any>(`/api/main-groups/${id}`).subscribe({
      next: () => { this.success = 'Deleted!'; this.load(); setTimeout(() => this.success='', 3000); },
      error: (e) => { this.error = e.error?.message || 'Cannot delete'; }
    });
  }
}
