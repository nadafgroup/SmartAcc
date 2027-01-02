import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { ProductsService } from '../../services/products.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { SearchSelectComponent } from '../../shared/search-select/search-select.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-product-opening',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent, SearchSelectComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <div *ngIf="!showForm" class="card-modern mb-2">
        <div class="card-body py-2 px-3 d-flex flex-wrap align-items-center gap-2">
          <span class="small fw-bold text-primary"><i class="bi bi-funnel"></i> Filter:</span>
          <select class="form-select form-select-sm" style="width:155px;" [(ngModel)]="filterGroupId" (ngModelChange)="load()">
            <option [ngValue]="''">All Groups</option>
            <option *ngFor="let g of groups" [ngValue]="g.GroupID">{{ g.GroupName }}</option>
          </select>
          <select class="form-select form-select-sm" style="width:145px;" [(ngModel)]="filterDeptId" (ngModelChange)="load()">
            <option [ngValue]="''">All Departments</option>
            <option *ngFor="let d of departments" [ngValue]="d.DepartmentID">{{ d.BillType }}</option>
          </select>
          <select class="form-select form-select-sm" style="width:165px;" [(ngModel)]="filterGodownId" (ngModelChange)="load()">
            <option [ngValue]="''">All Godowns</option>
            <option *ngFor="let g of godowns" [ngValue]="g.GodownID">{{ g.GodownName }}</option>
          </select>
          <div class="ms-auto d-flex gap-3 small fw-bold">
            <span class="badge bg-light text-dark border px-2 py-1">Rows: {{ totalCount }}</span>
            <span class="badge bg-light text-primary border px-2 py-1">Total Qty: {{ totalQty | number:'1.2-2' }}</span>
            <span class="badge bg-light text-success border px-2 py-1">Total Value: ₹{{ totalAmount | number:'1.2-2' }}</span>
          </div>
        </div>
      </div>

      <app-dss-grid *ngIf="!showForm"
        title="Product Opening Stock"
        [rows]="rows"
        [columns]="cols"
        idKey="OpeningID"
        [loading]="loading"
        [selectedId]="selectedId"
        [showStatusFilter]="false"
        noticeTitle="Batch & Godown-Wise Opening Stock"
        noticeText="Opening product balances imported from UNITED2526 (dbo.mst010_01) with Batch No., Mfg Date, Expiry, Cases, Qty, Rate, Amount & MRP."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.OpeningID)"
        (rowSelect)="selectedId = $event.OpeningID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Product Opening" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Product Opening</h5>
            <div class="row g-3">
              <div class="col-md-5">
                <label class="form-label">Product <span class="text-danger">*</span></label>
                <app-search-select [items]="products" valueKey="ProductID" labelKey="ProductName" codeKey="HSNCode" subLabelKey="GroupName"
                  placeholder="Search product..." [selectedValue]="form.ProductID" (selectedValueChange)="form.ProductID = $event">
                </app-search-select>
              </div>
              <div class="col-md-3">
                <label class="form-label">Godown</label>
                <select class="form-select" [(ngModel)]="form.GodownID">
                  <option [ngValue]="null">-- Not Applicable --</option>
                  <option *ngFor="let g of godowns" [ngValue]="g.GodownID">{{ g.GodownName }}</option>
                </select>
              </div>
              <div class="col-md-2">
                <label class="form-label">Department</label>
                <select class="form-select" [(ngModel)]="form.DepartmentID">
                  <option [ngValue]="null">-- Select --</option>
                  <option *ngFor="let d of departments" [ngValue]="d.DepartmentID">{{ d.BillType }}</option>
                </select>
              </div>
              <div class="col-md-2">
                <label class="form-label">CF / TL</label>
                <select class="form-select" [(ngModel)]="form.CFTL">
                  <option value="">--</option>
                  <option value="CF">CF</option>
                  <option value="TL">TL</option>
                </select>
              </div>

              <div class="col-md-3"><label class="form-label">Batch No.</label><input type="text" class="form-control" [(ngModel)]="form.BatchNo" /></div>
              <div class="col-md-3"><label class="form-label">Mfd Date</label><input type="date" class="form-control" [(ngModel)]="form.MfgDate" /></div>
              <div class="col-md-3"><label class="form-label">Expiry Date</label><input type="date" class="form-control" [(ngModel)]="form.ExpiryDate" /></div>
              <div class="col-md-3"><label class="form-label">Cases</label><input type="number" class="form-control text-end" [(ngModel)]="form.Cases" step="1" /></div>

              <div class="col-md-3"><label class="form-label">Qty</label><input type="number" class="form-control text-end" [(ngModel)]="form.Qty" (ngModelChange)="recalc()" step="0.01" /></div>
              <div class="col-md-3"><label class="form-label">Rate (₹)</label><input type="number" class="form-control text-end" [(ngModel)]="form.Rate" (ngModelChange)="recalc()" step="0.01" /></div>
              <div class="col-md-3"><label class="form-label">Amount (₹)</label><input type="number" class="form-control text-end fw-bold" [(ngModel)]="form.Amount" step="0.01" /></div>
              <div class="col-md-3"><label class="form-label">MRP (₹)</label><input type="number" class="form-control text-end" [(ngModel)]="form.MRP" step="0.01" /></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class ProductOpeningComponent implements OnInit {
  rows: any[] = [];
  products: any[] = [];
  godowns: any[] = [];
  departments: any[] = [];
  groups: any[] = [];
  filterGroupId: any = '';
  filterDeptId: any = '';
  filterGodownId: any = '';
  totalCount = 0;
  totalQty = 0;
  totalAmount = 0;

  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = this.blank();

  cols: DssGridColumn[] = [
    { key: 'ProductName', label: 'Product', width: '210px' },
    { key: 'GodownName', label: 'Godown', width: '125px' },
    { key: 'DepartmentName', label: 'Dept', width: '90px' },
    { key: 'Cases', label: 'Cases', type: 'number', width: '70px' },
    { key: 'Qty', label: 'Qty', type: 'number', width: '85px' },
    { key: 'Rate', label: 'Rate (₹)', type: 'currency', width: '95px' },
    { key: 'Amount', label: 'Amount (₹)', type: 'currency', width: '115px' },
    { key: 'BatchNo', label: 'Batch/Lot No.', width: '115px' },
    { key: 'ExpiryDate', label: 'Exp. Date', type: 'date', width: '100px' },
    { key: 'MRP', label: 'MRP', type: 'currency', width: '85px' }
  ];

  constructor(private svc: ExtraMastersService, private cat: ProductCatalogService, private prodSvc: ProductsService) {}
  ngOnInit(): void {
    this.load();
    this.svc.getGodowns().subscribe({ next: r => this.godowns = r.data || [] });
    this.svc.getDepartments().subscribe({ next: r => this.departments = r.data || [] });
    this.cat.getGroupsAll().subscribe({ next: r => this.groups = r.data || [] });
    this.prodSvc.getAll().subscribe({ next: r => this.products = Array.isArray(r) ? r : [] });
  }
  blank() { return { ProductID: '', GodownID: null, DepartmentID: null, BatchNo: '', MfgDate: '', ExpiryDate: '', CFTL: '', Cases: 0, Qty: 0, Rate: 0, Amount: 0, MRP: 0, SaleQty: 0 }; }
  load(): void {
    this.loading = true;
    this.svc.getProductOpenings({ groupId: this.filterGroupId || null, departmentId: this.filterDeptId || null, godownId: this.filterGodownId || null }).subscribe({
      next: r => {
        this.rows = r.data || [];
        this.totalCount = r.totalCount ?? this.rows.length;
        this.totalQty = Number(r.totalQty || 0);
        this.totalAmount = Number(r.totalAmount || 0);
        this.loading = false;
      },
      error: () => this.loading = false
    });
  }
  recalc(): void { this.form.Amount = Number((Number(this.form.Qty || 0) * Number(this.form.Rate || 0)).toFixed(2)); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void {
    this.editingId = row.OpeningID;
    this.form = {
      ...row,
      MfgDate: row.MfgDate ? String(row.MfgDate).slice(0, 10) : '',
      ExpiryDate: row.ExpiryDate ? String(row.ExpiryDate).slice(0, 10) : ''
    };
    this.error = ''; this.showForm = true;
  }
  save(): void {
    if (!this.form.ProductID) { this.error = 'Please select a Product.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.svc.updateProductOpening(this.editingId, this.form) : this.svc.createProductOpening(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving opening'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Opening Stock row?')) return;
    this.svc.deleteProductOpening(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
