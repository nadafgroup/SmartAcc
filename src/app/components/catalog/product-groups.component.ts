import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { AccountInfoService } from '../../services/account-info.service';
import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { AccountPickerComponent } from '../../shared/account-picker/account-picker.component';
import { SearchSelectComponent } from '../../shared/search-select/search-select.component';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-product-groups',
  standalone: true,
  imports: [CommonModule, FormsModule, DssGridComponent, DssToolbarComponent, AccountPickerComponent, SearchSelectComponent],
  template: `
    <div class="page-container">
      <div *ngIf="error" class="alert-modern alert-danger"><i class="bi bi-exclamation-circle-fill"></i> {{ error }}<button type="button" class="btn-close" (click)="error=''"></button></div>
      <div *ngIf="success" class="alert-modern alert-success"><i class="bi bi-check-circle-fill"></i> {{ success }}<button type="button" class="btn-close" (click)="success=''"></button></div>

      <app-dss-grid *ngIf="!showForm"
        title="Product Groups"
        [rows]="rows"
        [columns]="cols"
        idKey="GroupID"
        [loading]="loading"
        [selectedId]="selectedId"
        statusKey="IsActive"
        noticeTitle="Product Group Configuration"
        noticeText="Links default Sales, Purchase, Transfer & Closing Stock ledgers, Batch/Expiry tracking flags, default GST % and HSN."
        (addNew)="startNew()"
        (editRow)="edit($event)"
        (deleteRow)="remove($event.GroupID)"
        (rowSelect)="selectedId = $event.GroupID">
      </app-dss-grid>

      <div *ngIf="showForm" class="dss-edit-page">
        <app-dss-toolbar title="Product Group" [disableNew]="!editingId" [showEdit]="false" [saving]="saving" [disableSave]="saving"
          (newClick)="startNew()" (saveClick)="save()" (undoClick)="startNew()" (closeClick)="showForm = false">
        </app-dss-toolbar>
        <div class="dss-edit-body">
          <div class="form-section">
            <h5><i class="bi" [class.bi-pencil-square]="editingId" [class.bi-plus-circle]="!editingId"></i> {{ editingId ? 'Edit' : 'Add New' }} Product Group</h5>
            <div class="row g-3">
              <div class="col-md-5"><label class="form-label">Group Name <span class="text-danger">*</span></label><input type="text" class="form-control" [(ngModel)]="form.GroupName" /></div>
              <div class="col-md-2"><label class="form-label">Alias</label><input type="text" class="form-control" [(ngModel)]="form.Alias" /></div>
              <div class="col-md-3">
                <label class="form-label">Default HSN</label>
                <app-search-select [items]="hsnList" valueKey="HSNCode" labelKey="HSNCode" subLabelKey="Description"
                  [emitNullOnClear]="true" placeholder="Search HSN..."
                  [selectedValue]="form.HSNCode" (selectedValueChange)="onHsnPick($event)">
                </app-search-select>
              </div>
              <div class="col-md-1"><label class="form-label">GST %</label><input type="number" class="form-control text-end" [(ngModel)]="form.GSTRate" step="0.5" /></div>
              <div class="col-md-1"><label class="form-label">Comp %</label><input type="number" class="form-control text-end" [(ngModel)]="form.CompGSTRate" step="0.5" /></div>

              <div class="col-md-4"><label class="form-label">Sales A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="form.SalesAccountID" (selectedIdChange)="form.SalesAccountID = $event || null" placeholder="Select Sales A/c"></app-account-picker></div>
              <div class="col-md-4"><label class="form-label">Purchase A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="form.PurchaseAccountID" (selectedIdChange)="form.PurchaseAccountID = $event || null" placeholder="Select Purchase A/c"></app-account-picker></div>
              <div class="col-md-4"><label class="form-label">Closing Stock A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="form.StockAccountID" (selectedIdChange)="form.StockAccountID = $event || null" placeholder="Select Stock A/c"></app-account-picker></div>
              <div class="col-md-4"><label class="form-label">Tr. Sales A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="form.TrSalesAccountID" (selectedIdChange)="form.TrSalesAccountID = $event || null" placeholder="Select Tr. Sales A/c"></app-account-picker></div>
              <div class="col-md-4"><label class="form-label">Tr. Purchase A/c</label><app-account-picker [accounts]="accounts" [emitNullOnClear]="true" [selectedId]="form.TrPurchaseAccountID" (selectedIdChange)="form.TrPurchaseAccountID = $event || null" placeholder="Select Tr. Purchase A/c"></app-account-picker></div>
              <div class="col-md-4 d-flex align-items-end gap-4 pb-1">
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.TrackCFTL" /> CF/TL</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.TrackBatchNo" /> Batch No.</label>
                <label class="form-check fw-semibold mb-0"><input class="form-check-input" type="checkbox" [(ngModel)]="form.TrackExpDate" /> Exp. Date</label>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styleUrls: ['../../styles/common.scss']
})
export class ProductGroupsComponent implements OnInit {
  rows: any[] = [];
  accounts: any[] = [];
  hsnList: any[] = [];
  selectedId: number | null = null;
  editingId: number | null = null;
  showForm = false;
  loading = false;
  saving = false;
  error = '';
  success = '';
  form: any = this.blank();

  cols: DssGridColumn[] = [
    { key: 'GroupName', label: 'Group Name', width: '160px' },
    { key: 'Alias', label: 'Alias', width: '70px' },
    { key: 'HSNCode', label: 'HSN', width: '100px' },
    { key: 'GSTRate', label: 'GST %', width: '80px', align: 'right' },
    { key: 'SalesAccountName', label: 'Sales A/c', width: '190px' },
    { key: 'PurchaseAccountName', label: 'Purchase A/c', width: '190px' },
    { key: 'TrackBatchNo', label: 'Batch', type: 'bool', width: '70px' },
    { key: 'TrackExpDate', label: 'Expiry', type: 'bool', width: '70px' }
  ];

  constructor(private cat: ProductCatalogService, private acc: AccountInfoService) {}
  ngOnInit(): void {
    this.load();
    this.acc.getAccounts().subscribe({ next: r => this.accounts = r.data || [] });
    this.cat.getHsnAll().subscribe({ next: r => this.hsnList = r.data || [] });
  }
  blank() { return { GroupName: '', Alias: '', HSNCode: '', GSTRate: 0, CompGSTRate: 0, SalesAccountID: null, PurchaseAccountID: null, TrSalesAccountID: null, TrPurchaseAccountID: null, StockAccountID: null, TrackCFTL: false, TrackBatchNo: true, TrackExpDate: true, IsActive: true }; }
  load(): void { this.loading = true; this.cat.getGroupsAll().subscribe({ next: r => { this.rows = r.data || []; this.loading = false; }, error: () => this.loading = false }); }
  startNew(): void { this.editingId = null; this.form = this.blank(); this.error = ''; this.showForm = true; }
  edit(row: any): void { this.editingId = row.GroupID; this.form = { ...row }; this.error = ''; this.showForm = true; }
  onHsnPick(code: string | null): void {
    this.form.HSNCode = code || '';
    const hit = this.hsnList.find(h => h.HSNCode === code);
    if (hit) { this.form.GSTRate = Number(hit.GSTRate || 0); this.form.CompGSTRate = Number(hit.CompGSTRate || 0); }
  }
  save(): void {
    if (!this.form.GroupName?.trim()) { this.error = 'Group Name is required.'; return; }
    this.saving = true; this.error = '';
    const req = this.editingId ? this.cat.updateGroup(this.editingId, this.form) : this.cat.createGroup(this.form);
    req.subscribe({
      next: r => { this.success = r.message || 'Saved!'; this.saving = false; this.showForm = false; this.load(); setTimeout(() => this.success = '', 3000); },
      error: e => { this.error = e.error?.message || 'Error saving group'; this.saving = false; }
    });
  }
  remove(id: number): void {
    if (!confirm('Delete this Product Group?')) return;
    this.cat.deleteGroup(id).subscribe({ next: () => { this.success = 'Deleted'; this.load(); setTimeout(() => this.success = '', 2500); }, error: e => this.error = e.error?.message || 'Delete failed' });
  }
}
