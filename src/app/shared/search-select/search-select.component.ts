import {
  Component, Input, Output, EventEmitter, ElementRef, ViewChild,
  HostListener, OnChanges, SimpleChanges, ChangeDetectionStrategy
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-search-select',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="ss-wrap" [class.ss-compact]="compact" [class.ss-disabled]="disabled">
      <div class="ss-input-box" (click)="openDropdown()">
        <i class="bi bi-search ss-icon"></i>
        <input
          #searchInput
          type="text"
          class="ss-input"
          [(ngModel)]="query"
          [placeholder]="placeholder"
          [disabled]="disabled"
          autocomplete="off"
          (focus)="onFocus()"
          (input)="onInput()"
          (keydown)="onKeydown($event)"
          (blur)="onBlur()" />
        <button
          *ngIf="query && !disabled"
          type="button"
          class="ss-clear"
          tabindex="-1"
          title="Clear"
          (mousedown)="clear($event)">
          &times;
        </button>
        <i class="bi bi-chevron-down ss-caret" *ngIf="!disabled"></i>
      </div>

      <!-- Fixed-position floating dropdown (never clipped by table overflow!) -->
      <div
        *ngIf="isOpen && !disabled"
        class="ss-dropdown"
        [ngStyle]="dropdownStyle"
        (mousedown)="$event.preventDefault()">
        <div class="ss-meta" *ngIf="filteredTotal > 0">
          Showing {{ visibleItems.length }} of {{ filteredTotal }}
          <span *ngIf="query" class="ss-meta-hint">for "{{ query }}"</span>
        </div>

        <div
          *ngFor="let item of visibleItems; let i = index"
          class="ss-option"
          [class.ss-active]="i === highlightIdx"
          [class.ss-selected]="isSelected(item)"
          (mouseenter)="highlightIdx = i"
          (click)="selectItem(item)">
          <div class="ss-opt-top">
            <span class="ss-name">{{ item[labelKey] }}</span>
            <span class="ss-code" *ngIf="codeKey && item[codeKey]">{{ item[codeKey] }}</span>
          </div>
          <div class="ss-opt-sub" *ngIf="subLabelKey && item[subLabelKey]">
            <span class="ss-grp">{{ item[subLabelKey] }}</span>
          </div>
        </div>

        <div *ngIf="visibleItems.length === 0" class="ss-empty">
          <i class="bi bi-inbox"></i> {{ emptyText }}
        </div>
      </div>
    </div>
  `,
  styles: [`
    .ss-wrap {
      position: relative;
      width: 100%;
    }
    .ss-input-box {
      position: relative;
      display: flex;
      align-items: center;
      width: 100%;
      background: #ffffff;
      border: 1px solid #94a3b8;
      border-radius: 3px;
      height: 30px;
      padding: 0 6px;
      transition: border-color 0.12s, box-shadow 0.12s;
    }
    .ss-input-box:focus-within {
      border-color: #1d8fe1;
      box-shadow: 0 0 0 2px rgba(29, 143, 225, 0.18);
    }
    .ss-compact .ss-input-box {
      height: 26px;
      border-radius: 2px;
      border-color: transparent;
      background: transparent;
      padding: 0 4px;
    }
    .ss-compact .ss-input-box:hover,
    .ss-compact .ss-input-box:focus-within {
      border-color: #1d8fe1;
      background: #ffffff;
    }
    .ss-disabled .ss-input-box {
      background: #f8fafc;
      opacity: 0.85;
    }
    .ss-icon {
      font-size: 0.72rem;
      color: #64748b;
      margin-right: 5px;
      flex-shrink: 0;
    }
    .ss-input {
      flex: 1;
      min-width: 0;
      width: 100%;
      border: none;
      outline: none;
      background: transparent;
      font-size: 0.78rem;
      font-weight: 500;
      color: #0f172a;
      padding: 0;
    }
    .ss-input::placeholder {
      color: #94a3b8;
      font-weight: 400;
    }
    .ss-clear {
      border: none;
      background: transparent;
      color: #64748b;
      font-size: 1rem;
      line-height: 1;
      padding: 0 3px;
      cursor: pointer;
    }
    .ss-clear:hover { color: #dc2626; }
    .ss-caret {
      font-size: 0.65rem;
      color: #64748b;
      margin-left: 3px;
      pointer-events: none;
      flex-shrink: 0;
    }
    .ss-dropdown {
      position: fixed;
      z-index: 2000;
      min-width: 280px;
      max-width: 94vw;
      max-height: 290px;
      overflow-y: auto;
      background: #ffffff;
      border: 1px solid #64748b;
      border-radius: 6px;
      box-shadow: 0 14px 36px rgba(15, 23, 42, 0.24);
      font-size: 0.77rem;
      color: #0f172a;
    }
    .ss-meta {
      position: sticky;
      top: 0;
      z-index: 2;
      padding: 4px 10px;
      background: #f1f5f9;
      border-bottom: 1px solid #cbd5e1;
      font-size: 0.68rem;
      font-weight: 600;
      color: #475569;
    }
    .ss-meta-hint { color: #0369a1; }
    .ss-option {
      padding: 6px 10px;
      border-bottom: 1px solid #f1f5f9;
      cursor: pointer;
      display: flex;
      flex-direction: column;
      gap: 2px;
    }
    .ss-option.ss-active { background: #e0f2fe; }
    .ss-option.ss-selected {
      background: #dbeafe;
      border-left: 3px solid #1d8fe1;
    }
    .ss-opt-top {
      display: flex;
      justify-content: space-between;
      align-items: baseline;
      gap: 8px;
    }
    .ss-name {
      font-weight: 600;
      color: #0f172a;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }
    .ss-code {
      font-size: 0.68rem;
      color: #64748b;
      flex-shrink: 0;
      font-family: ui-monospace, monospace;
    }
    .ss-opt-sub {
      display: flex;
      align-items: center;
      gap: 6px;
    }
    .ss-grp {
      font-size: 0.66rem;
      font-weight: 600;
      padding: 1px 6px;
      border-radius: 999px;
      background: #f1f5f9;
      color: #334155;
    }
    .ss-empty {
      padding: 16px 12px;
      text-align: center;
      color: #64748b;
      font-size: 0.78rem;
    }
  `]
})
export class SearchSelectComponent implements OnChanges {
  @Input() items: any[] = [];
  @Input() valueKey = 'id';
  @Input() labelKey = 'name';
  @Input() codeKey = '';
  @Input() subLabelKey = '';
  @Input() extraSearchKeys: string[] = [];
  @Input() selectedValue: any = '';
  @Input() placeholder = 'Type to search...';
  @Input() emptyText = 'No matching item found';
  @Input() disabled = false;
  @Input() compact = false;
  @Input() maxResults = 60;
  @Input() emitNullOnClear = false;

  @Output() selectedValueChange = new EventEmitter<any>();
  @Output() itemSelected = new EventEmitter<any | null>();

  @ViewChild('searchInput') searchInput?: ElementRef<HTMLInputElement>;

  query = '';
  isOpen = false;
  highlightIdx = 0;
  visibleItems: any[] = [];
  filteredTotal = 0;
  dropdownStyle: Record<string, string> = {};

  private editing = false;

  constructor(private hostRef: ElementRef<HTMLElement>) {}

  ngOnChanges(changes: SimpleChanges): void {
    if ((changes['selectedValue'] || changes['items']) && !this.editing) {
      this.syncLabel();
    }
    if (this.isOpen && changes['items']) {
      this.refreshList();
    }
  }

  private isEmpty(v: any): boolean {
    return v === null || v === undefined || v === '';
  }

  isSelected(item: any): boolean {
    if (this.isEmpty(this.selectedValue)) return false;
    return String(item?.[this.valueKey]) === String(this.selectedValue);
  }

  private syncLabel(): void {
    if (this.isEmpty(this.selectedValue)) {
      this.query = '';
      return;
    }
    const found = (this.items || []).find(it => String(it?.[this.valueKey]) === String(this.selectedValue));
    this.query = found ? String(found[this.labelKey] ?? '') : '';
  }

  @HostListener('window:scroll')
  @HostListener('window:resize')
  onViewportChange(): void {
    if (this.isOpen) this.positionDropdown();
  }

  private positionDropdown(): void {
    const box = this.hostRef.nativeElement.querySelector('.ss-input-box') as HTMLElement | null;
    if (!box) return;
    const rect = box.getBoundingClientRect();
    const spaceBelow = window.innerHeight - rect.bottom;
    const dropH = Math.min(290, Math.max(110, (this.visibleItems.length || 1) * 40 + 28));
    const width = Math.min(Math.max(rect.width, 290), window.innerWidth - 16);
    const left = Math.min(Math.max(8, rect.left), window.innerWidth - width - 8);

    if (spaceBelow < dropH && rect.top > spaceBelow) {
      this.dropdownStyle = {
        left: `${left}px`,
        width: `${width}px`,
        bottom: `${window.innerHeight - rect.top + 3}px`,
        top: 'auto'
      };
    } else {
      this.dropdownStyle = {
        left: `${left}px`,
        width: `${width}px`,
        top: `${rect.bottom + 3}px`,
        bottom: 'auto'
      };
    }
  }

  openDropdown(): void {
    if (this.disabled) return;
    this.searchInput?.nativeElement.focus();
  }

  onFocus(): void {
    if (this.disabled) return;
    this.editing = true;
    this.isOpen = true;
    setTimeout(() => this.searchInput?.nativeElement.select(), 0);
    this.refreshList(true);
    this.positionDropdown();
  }

  onInput(): void {
    this.editing = true;
    this.isOpen = true;
    this.highlightIdx = 0;
    this.refreshList(false);
    this.positionDropdown();
  }

  onBlur(): void {
    setTimeout(() => {
      this.isOpen = false;
      this.editing = false;
      this.syncLabel();
    }, 150);
  }

  onKeydown(ev: KeyboardEvent): void {
    if (!this.isOpen && (ev.key === 'ArrowDown' || ev.key === 'Enter')) {
      this.isOpen = true;
      this.refreshList(false);
      this.positionDropdown();
      return;
    }
    if (ev.key === 'ArrowDown') {
      ev.preventDefault();
      if (this.highlightIdx < this.visibleItems.length - 1) this.highlightIdx++;
    } else if (ev.key === 'ArrowUp') {
      ev.preventDefault();
      if (this.highlightIdx > 0) this.highlightIdx--;
    } else if (ev.key === 'Enter') {
      ev.preventDefault();
      const picked = this.visibleItems[this.highlightIdx];
      if (picked) this.selectItem(picked);
    } else if (ev.key === 'Escape') {
      this.isOpen = false;
      this.editing = false;
      this.syncLabel();
    }
  }

  private refreshList(ignoreCurrentLabel = false): void {
    const rawQ = this.query.trim().toLowerCase();
    const cur = !this.isEmpty(this.selectedValue)
      ? (this.items || []).find(it => String(it?.[this.valueKey]) === String(this.selectedValue))
      : null;
    const curLabel = cur ? String(cur[this.labelKey] ?? '').toLowerCase() : '';
    const q = (ignoreCurrentLabel && rawQ === curLabel) ? '' : rawQ;
    const qNoSpace = q.replace(/\s+/g, '');

    let matches = (this.items || []).filter(item => {
      if (!q) return true;
      const keys = [this.labelKey, this.codeKey, this.subLabelKey, ...(this.extraSearchKeys || [])].filter(Boolean);
      return keys.some(k => {
        const val = String(item?.[k] ?? '').toLowerCase();
        return val && (val.includes(q) || val.replace(/\s+/g, '').includes(qNoSpace));
      });
    });

    if (q) {
      matches = matches.slice().sort((a, b) => {
        const aStart = String(a?.[this.labelKey] ?? '').toLowerCase().startsWith(q) ? 0 : 1;
        const bStart = String(b?.[this.labelKey] ?? '').toLowerCase().startsWith(q) ? 0 : 1;
        if (aStart !== bStart) return aStart - bStart;
        return String(a?.[this.labelKey] ?? '').localeCompare(String(b?.[this.labelKey] ?? ''));
      });
    }

    this.filteredTotal = matches.length;
    this.visibleItems = matches.slice(0, this.maxResults);
    this.highlightIdx = 0;
  }

  selectItem(item: any): void {
    const val = item?.[this.valueKey];
    this.selectedValue = val;
    this.query = String(item?.[this.labelKey] ?? '');
    this.editing = false;
    this.isOpen = false;
    this.selectedValueChange.emit(val);
    this.itemSelected.emit(item);
  }

  clear(ev: Event): void {
    ev.preventDefault();
    ev.stopPropagation();
    const emptyVal = this.emitNullOnClear ? null : '';
    this.selectedValue = emptyVal;
    this.query = '';
    this.editing = true;
    this.selectedValueChange.emit(emptyVal);
    this.itemSelected.emit(null);
    this.refreshList(false);
    this.isOpen = true;
    this.positionDropdown();
    this.searchInput?.nativeElement.focus();
  }
}
