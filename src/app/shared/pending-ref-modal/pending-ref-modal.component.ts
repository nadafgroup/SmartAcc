import { Component, Input, Output, EventEmitter, OnChanges, SimpleChanges, HostListener, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

interface PendingParty {
  partyId: number;
  partyName: string;
  mobNo: string;
  location: string;
}

interface PendingDoc {
  docId: number;
  docNo: string;
  docDate: string;
  partyId: number;
  partyName: string;
  location: string;
  totalQty: number;
  items: any[];
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-pending-ref-modal',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="prm-backdrop" *ngIf="open" (click)="close()">
      <div class="prm-dialog" (click)="$event.stopPropagation()">
        <!-- Title Bar -->
        <div class="prm-titlebar">
          <div class="prm-title">
            <i class="bi bi-list-check"></i>
            <span>{{ title }}</span>
          </div>
          <button type="button" class="prm-close" (click)="close()" title="Close (Esc)">&times;</button>
        </div>

        <!-- Soft Mint Search + Ok Bar (matching dssAgri.NET) -->
        <div class="prm-searchbar">
          <label for="prmSearch">Search</label>
          <input
            id="prmSearch"
            type="text"
            [(ngModel)]="searchTerm"
            (ngModelChange)="onSearchChange()"
            placeholder="Search order no, party, location, or product..."
            autocomplete="off" />
          <span class="prm-picked-count" *ngIf="selectedCount > 0">
            {{ selectedCount }} item{{ selectedCount > 1 ? 's' : '' }} selected
          </span>
          <button type="button" class="prm-ok-btn" (click)="confirm()">Ok</button>
        </div>

        <!-- Loading -->
        <div class="prm-loading" *ngIf="loading">
          <div class="spinner-border spinner-border-sm text-primary" role="status"></div>
          <span>Loading pending {{ docLabel }} list...</span>
        </div>

        <!-- 3-PANE CASCADING LAYOUT (Sales Order / Delivery Challan) -->
        <div class="prm-panes prm-3pane" *ngIf="!loading && mode === '3pane'">
          <!-- Pane 1: Party List -->
          <div class="prm-pane prm-pane-party">
            <table class="prm-table">
              <thead>
                <tr>
                  <th>{{ partyLabel }}</th>
                  <th style="width: 145px;">Mob.No.</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let p of filteredParties"
                    [class.active-row]="activePartyId === p.partyId"
                    (click)="selectParty(p.partyId)">
                  <td>{{ p.partyName }}{{ p.location ? ',' + p.location : '' }}</td>
                  <td class="text-nowrap">{{ p.mobNo || '-' }}</td>
                </tr>
                <tr *ngIf="filteredParties.length === 0">
                  <td colspan="2" class="prm-empty">No pending {{ partyLabel.toLowerCase() }} orders found.</td>
                </tr>
              </tbody>
            </table>
          </div>

          <!-- Pane 2: Orders / Challans for Selected Party -->
          <div class="prm-pane prm-pane-orders">
            <table class="prm-table">
              <thead>
                <tr>
                  <th class="col-chk">Select</th>
                  <th style="width: 135px;">{{ docNoLabel }}</th>
                  <th style="width: 105px;">Date</th>
                  <th class="text-end" style="width: 95px;">Qty</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let d of visibleDocs"
                    [class.active-row]="activeDocId === d.docId"
                    (click)="selectDoc(d.docId)">
                  <td class="col-chk" (click)="$event.stopPropagation()">
                    <input
                      type="checkbox"
                      [checked]="isDocChecked(d)"
                      [indeterminate]="isDocPartial(d)"
                      (change)="toggleDoc(d, $any($event.target).checked)" />
                  </td>
                  <td><strong>{{ d.docNo }}</strong></td>
                  <td class="text-nowrap">{{ formatDate(d.docDate) }}</td>
                  <td class="text-end">{{ formatQty(d.totalQty) }}</td>
                </tr>
                <tr *ngIf="visibleDocs.length === 0">
                  <td colspan="4" class="prm-empty">No pending {{ docLabel }}s.</td>
                </tr>
              </tbody>
            </table>
          </div>

          <!-- Pane 3: Product Line Items for Active Order -->
          <div class="prm-pane prm-pane-items">
            <table class="prm-table">
              <thead>
                <tr>
                  <th class="col-chk">Select</th>
                  <th>Product</th>
                  <th *ngIf="showBatch" style="width: 120px;">Batch / Exp</th>
                  <th class="text-end" style="width: 85px;">Qty</th>
                  <th class="text-end" style="width: 65px;">Free</th>
                  <th class="text-end" style="width: 68px;">Cases</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let it of visibleItems"
                    [class.active-row]="activeItemKey === itemKey(it)"
                    (click)="activeItemKey = itemKey(it)">
                  <td class="col-chk" (click)="$event.stopPropagation()">
                    <input type="checkbox" [(ngModel)]="it._selected" />
                  </td>
                  <td>{{ it.ProductName }}{{ it.ProductCode ? ' (' + it.ProductCode + ')' : '' }}</td>
                  <td *ngIf="showBatch" class="text-nowrap small">
                    {{ it.BatchNo || '-' }}{{ it.ExpiryDate ? ' · ' + formatDate(it.ExpiryDate) : '' }}
                  </td>
                  <td class="text-end">{{ formatQty(it.PendingQty) }}</td>
                  <td class="text-end">{{ formatQty(it.FreeQty || 0) }}</td>
                  <td class="text-end">{{ it.Cases || 0 }}</td>
                </tr>
                <tr *ngIf="visibleItems.length === 0">
                  <td [attr.colspan]="showBatch ? 6 : 5" class="prm-empty">Select an order above to view pending items.</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- 2-PANE MASTER-DETAIL LAYOUT (Purchase Order / Inward GRN) -->
        <div class="prm-panes prm-2pane" *ngIf="!loading && mode === '2pane'">
          <!-- Pane 1: Pending Orders / Inwards -->
          <div class="prm-pane prm-pane-orders-top">
            <table class="prm-table">
              <thead>
                <tr>
                  <th class="col-chk">Select</th>
                  <th style="width: 135px;">{{ docNoLabel }}</th>
                  <th style="width: 105px;">Date</th>
                  <th>{{ partyLabel }}</th>
                  <th style="width: 145px;">Location</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let d of visibleDocs"
                    [class.active-row]="activeDocId === d.docId"
                    (click)="selectDoc(d.docId)">
                  <td class="col-chk" (click)="$event.stopPropagation()">
                    <input
                      type="checkbox"
                      [checked]="isDocChecked(d)"
                      [indeterminate]="isDocPartial(d)"
                      (change)="toggleDoc(d, $any($event.target).checked)" />
                  </td>
                  <td><strong>{{ d.docNo }}</strong></td>
                  <td class="text-nowrap">{{ formatDate(d.docDate) }}</td>
                  <td>{{ d.partyName }}</td>
                  <td>{{ d.location || '-' }}</td>
                </tr>
                <tr *ngIf="visibleDocs.length === 0">
                  <td colspan="5" class="prm-empty">No pending {{ docLabel }} items found.</td>
                </tr>
              </tbody>
            </table>
          </div>

          <!-- Pane 2: Product Line Items for Active Order -->
          <div class="prm-pane prm-pane-items-bot">
            <table class="prm-table">
              <thead>
                <tr>
                  <th class="col-chk">Select</th>
                  <th>Product</th>
                  <th *ngIf="showBatch" style="width: 120px;">Batch / Exp</th>
                  <th class="text-end" style="width: 85px;">Qty</th>
                  <th class="text-end" style="width: 65px;">Free</th>
                  <th class="text-end" style="width: 68px;">Cases</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let it of visibleItems"
                    [class.active-row]="activeItemKey === itemKey(it)"
                    (click)="activeItemKey = itemKey(it)">
                  <td class="col-chk" (click)="$event.stopPropagation()">
                    <input type="checkbox" [(ngModel)]="it._selected" />
                  </td>
                  <td>{{ it.ProductName }}{{ it.ProductCode ? ' (' + it.ProductCode + ')' : '' }}</td>
                  <td *ngIf="showBatch" class="text-nowrap small">
                    {{ it.BatchNo || '-' }}{{ it.ExpiryDate ? ' · ' + formatDate(it.ExpiryDate) : '' }}
                  </td>
                  <td class="text-end">{{ formatQty(it.PendingQty) }}</td>
                  <td class="text-end">{{ formatQty(it.FreeQty || 0) }}</td>
                  <td class="text-end">{{ it.Cases || 0 }}</td>
                </tr>
                <tr *ngIf="visibleItems.length === 0">
                  <td [attr.colspan]="showBatch ? 6 : 5" class="prm-empty">Select an order above to view pending items.</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  `,
  styles: [`
    .prm-backdrop {
      position: fixed;
      inset: 0;
      background: rgba(15, 23, 42, 0.45);
      display: flex;
      align-items: center;
      justify-content: center;
      z-index: 1200;
      padding: 12px;
    }
    .prm-dialog {
      width: 680px;
      max-width: 96vw;
      height: 560px;
      max-height: 92dvh;
      background: #fefce8;
      border: 1px solid #64748b;
      border-radius: 4px;
      box-shadow: 0 18px 46px rgba(15, 23, 42, 0.35);
      display: flex;
      flex-direction: column;
      overflow: hidden;
      font-size: 0.78rem;
      color: #0f172a;
    }
    .prm-titlebar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 6px 12px;
      background: linear-gradient(180deg, #ffffff 0%, #f1f5f9 100%);
      border-bottom: 1px solid #cbd5e1;
    }
    .prm-title {
      display: inline-flex;
      align-items: center;
      gap: 7px;
      font-weight: 700;
      font-size: 0.84rem;
      color: #0f2447;
    }
    .prm-close {
      border: none;
      background: transparent;
      font-size: 1.25rem;
      line-height: 1;
      color: #475569;
      cursor: pointer;
      padding: 0 4px;
    }
    .prm-close:hover { color: #dc2626; }
    .prm-searchbar {
      display: flex;
      align-items: center;
      gap: 10px;
      padding: 9px 12px;
      background: #eef9ee;
      border-bottom: 1px solid #94a3b8;
      flex-wrap: wrap;
    }
    .prm-searchbar label {
      font-weight: 600;
      color: #1e293b;
      margin: 0;
    }
    .prm-searchbar input {
      flex: 1;
      min-width: 150px;
      max-width: 260px;
      height: 28px;
      padding: 2px 8px;
      border: 1px solid #94a3b8;
      background: #ffffff;
      border-radius: 2px;
      font-size: 0.79rem;
      outline: none;
    }
    .prm-searchbar input:focus {
      border-color: #0284c7;
      box-shadow: 0 0 0 2px rgba(2, 132, 199, 0.16);
    }
    .prm-picked-count {
      font-size: 0.72rem;
      font-weight: 700;
      color: #065f46;
      background: #d1fae5;
      border: 1px solid #6ee7b7;
      padding: 2px 8px;
      border-radius: 999px;
    }
    .prm-ok-btn {
      margin-left: auto;
      min-width: 68px;
      height: 28px;
      padding: 0 18px;
      border: 1px solid #64748b;
      border-radius: 3px;
      background: linear-gradient(180deg, #f8fafc 0%, #e2e8f0 100%);
      color: #0f172a;
      font-weight: 700;
      font-size: 0.78rem;
      cursor: pointer;
    }
    .prm-ok-btn:hover {
      background: linear-gradient(180deg, #e0f2fe 0%, #bae6fd 100%);
      border-color: #0284c7;
    }
    .prm-loading {
      flex: 1;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 10px;
      color: #334155;
      font-weight: 600;
    }
    .prm-panes {
      flex: 1;
      display: flex;
      flex-direction: column;
      min-height: 0;
    }
    .prm-pane {
      overflow: auto;
      background: #fffde7;
      border-bottom: 2px solid #334155;
    }
    .prm-pane:last-child { border-bottom: none; }
    .prm-2pane .prm-pane-orders-top { flex: 1 1 50%; }
    .prm-2pane .prm-pane-items-bot  { flex: 1 1 50%; }
    .prm-3pane .prm-pane-party  { flex: 0 0 28%; }
    .prm-3pane .prm-pane-orders { flex: 0 0 34%; }
    .prm-3pane .prm-pane-items  { flex: 1 1 38%; }

    .prm-table {
      width: 100%;
      border-collapse: collapse;
      background: #ffffff;
    }
    .prm-table thead th {
      position: sticky;
      top: 0;
      z-index: 2;
      background: #f1f5f9;
      border-bottom: 1px solid #94a3b8;
      border-right: 1px solid #cbd5e1;
      padding: 4px 8px;
      font-weight: 600;
      font-size: 0.75rem;
      color: #1e293b;
      text-align: left;
      white-space: nowrap;
    }
    .prm-table tbody td {
      border-bottom: 1px solid #cbd5e1;
      border-right: 1px solid #e2e8f0;
      padding: 4px 8px;
      font-size: 0.77rem;
      cursor: pointer;
      vertical-align: middle;
    }
    .prm-table tbody tr:hover td { background: #eff6ff; }
    .prm-table tbody tr.active-row td {
      background: #0078d7;
      color: #ffffff;
    }
    .prm-table tbody tr.active-row strong { color: #ffffff; }
    .col-chk {
      width: 56px;
      text-align: center !important;
    }
    .col-chk input[type="checkbox"] {
      width: 15px;
      height: 15px;
      cursor: pointer;
      accent-color: #0078d7;
      vertical-align: middle;
    }
    .prm-empty {
      text-align: center !important;
      padding: 18px 10px !important;
      color: #64748b;
      background: #fffde7 !important;
      cursor: default !important;
      border-right: none !important;
    }
    @media (max-width: 600px) {
      .prm-dialog { width: 100%; height: 88dvh; }
      .prm-searchbar input { max-width: none; }
    }
  `]
})
export class PendingRefModalComponent implements OnChanges {
  @Input() open = false;
  @Input() mode: '2pane' | '3pane' = '2pane';
  @Input() title = 'Pending Order';
  @Input() partyLabel = 'Supplier';
  @Input() docLabel = 'Order';
  @Input() docNoLabel = 'Order No.';
  @Input() showBatch = false;
  @Input() loading = false;
  @Input() items: any[] = [];

  @Input() partyIdKey = 'SupplierAccountID';
  @Input() partyNameKey = 'SupplierName';
  @Input() docIdKey = 'POID';
  @Input() docNoKey = 'PONo';
  @Input() docDateKey = 'PODate';
  @Input() itemIdKey = 'POItemID';

  @Output() closeClick = new EventEmitter<void>();
  @Output() confirmClick = new EventEmitter<any[]>();

  searchTerm = '';
  parties: PendingParty[] = [];
  docs: PendingDoc[] = [];

  activePartyId: number | null = null;
  activeDocId: number | null = null;
  activeItemKey: string | number | null = null;

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['open'] && this.open) {
      this.searchTerm = '';
    }
    if (changes['items'] || changes['open'] || changes['docIdKey'] || changes['partyIdKey']) {
      this.rebuildIndex();
    }
  }

  @HostListener('document:keydown.escape')
  onEsc(): void {
    if (this.open) this.close();
  }

  private rebuildIndex(): void {
    const partyMap = new Map<number, PendingParty>();
    const docMap = new Map<number, PendingDoc>();

    for (const it of (this.items || [])) {
      const pid = Number(it[this.partyIdKey]);
      if (!partyMap.has(pid)) {
        partyMap.set(pid, {
          partyId: pid,
          partyName: it[this.partyNameKey] || 'Unknown',
          mobNo: it.MobNo || '',
          location: it.Location || ''
        });
      }
      const did = Number(it[this.docIdKey]);
      if (!docMap.has(did)) {
        docMap.set(did, {
          docId: did,
          docNo: it[this.docNoKey] || String(did),
          docDate: it[this.docDateKey] || '',
          partyId: pid,
          partyName: it[this.partyNameKey] || 'Unknown',
          location: it.Location || '',
          totalQty: 0,
          items: []
        });
      }
      const doc = docMap.get(did)!;
      doc.items.push(it);
      doc.totalQty = Number((doc.totalQty + Number(it.PendingQty || 0)).toFixed(3));
    }

    this.parties = Array.from(partyMap.values());
    this.docs = Array.from(docMap.values());

    if (this.mode === '3pane') {
      const pList = this.filteredParties;
      if (!pList.some(p => p.partyId === this.activePartyId)) {
        this.activePartyId = pList[0]?.partyId ?? null;
      }
    } else {
      this.activePartyId = null;
    }

    const dList = this.visibleDocs;
    if (!dList.some(d => d.docId === this.activeDocId)) {
      this.activeDocId = dList[0]?.docId ?? null;
    }
    const iList = this.visibleItems;
    this.activeItemKey = iList[0] ? this.itemKey(iList[0]) : null;
  }

  private matchesSearch(d: PendingDoc): boolean {
    const q = this.searchTerm.trim().toLowerCase();
    if (!q) return true;
    const party = this.parties.find(p => p.partyId === d.partyId);
    if (d.docNo.toLowerCase().includes(q)) return true;
    if (d.partyName.toLowerCase().includes(q)) return true;
    if (d.location.toLowerCase().includes(q)) return true;
    if ((party?.mobNo || '').toLowerCase().includes(q)) return true;
    return d.items.some(it =>
      String(it.ProductName || '').toLowerCase().includes(q) ||
      String(it.ProductCode || '').toLowerCase().includes(q) ||
      String(it.BatchNo || '').toLowerCase().includes(q)
    );
  }

  get filteredParties(): PendingParty[] {
    const matchingPartyIds = new Set(this.docs.filter(d => this.matchesSearch(d)).map(d => d.partyId));
    return this.parties.filter(p => matchingPartyIds.has(p.partyId));
  }

  get visibleDocs(): PendingDoc[] {
    return this.docs.filter(d => {
      if (this.mode === '3pane' && this.activePartyId !== null && d.partyId !== this.activePartyId) {
        return false;
      }
      return this.matchesSearch(d);
    });
  }

  get visibleItems(): any[] {
    const doc = this.docs.find(d => d.docId === this.activeDocId);
    return doc ? doc.items : [];
  }

  get selectedCount(): number {
    return (this.items || []).filter(it => it._selected).length;
  }

  onSearchChange(): void {
    if (this.mode === '3pane') {
      const pList = this.filteredParties;
      if (!pList.some(p => p.partyId === this.activePartyId)) {
        this.activePartyId = pList[0]?.partyId ?? null;
      }
    }
    const dList = this.visibleDocs;
    if (!dList.some(d => d.docId === this.activeDocId)) {
      this.activeDocId = dList[0]?.docId ?? null;
    }
  }

  selectParty(partyId: number): void {
    this.activePartyId = partyId;
    const dList = this.visibleDocs;
    this.activeDocId = dList[0]?.docId ?? null;
    const iList = this.visibleItems;
    this.activeItemKey = iList[0] ? this.itemKey(iList[0]) : null;
  }

  selectDoc(docId: number): void {
    this.activeDocId = docId;
    const iList = this.visibleItems;
    this.activeItemKey = iList[0] ? this.itemKey(iList[0]) : null;
  }

  isDocChecked(d: PendingDoc): boolean {
    return d.items.length > 0 && d.items.every(it => Boolean(it._selected));
  }

  isDocPartial(d: PendingDoc): boolean {
    const sel = d.items.filter(it => it._selected).length;
    return sel > 0 && sel < d.items.length;
  }

  toggleDoc(d: PendingDoc, checked: boolean): void {
    this.activeDocId = d.docId;
    for (const it of d.items) it._selected = checked;
  }

  itemKey(it: any): string | number {
    return it[this.itemIdKey] ?? it.ProductID;
  }

  formatDate(val: any): string {
    if (!val) return '';
    const s = String(val).slice(0, 10);
    const m = s.match(/^(\d{4})-(\d{2})-(\d{2})$/);
    return m ? `${m[3]}/${m[2]}/${m[1]}` : s;
  }

  formatQty(val: any): string {
    const n = Number(val || 0);
    return Number.isInteger(n) ? String(n) : n.toFixed(3);
  }

  confirm(): void {
    const picked = (this.items || []).filter(it => it._selected);
    this.confirmClick.emit(picked);
  }

  close(): void {
    this.closeClick.emit();
  }
}
