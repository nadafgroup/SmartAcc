import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { SearchSelectComponent } from '../../shared/search-select/search-select.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-product-titles',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent, SearchSelectComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <!-- Tab switch: Master vs Title-Wise HSN Bulk Update -->
      <div *ngIf="!showForm" class="d-flex gap-2 mb-2">
        <button type="button" class="btn btn-sm" [class.btn-primary]="tab === 'list'" [class.btn-outline-primary]="tab !== 'list'" (click)="tab = 'list'">
          <i class="bi bi-tags"></i> Product Titles
        </button>
        <button type="button" class="btn btn-sm" [class.btn-primary]="tab === 'hsn'" [class.btn-outline-primary]="tab !== 'hsn'" (click)="openBulkHsn()">
          <i class="bi bi-upc-scan"></i> Title-Wise HSN Quick Update
        </button>
      </div>

      <app-dss-grid *ngIf="!showForm && tab === 'list'"
        title="Product Titles"
        [rows]="rows"
        [columns]="cols"
        idKey="TitleID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Title → Product HSN & GST Inheritance"
        noticeText="Updating HSN Code or GST % on a Product Title automatically propagates to all Products linked to that Title."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.TitleID)"
        (rowSelect)="selectedId = $event.TitleID">
      </app-dss-grid>

      <!-- Title-Wise HSN Bulk Update Grid -->
      <div *ngIf="!showForm && tab === 'hsn'" class="card-modern">
        <div class="card-header">
          <h4><i class="bi bi-upc-scan"></i> Title-Wise HSN Code Update</h4>
          <div class="d-flex align-items-center gap-2">
            <input type="text" class="form-control form-control-sm" style="width:220px;" [(ngModel)]="bulkSearch" placeholder="Search title / HSN / group..." />
            <button type="button" class="btn btn-sm btn-outline-secondary" (click)="onlyBlankHsn = !onlyBlankHsn">
              {{ onlyBlankHsn ? 'Showing Blank Only' : 'Filter Blank HSN' }}
            </button>
            <button type="button" class="btn btn-sm btn-primary" [disabled]="saving || dirtyCount === 0" (click)="saveBulkHsn()">
              <i class="bi bi-floppy"></i> Update ({{ dirtyCount }})
            </button>
          </div>
        </div>
        <div class="card-body p-0">
          <div class="table-responsive" style="max-height:65vh;overflow:auto;">
            <table class="table table-sm table-bordered table-hover mb-0" style="font-size:0.8rem;">
              <thead style="position:sticky;top:0;z-index:2;background:#e8f1fb;color:#0f2447;">
                <tr>
                  <th style="width:55px;">#</th>
                  <th>Product Title</th>
                  <th style="width:180px;">HSN Code</th>
                  <th style="width:160px;">Group Name</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let r of filteredBulkRows | slice:0:200; let i = index" [class.table-warning]="r._dirty">
                  <td class="text-center text-muted">{{ i + 1 }}</td>
                  <td class="fw-semibold">{{ r.TitleName }}</td>
                  <td><input type="text" class="form-control form-control-sm" [(ngModel)]="r.HSNCode" (ngModelChange)="r._dirty = true" list="hsn-datalist" placeholder="Enter HSN..." /></td>
                  <td>{{ r.GroupName || '-' }}</td>
                </tr>
              </tbody>
            </table>
            <datalist id="hsn-datalist">
              <option *ngFor="let h of hsnList" [value]="h.HSNCode">{{ h.Description }}</option>
            </datalist>
          </div>
          <div class="px-3 py-2 small text-muted bg-light border-top">
            Showing up to 200 of {{ filteredBulkRows.length }} titles. Type to narrow results; changed rows highlight in yellow.
          </div>
        </div>
      </div>

      <!-- Single Title Add/Edit Form -->
      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Product Title" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Product Title</h5>
            <div class="row g-3">
              <div class="col-md-5"><label class="form-label">Product Title <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.TitleName" placeholder="e.g., ROUNDUP" /></div>
              <div class="col-md-3">
                <label class="form-label">Product Group</label>
                <app-search-select [items]="groups" valueKey="GroupID" labelKey="GroupName" [emitNullOnClear]="true"
                  placeholder="Search group..." [selectedValue]="form.GroupID" (selectedValueChange)="form.GroupID = $event">
                </app-search-select>
              </div>
              <div class="col-md-4">
                <label class="form-label">Technical / Content</label>
                <app-search-select [items]="technicals" valueKey="TechID" labelKey="TechName" [emitNullOnClear]="true"
                  placeholder="Search technical..." [selectedValue]="form.TechID" (selectedValueChange)="onTechPick($event)">
                </app-search-select>
              </div>
              <div class="col-md-3">
                <label class="form-label">HSN Code</label>
                <app-search-select [items]="hsnList" valueKey="HSNCode" labelKey="HSNCode" subLabelKey="Description"
                  [emitNullOnClear]="true" placeholder="Search HSN..." [selectedValue]="form.HSNCode" (selectedValueChange)="onHsnPick($event)">
                </app-search-select>
              </div>
              <div class="col-md-2"><label class="form-label">GST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.GSTRate" (ngModelChange)="syncGst()" step="0.5" /></div>
              <div class="col-md-2"><label class="form-label">SGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.SGSTRate" step="0.25" /></div>
              <div class="col-md-2"><label class="form-label">CGST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.CGSTRate" step="0.25" /></div>
              <div class="col-md-3 d-flex align-items-end pb-1">
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.IsNegotiable" /> Negotiable Product</label>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class ProductTitlesComponent implements OnInit {
  tab: 'list' | 'hsn' = 'list';
  rows: any[] = [];
  bulkRows: any[] = [];
  groups: any[] = [];
  technicals: any[] = [];
  hsnList: any[] = [];
  bulkSearch = '';
  onlyBlankHsn = false;
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = this.blank();

  cols: DssGridColumn[] = [
    { key: 'TitleName', label: 'Product Title', width: '240px' },
    { key: 'GroupName', label: 'Group', type: 'badge', width: '120px' },
    { key: 'HSNCode', label: 'HSN Code', width: '110px' },
    { key: 'GSTRate', label: 'GST %', width: '80px', align: 'right' },
    { key: 'TechName', label: 'Tech. Name', width: '240px' },
    { key: 'IsActive', label: 'Status', type: 'status', width: '90px' }
  ];

  constructor(private cat: ProductCatalogService) {}
  ngOnInit(): void {
    this.load();
    this.cat.getGroupsAll().subscribe({ next: r => this.groups = r.data || [] });
    this.cat.getTechAll().subscribe({ next: r => this.technicals = r.data || [] });
    this.cat.getHsnAll().subscribe({ next: r => this.hsnList = r.data || [] });
  }
  blank() { return { TitleName: '', GroupID: null, TechID: null, TechName: '', HSNCode: '', GSTRate: 0, SGSTRate: 0, CGSTRate: 0, IGSTRate: 0, VAT: 0, OSTax: 0, IsNegotiable: false, IsActive: true }; }
  load(): void {
    this.loading = true;
    this.cat.getTitlesAll().subscribe({
      next: r => { this.rows = r.data || []; this.bulkRows = this.rows.map(x => ({ ...x, _dirty: false })); this.loading = false; },
      error: () => this.loading = false
    });
  }
  openBulkHsn(): void { this.tab = 'hsn'; this.bulkRows = this.rows.map(x => ({ ...x, _dirty: false })); }
  get dirtyCount(): number { return this.bulkRows.filter(r => r._dirty).length; }
  get filteredBulkRows(): any[] {
    const q = this.bulkSearch.trim().toLowerCase();
    return this.bulkRows.filter(r => {
      if (this.onlyBlankHsn && (r.HSNCode || '').trim()) return false;
      if (!q) return true;
      return String(r.TitleName || '').toLowerCase().includes(q)
        || String(r.HSNCode || '').toLowerCase().includes(q)
        || String(r.GroupName || '').toLowerCase().includes(q);
    });
  }
  saveBulkHsn(): void {
    const updates = this.bulkRows.filter(r => r._dirty).map(r => ({ TitleID: r.TitleID, HSNCode: r.HSNCode || '' }));
    if (updates.length === 0) return;
    this.saving = true; this.error = '';
    this.cat.bulkUpdateTitleHsn(updates).subscribe({
      next: r => { this.success = r.message || 'HSN codes updated!'; this.saving = false; this.load(); setTimeout(() => this.success = '', 3500); },
      error: e => { this.error = e.error?.message || 'Bulk update failed'; this.saving = false; }
    });
  }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.TitleID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  onTechPick(id: number | null): void {
    this.form.TechID = id;
    const hit = this.technicals.find(t => t.TechID === id);
    this.form.TechName = hit ? hit.TechName : '';
  }
  onHsnPick(code: string | null): void {
    this.form.HSNCode = code || '';
    const hit = this.hsnList.find(h => h.HSNCode === code);
    if (hit) { this.form.GSTRate = Number(hit.GSTRate || 0); this.syncGst(); }
  }
  syncGst(): void { const g = Number(this.form.GSTRate || 0); this.form.SGSTRate = g / 2; this.form.CGSTRate = g / 2; this.form.IGSTRate = g; }
  save(): void {
    if (!this.form.TitleName?.trim()) { this.error = 'Title Name is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.cat.updateTitle(this.editingId, this.form) : this.cat.createTitle(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved & synced to linked products!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving title'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Product Title?')) return;
    this.cat.deleteTitle(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
