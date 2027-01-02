import {
  Component,
  Input,
  Output,
  EventEmitter,
  OnChanges,
  SimpleChanges,
  ChangeDetectionStrategy
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { PermissionService } from '../../services/permission.service';

export interface DssGridColumn {
  key: string;
  label: string;
  type?: 'text' | 'number' | 'currency' | 'date' | 'status' | 'bool' | 'balanceType' | 'badge';
  width?: string;
  align?: 'left' | 'center' | 'right';
  sortable?: boolean;
  filterable?: boolean;
  fallbackKeys?: string[];
}

@Component({
  selector: 'app-dss-grid',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.Eager,
  imports: [CommonModule, FormsModule],
  templateUrl: './dss-grid.component.html',
  styleUrls: ['./dss-grid.component.scss']
})
export class DssGridComponent implements OnChanges {
  @Input() title: string = 'Records';
  @Input() rows: any[] = [];
  @Input() columns: DssGridColumn[] = [];
  @Input() idKey: string = 'id';
  @Input() loading: boolean = false;
  @Input() selectedId: number | string | null = null;
  @Input() showStatusFilter: boolean = true;
  @Input() statusKey: string = 'IsActive';
  @Input() statusActiveLabel: string = 'Active';
  @Input() statusInactiveLabel: string = 'Inactive';
  @Input() addButtonLabel: string = 'New';
  @Input() noticeTitle: string = '';
  @Input() noticeText: string = '';
  @Input() pageSizeOptions: number[] = [10, 25, 50, 100];
  @Input() pageSize: number = 50;
  @Input() permissionModule: string = '';

  @Output() addNew = new EventEmitter<void>();
  @Output() editRow = new EventEmitter<any>();
  @Output() deleteRow = new EventEmitter<any>();
  @Output() rowSelect = new EventEmitter<any>();

  constructor(public perm: PermissionService) {}

  get canAdd(): boolean { return this.perm.canAdd(this.permissionModule || null); }
  get canEdit(): boolean { return this.perm.canEdit(this.permissionModule || null); }
  get canDelete(): boolean { return this.perm.canDelete(this.permissionModule || null); }

  statusFilter: 'all' | 'active' | 'inactive' = 'all';
  globalSearch: string = '';
  columnFilters: { [key: string]: string } = {};
  sortKey: string = '';
  sortDir: 'asc' | 'desc' = 'asc';
  currentPage: number = 1;

  processedRows: any[] = [];
  pagedRows: any[] = [];

  private normalize(val: string): string {
    return val.toLowerCase().replace(/\s+/g, '');
  }

  private matchesQuery(haystack: string, needle: string): boolean {
    const hLow = haystack.toLowerCase();
    const nLow = needle.toLowerCase().trim();
    if (!nLow) return true;
    if (hLow.includes(nLow)) return true;
    // Space-insensitive fallback (e.g., "sgst" matches "S G S T", "tds" matches "T D S Payable")
    return this.normalize(hLow).includes(this.normalize(nLow));
  }

  get hasActiveFilters(): boolean {
    return !!(this.globalSearch.trim() || this.statusFilter !== 'all' || Object.values(this.columnFilters).some(v => v && v.trim()));
  }

  onGlobalSearchChange(): void {
    this.currentPage = 1;
    this.applyAll();
  }

  clearAllFilters(): void {
    this.globalSearch = '';
    this.statusFilter = 'all';
    this.columnFilters = {};
    this.currentPage = 1;
    this.applyAll();
  }

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['rows'] || changes['columns'] || changes['pageSize']) {
      this.applyAll();
    }
  }

  getCellValue(row: any, col: DssGridColumn): any {
    if (!row) return '';
    const val = row[col.key];
    if (val !== undefined && val !== null && val !== '') return val;
    if (col.fallbackKeys) {
      for (const fk of col.fallbackKeys) {
        if (row[fk] !== undefined && row[fk] !== null && row[fk] !== '') return row[fk];
      }
    }
    return val ?? '';
  }

  onStatusFilterChange(): void {
    this.currentPage = 1;
    this.applyAll();
  }

  onColumnFilterChange(): void {
    this.currentPage = 1;
    this.applyAll();
  }

  toggleSort(col: DssGridColumn): void {
    if (col.sortable === false) return;
    if (this.sortKey === col.key) {
      this.sortDir = this.sortDir === 'asc' ? 'desc' : 'asc';
    } else {
      this.sortKey = col.key;
      this.sortDir = 'asc';
    }
    this.applyAll();
  }

  onPageSizeChange(): void {
    this.currentPage = 1;
    this.updatePagedRows();
  }

  get totalPages(): number {
    return Math.max(1, Math.ceil(this.processedRows.length / this.pageSize));
  }

  get pageNumbers(): number[] {
    const total = this.totalPages;
    const current = this.currentPage;
    const maxButtons = 5;
    let start = Math.max(1, current - Math.floor(maxButtons / 2));
    let end = Math.min(total, start + maxButtons - 1);
    if (end - start + 1 < maxButtons) {
      start = Math.max(1, end - maxButtons + 1);
    }
    const pages: number[] = [];
    for (let i = start; i <= end; i++) pages.push(i);
    return pages;
  }

  goToPage(page: number): void {
    const clamped = Math.max(1, Math.min(this.totalPages, page));
    if (clamped !== this.currentPage) {
      this.currentPage = clamped;
      this.updatePagedRows();
    }
  }

  applyAll(): void {
    let data = Array.isArray(this.rows) ? [...this.rows] : [];

    // Status dropdown filter
    if (this.showStatusFilter && this.statusFilter !== 'all') {
      data = data.filter((r) => {
        const val = r[this.statusKey];
        const isAct = val === true || val === 1 || val === '1' || val === 'Active' || val === 'Posted';
        return this.statusFilter === 'active' ? isAct : !isAct;
      });
    }

    // Global search across all columns (supports space-insensitive matching like "sgst" -> "S G S T")
    const gq = this.globalSearch.trim();
    if (gq) {
      data = data.filter((r) =>
        this.columns.some((col) => {
          const raw = this.getCellValue(r, col);
          return raw !== null && raw !== undefined && raw !== '' && this.matchesQuery(String(raw), gq);
        })
      );
    }

    // Per-column inline filters
    for (const col of this.columns) {
      const f = (this.columnFilters[col.key] || '').trim();
      if (!f) continue;
      data = data.filter((r) => {
        const raw = this.getCellValue(r, col);
        let text = '';
        if (col.type === 'status') {
          const isAct = this.isTruthy(raw);
          text = isAct ? this.statusActiveLabel : this.statusInactiveLabel;
        } else if (col.type === 'bool') {
          text = raw ? 'Yes' : 'No';
        } else {
          text = String(raw ?? '');
        }
        return this.matchesQuery(text, f);
      });
    }

    // Sorting
    if (this.sortKey) {
      const col = this.columns.find((c) => c.key === this.sortKey);
      const dir = this.sortDir === 'asc' ? 1 : -1;
      data.sort((a, b) => {
        const va = col ? this.getCellValue(a, col) : a[this.sortKey];
        const vb = col ? this.getCellValue(b, col) : b[this.sortKey];
        if (va === vb) return 0;
        if (va === null || va === undefined || va === '') return 1 * dir;
        if (vb === null || vb === undefined || vb === '') return -1 * dir;
        if (typeof va === 'number' && typeof vb === 'number') return (va - vb) * dir;
        return String(va).localeCompare(String(vb), undefined, { numeric: true, sensitivity: 'base' }) * dir;
      });
    }

    this.processedRows = data;
    if (this.currentPage > this.totalPages) this.currentPage = this.totalPages;
    this.updatePagedRows();
  }

  private updatePagedRows(): void {
    const start = (this.currentPage - 1) * this.pageSize;
    this.pagedRows = this.processedRows.slice(start, start + Number(this.pageSize));
  }

  getRowIndex(i: number): number {
    return (this.currentPage - 1) * Number(this.pageSize) + i + 1;
  }

  isRowSelected(row: any): boolean {
    return this.selectedId !== null && this.selectedId !== undefined && row[this.idKey] === this.selectedId;
  }

  isTruthy(val: any): boolean {
    return val === true || val === 1 || val === '1' || val === 'Active' || val === 'Posted';
  }
}
