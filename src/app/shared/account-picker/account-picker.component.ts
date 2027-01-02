import {
  Component, Input, Output, EventEmitter, ElementRef, ViewChild,
  HostListener, OnChanges, SimpleChanges, ChangeDetectionStrategy
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-account-picker',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="ap-wrap" [class.ap-compact]="compact" [class.ap-disabled]="disabled">
      <div class="ap-input-box" (click)="openDropdown()">
        <i class="bi bi-search ap-icon"></i>
        <input
          #searchInput
          type="text"
          class="ap-input"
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
          class="ap-clear"
          tabindex="-1"
          title="Clear"
          (mousedown)="clear($event)">
          &times;
        </button>
        <i class="bi bi-chevron-down ap-caret" *ngIf="!disabled"></i>
      </div>

      <!-- Fixed-position floating dropdown (never clipped by table overflow!) -->
      <div
        *ngIf="isOpen && !disabled"
        class="ap-dropdown"
        [ngStyle]="dropdownStyle"
        (mousedown)="$event.preventDefault()">
        <div class="ap-meta" *ngIf="filteredTotal > 0">
          Showing {{ visibleAccounts.length }} of {{ filteredTotal }} account{{ filteredTotal > 1 ? 's' : '' }}
          <span *ngIf="query" class="ap-meta-hint">for "{{ query }}"</span>
        </div>

        <div
          *ngFor="let a of visibleAccounts; let i = index"
          class="ap-option"
          [class.ap-active]="i === highlightIdx"
          [class.ap-selected]="selectedId != null && selectedId !== '' && +a.AccountID === +selectedId"
          (mouseenter)="highlightIdx = i"
          (click)="selectAccount(a)">
          <div class="ap-opt-top">
            <span class="ap-name">{{ a.AccountName }}<span *ngIf="a.City" class="ap-city">, {{ a.City }}</span></span>
            <span class="ap-code">{{ a.AccountCode }}</span>
          </div>
          <div class="ap-opt-sub">
            <span class="ap-grp" [class.ap-grp-cash]="isCashBank(a)">
              {{ a.MainGroupName || a.GroupName || 'Account' }}
            </span>
          </div>
        </div>

        <div *ngIf="visibleAccounts.length === 0" class="ap-empty">
          <i class="bi bi-inbox"></i> No matching account found
        </div>
      </div>
    </div>
  `,
  styles: [`
    .ap-wrap {
      position: relative;
      width: 100%;
    }
    .ap-input-box {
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
    .ap-input-box:focus-within {
      border-color: #1d8fe1;
      box-shadow: 0 0 0 2px rgba(29, 143, 225, 0.18);
    }
    .ap-compact .ap-input-box {
      height: 26px;
      border-radius: 2px;
      border-color: transparent;
      background: transparent;
      padding: 0 4px;
    }
    .ap-compact .ap-input-box:hover,
    .ap-compact .ap-input-box:focus-within {
      border-color: #1d8fe1;
      background: #ffffff;
    }
    .ap-disabled .ap-input-box {
      background: #f8fafc;
      opacity: 0.85;
    }
    .ap-icon {
      font-size: 0.72rem;
      color: #64748b;
      margin-right: 5px;
      flex-shrink: 0;
    }
    .ap-input {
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
    .ap-input::placeholder {
      color: #94a3b8;
      font-weight: 400;
    }
    .ap-clear {
      border: none;
      background: transparent;
      color: #64748b;
      font-size: 1rem;
      line-height: 1;
      padding: 0 3px;
      cursor: pointer;
    }
    .ap-clear:hover { color: #dc2626; }
    .ap-caret {
      font-size: 0.65rem;
      color: #64748b;
      margin-left: 3px;
      pointer-events: none;
      flex-shrink: 0;
    }
    .ap-dropdown {
      position: fixed;
      z-index: 2000;
      min-width: 310px;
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
    .ap-meta {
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
    .ap-meta-hint { color: #0369a1; }
    .ap-option {
      padding: 6px 10px;
      border-bottom: 1px solid #f1f5f9;
      cursor: pointer;
      display: flex;
      flex-direction: column;
      gap: 2px;
    }
    .ap-option.ap-active {
      background: #e0f2fe;
    }
    .ap-option.ap-selected {
      background: #dbeafe;
      border-left: 3px solid #0284c7;
    }
    .ap-opt-top {
      display: flex;
      justify-content: space-between;
      align-items: baseline;
      gap: 8px;
    }
    .ap-name {
      font-weight: 600;
      color: #0f172a;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }
    .ap-city {
      font-weight: 400;
      color: #475569;
    }
    .ap-code {
      font-size: 0.68rem;
      color: #64748b;
      flex-shrink: 0;
      font-family: ui-monospace, monospace;
    }
    .ap-opt-sub {
      display: flex;
      align-items: center;
      gap: 6px;
    }
    .ap-grp {
      font-size: 0.66rem;
      font-weight: 600;
      padding: 1px 6px;
      border-radius: 999px;
      background: #f1f5f9;
      color: #334155;
    }
    .ap-grp.ap-grp-cash {
      background: #d1fae5;
      color: #065f46;
    }
    .ap-empty {
      padding: 16px 12px;
      text-align: center;
      color: #64748b;
      font-size: 0.78rem;
    }
  `]
})
export class AccountPickerComponent implements OnChanges {
  @Input() accounts: any[] = [];
  @Input() selectedId: number | string | null | undefined = '';
  @Input() placeholder = 'Type to search account...';
  @Input() disabled = false;
  @Input() compact = false;
  @Input() maxResults = 60;
  /** Optional strict filter — e.g. [3, 4, 25] for Cash & Bank only */
  @Input() onlyMgCodes: number[] | null = null;
  /** Optional priority ordering — matching mg_codes appear at top */
  @Input() preferMgCodes: number[] | null = null;
  /** Optional account ID to exclude (e.g. header account in Contra) */
  @Input() excludeId: number | string | null = null;
  /** Emit null instead of '' when cleared (for nullable FK fields) */
  @Input() emitNullOnClear = false;

  @Output() selectedIdChange = new EventEmitter<number | string>();
  @Output() accountSelected = new EventEmitter<any | null>();

  @ViewChild('searchInput') searchInput?: ElementRef<HTMLInputElement>;

  query = '';
  isOpen = false;
  highlightIdx = 0;
  visibleAccounts: any[] = [];
  filteredTotal = 0;
  dropdownStyle: Record<string, string> = {};

  private editing = false;

  constructor(private hostRef: ElementRef<HTMLElement>) {}

  ngOnChanges(changes: SimpleChanges): void {
    if ((changes['selectedId'] || changes['accounts']) && !this.editing) {
      this.syncLabelFromId();
    }
    if (this.isOpen && (changes['accounts'] || changes['onlyMgCodes'] || changes['preferMgCodes'] || changes['excludeId'])) {
      this.refreshList();
    }
  }

  private syncLabelFromId(): void {
    if (this.selectedId === null || this.selectedId === undefined || this.selectedId === '') {
      this.query = '';
      return;
    }
    const found = (this.accounts || []).find(a => Number(a.AccountID) === Number(this.selectedId));
    this.query = found ? `${found.AccountName}${found.City ? ', ' + found.City : ''}` : '';
  }

  isCashBank(a: any): boolean {
    const mg = Number(a?.mg_code || 0);
    return mg === 3 || mg === 4 || mg === 25;
  }

  @HostListener('window:scroll')
  @HostListener('window:resize')
  onViewportChange(): void {
    if (this.isOpen) this.positionDropdown();
  }

  private positionDropdown(): void {
    const box = this.hostRef.nativeElement.querySelector('.ap-input-box') as HTMLElement | null;
    if (!box) return;
    const rect = box.getBoundingClientRect();
    const spaceBelow = window.innerHeight - rect.bottom;
    const dropH = Math.min(290, Math.max(110, (this.visibleAccounts.length || 1) * 44 + 28));
    const width = Math.min(Math.max(rect.width, 330), window.innerWidth - 16);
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
    // Select all text so typing immediately replaces the current selection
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
      this.syncLabelFromId();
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
      if (this.highlightIdx < this.visibleAccounts.length - 1) this.highlightIdx++;
    } else if (ev.key === 'ArrowUp') {
      ev.preventDefault();
      if (this.highlightIdx > 0) this.highlightIdx--;
    } else if (ev.key === 'Enter') {
      ev.preventDefault();
      const picked = this.visibleAccounts[this.highlightIdx];
      if (picked) this.selectAccount(picked);
    } else if (ev.key === 'Escape') {
      this.isOpen = false;
      this.editing = false;
      this.syncLabelFromId();
    }
  }

  private refreshList(ignoreCurrentLabel = false): void {
    const rawQ = this.query.trim().toLowerCase();
    const cur = (this.selectedId !== null && this.selectedId !== undefined && this.selectedId !== '')
      ? (this.accounts || []).find(a => Number(a.AccountID) === Number(this.selectedId))
      : null;
    const curLabel = cur ? `${cur.AccountName}${cur.City ? ', ' + cur.City : ''}`.toLowerCase() : '';
    const q = (ignoreCurrentLabel && rawQ === curLabel) ? '' : rawQ;
    const qNoSpace = q.replace(/\s+/g, '');

    const onlySet = this.onlyMgCodes && this.onlyMgCodes.length > 0 ? new Set(this.onlyMgCodes) : null;
    const preferSet = this.preferMgCodes && this.preferMgCodes.length > 0 ? new Set(this.preferMgCodes) : null;

    let matches = (this.accounts || []).filter(a => {
      if (this.excludeId && Number(a.AccountID) === Number(this.excludeId)) return false;
      if (onlySet && !onlySet.has(Number(a.mg_code || 0))) {
        if (!cur || Number(a.AccountID) !== Number(cur.AccountID)) return false;
      }
      if (!q) return true;
      const name = String(a.AccountName || '').toLowerCase();
      const code = String(a.AccountCode || '').toLowerCase();
      const grp = String(a.MainGroupName || a.GroupName || '').toLowerCase();
      const city = String(a.City || '').toLowerCase();
      return name.includes(q)
        || name.replace(/\s+/g, '').includes(qNoSpace)
        || code.includes(q)
        || grp.includes(q)
        || city.includes(q);
    });

    if (preferSet || q) {
      matches = matches.slice().sort((a, b) => {
        if (q) {
          const aStart = String(a.AccountName || '').toLowerCase().startsWith(q) ? 0 : 1;
          const bStart = String(b.AccountName || '').toLowerCase().startsWith(q) ? 0 : 1;
          if (aStart !== bStart) return aStart - bStart;
        }
        if (preferSet) {
          const aPref = preferSet.has(Number(a.mg_code || 0)) ? 0 : 1;
          const bPref = preferSet.has(Number(b.mg_code || 0)) ? 0 : 1;
          if (aPref !== bPref) return aPref - bPref;
        }
        return String(a.AccountName || '').localeCompare(String(b.AccountName || ''));
      });
    }

    this.filteredTotal = matches.length;
    this.visibleAccounts = matches.slice(0, this.maxResults);
    this.highlightIdx = 0;
  }

  selectAccount(a: any): void {
    this.selectedId = a.AccountID;
    this.query = `${a.AccountName}${a.City ? ', ' + a.City : ''}`;
    this.editing = false;
    this.isOpen = false;
    this.selectedIdChange.emit(a.AccountID);
    this.accountSelected.emit(a);
  }

  clear(ev: Event): void {
    ev.preventDefault();
    ev.stopPropagation();
    const emptyVal = this.emitNullOnClear ? null : '';
    this.selectedId = emptyVal as any;
    this.query = '';
    this.editing = true;
    this.selectedIdChange.emit(emptyVal as any);
    this.accountSelected.emit(null);
    this.refreshList(false);
    this.isOpen = true;
    this.positionDropdown();
    this.searchInput?.nativeElement.focus();
  }
}
