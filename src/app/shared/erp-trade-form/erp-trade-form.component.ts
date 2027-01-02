import { Component, Input, Output, EventEmitter, OnInit, OnChanges, SimpleChanges, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient, HttpParams } from '@angular/common/http';
import { DssToolbarComponent } from '../dss-toolbar/dss-toolbar.component';
import { AccountPickerComponent } from '../account-picker/account-picker.component';
import { SearchSelectComponent } from '../search-select/search-select.component';
import { GstConfigService } from '../../services/gst-config.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';
import { PermissionService } from '../../services/permission.service';
import { ExtraMastersService } from '../../services/extra-masters.service';
import { ProductCatalogService } from '../../services/product-catalog.service';

export interface ErpLineItem {
  ProductID?: number | string;
  ExpenseAccountID?: number | string;
  IncomeAccountID?: number | string;
  Description?: string;
  HSNSAC?: string;
  UnitID?: number | string;
  RefLabel?: string;
  SourcePOID?: number | null;
  SourcePOItemID?: number | null;
  SourceInwardID?: number | null;
  SourceInwardItemID?: number | null;
  SourceSOID?: number | null;
  SourceSOItemID?: number | null;
  SourceChallanID?: number | null;
  SourceChallanItemID?: number | null;
  SourceInvoiceItemID?: number | null;
  SourceSaleItemID?: number | null;
  Cases: number;
  Qty: number;
  FreeQty: number;
  Rate: number;
  MRP: number;
  GodownName: string;
  BatchNo: string;
  MfgDate: string;
  ExpiryDate: string;
  DiscPer: 'Pct' | 'UOM' | 'Amt';
  DiscRate: number;
  SpecialDiscount: number;
  TaxPercent: number;
  SGSTPercent: number;
  CGSTPercent: number;
  IGSTPercent: number;
  RebateAmount: number;
  CessPercent: number;
}

export interface ErpChargeRow {
  ChargeName: string;
  TaxableAmount: number;
  SGSTPercent: number;
  CGSTPercent: number;
  IGSTPercent: number;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-erp-trade-form',
  standalone: true,
  imports: [CommonModule, FormsModule, DssToolbarComponent, AccountPickerComponent, SearchSelectComponent],
  templateUrl: './erp-trade-form.component.html',
  styleUrls: ['./erp-trade-form.component.scss']
})
export class ErpTradeFormComponent implements OnInit, OnChanges {
  @Input() title = 'Purchase Invoice';
  @Input() badgeLabel = 'Supplier Purchase';
  @Input() side: 'purchase' | 'sales' = 'purchase';
  @Input() docKind: 'order' | 'receipt' | 'invoice' | 'return' | 'other' = 'invoice';
  @Input() isNonTrading = false;
  @Input() viewOnly = false;
  @Input() saving = false;
  @Input() showOrderRef = true;
  @Input() showSecondRef = true;
  @Input() orderRefLabel = 'Order No.';
  @Input() secondRefLabel = 'Inward No.';
  @Input() showReturnReason = false;
  @Input() showCategory = false;
  @Input() categoryOptions: string[] = [];
  @Input() reasonOptions: string[] = [
    'Damaged / Defective', 'Excess Quantity', 'Rate / Billing Error',
    'Quality Rejected', 'Expiry / Near Expiry', 'Customer Cancelled', 'Other'
  ];
  @Input() useBatchPicker = false;

  @Input() header: any = {};
  @Input() items: ErpLineItem[] = [];
  @Input() charges: ErpChargeRow[] = [];

  @Input() accounts: any[] = [];
  @Input() products: any[] = [];
  @Input() units: any[] = [];
  @Input() taxRates: any[] = [];
  @Input() godowns: any[] = [];
  @Input() batches: any[] = [];

  @Output() saveClick = new EventEmitter<void>();
  @Output() newClick = new EventEmitter<void>();
  @Output() undoClick = new EventEmitter<void>();
  @Output() printClick = new EventEmitter<void>();
  @Output() closeClick = new EventEmitter<void>();
  @Output() orderRefClick = new EventEmitter<void>();
  @Output() secondRefClick = new EventEmitter<void>();
  @Output() itemsChange = new EventEmitter<ErpLineItem[]>();
  @Output() chargesChange = new EventEmitter<ErpChargeRow[]>();

  activeTab: 'product' | 'discount' | 'taxable' | 'charges' | 'posting' | 'einvoice' = 'product';
  selectedIndex = 0;
  sysConfig: any = {};
  departments: any[] = [];
  productGroups: any[] = [];
  private billingConfigLoaded = false;

  constructor(
    private http: HttpClient,
    private gstConfigService: GstConfigService,
    private extraMastersService: ExtraMastersService,
    private productCatalogService: ProductCatalogService,
    public workspaceCtx: WorkspaceContextService,
    public perm: PermissionService
  ) {}

  get isBranchTransfer(): boolean {
    const b = String(this.badgeLabel || '').toLowerCase();
    return b.includes('inter-branch');
  }

  get isQuotation(): boolean {
    return String(this.badgeLabel || '').toLowerCase().includes('quotation');
  }

  get isDeptAllowed(): boolean {
    return !this.isBranchTransfer && !this.isQuotation && this.docKind !== 'order';
  }

  get isBillingSeriesManaged(): boolean {
    return this.isDeptAllowed || this.isSalesGroupAllowed;
  }

  get isSalesGroupAllowed(): boolean {
    return this.side === 'sales'
      && (this.docKind === 'invoice' || this.docKind === 'return')
      && !this.isNonTrading
      && !this.isBranchTransfer;
  }

  get showDeptDropdown(): boolean {
    return Boolean(this.sysConfig?.BillDeptWise) && this.isDeptAllowed && this.departments.length > 0;
  }

  get showGroupDropdown(): boolean {
    return Boolean(this.sysConfig?.BillGroupWise) && this.isSalesGroupAllowed && this.productGroups.length > 0;
  }

  get filteredProducts(): any[] {
    if (!this.showGroupDropdown || !this.header?.ProductGroupID) {
      return this.products;
    }
    const gid = Number(this.header.ProductGroupID);
    const activeIds = new Set(
      (this.items || [])
        .map(it => Number(it.ProductID))
        .filter(n => !isNaN(n) && n > 0)
    );
    return this.products.filter(p => Number(p.GroupID) === gid || activeIds.has(Number(p.ProductID)));
  }

  get canModify(): boolean {
    return this.perm.canAdd() || this.perm.canEdit();
  }

  get effectiveReadOnly(): boolean {
    return this.viewOnly || !this.canModify;
  }

  get activeScopeLabel(): string {
    return this.workspaceCtx.getScopeLabel();
  }

  ngOnInit(): void {
    if (this.header && !this.viewOnly && !this.header._loadedFromApi && this.isBillingSeriesManaged) {
      this.header._billingManaged = true;
    }
    this.gstConfigService.getSystemConfig().subscribe({
      next: (res) => {
        this.sysConfig = res?.data || {};
        this.billingConfigLoaded = true;
        this.initDeptGroupDefaultsAndNumber();
      },
      error: () => {
        this.billingConfigLoaded = true;
      }
    });
    if (this.isDeptAllowed) {
      this.extraMastersService.getDepartments().subscribe({
        next: (res) => {
          this.departments = (res?.data || []).filter((d: any) => d.IsActive !== false);
          this.initDeptGroupDefaultsAndNumber();
        },
        error: () => {}
      });
    }
    if (this.isSalesGroupAllowed) {
      this.productCatalogService.getGroupsAll().subscribe({
        next: (res) => {
          this.productGroups = (res?.data || []).filter((g: any) => g.IsActive !== false);
          this.initDeptGroupDefaultsAndNumber();
        },
        error: () => {}
      });
    }
  }

  private initDeptGroupDefaultsAndNumber(): void {
    if (!this.billingConfigLoaded || !this.header || this.viewOnly || this.header._loadedFromApi) return;
    if (!this.isBillingSeriesManaged) return;

    if (this.showDeptDropdown && !this.header.DepartmentID && this.departments.length > 0) {
      this.header.DepartmentID = Number(this.departments[0].DepartmentID);
    }
    if (this.showGroupDropdown && !this.header.ProductGroupID && this.productGroups.length > 0) {
      this.header.ProductGroupID = Number(this.productGroups[0].GroupID);
    }

    if (this.showDeptDropdown && !this.departments.length) return;
    if (this.showGroupDropdown && !this.productGroups.length) return;

    this.refreshBillingDocNo();
  }

  onDeptOrGroupChange(): void {
    if (this.viewOnly || this.header?._loadedFromApi || !this.isBillingSeriesManaged) return;
    this.refreshBillingDocNo();
  }

  private refreshBillingDocNo(): void {
    if (!this.header || this.viewOnly || this.header._loadedFromApi || !this.isBillingSeriesManaged) return;
    this.header._billingManaged = true;
    let params = new HttpParams()
      .set('side', this.side)
      .set('docKind', this.docKind);
    if (this.showDeptDropdown && this.header.DepartmentID) {
      params = params.set('departmentId', String(this.header.DepartmentID));
    }
    if (this.showGroupDropdown && this.header.ProductGroupID) {
      params = params.set('productGroupId', String(this.header.ProductGroupID));
    }
    this.http.get<any>('/api/billing-next-no', { params }).subscribe({
      next: (res) => {
        if (res?.data?.DocNo && !this.viewOnly && !this.header?._loadedFromApi) {
          this.header.DocNo = res.data.DocNo;
        }
      },
      error: () => {}
    });
  }

  private configAccountName(accountId: any, fallback: string): string {
    if (!accountId) return fallback;
    const acc = this.accounts.find(a => a.AccountID == accountId);
    return acc ? acc.AccountName : fallback;
  }

  private resolveTradingLabel(): string {
    if (this.isNonTrading) {
      return this.side === 'purchase' ? 'Service / Asset / Expense Accounts' : 'Service / Other Income Accounts';
    }
    if (this.docKind === 'return') {
      const cfgId = this.side === 'purchase' ? this.sysConfig.PurDebitNoteAccountID : this.sysConfig.SalDebitNoteAccountID;
      return this.configAccountName(cfgId, this.side === 'purchase' ? 'Purchase Debit Note' : 'Sales Debit Note');
    }
    const groupPattern = this.side === 'purchase' ? 'purchase account' : 'sales account';
    const match = this.accounts.find(a =>
      String(a.GroupName || '').toLowerCase().includes(groupPattern) &&
      !String(a.AccountName || '').toLowerCase().includes('transper') &&
      !String(a.AccountName || '').toLowerCase().includes('transfer')
    );
    return match ? match.AccountName : (this.side === 'purchase' ? 'Trading Purchase Account' : 'Trading Sales Account');
  }

  get postsToGL(): boolean {
    return this.docKind === 'invoice' || this.docKind === 'return' || this.docKind === 'other';
  }

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['items'] && this.selectedIndex >= this.items.length) {
      this.selectedIndex = Math.max(0, this.items.length - 1);
    }
    if (changes['header'] && !changes['header'].firstChange && this.header && !this.viewOnly && !this.header._loadedFromApi) {
      this.initDeptGroupDefaultsAndNumber();
    }
  }

  get partyLabel(): string { return this.side === 'purchase' ? 'Supplier' : 'Customer'; }
  get mainAmtLabel(): string { return this.side === 'purchase' ? 'Purchase' : 'Sales'; }
  get selectedItem(): ErpLineItem | null { return this.items[this.selectedIndex] || null; }
  get isLocal(): boolean { return (this.header?.PartyType || 'Local') !== 'Interstate'; }

  selectRow(i: number): void { this.selectedIndex = i; }

  onPartyChange(): void {
    const acc = this.accounts.find(a => a.AccountID == this.header.PartyAccountID);
    if (acc) {
      if (acc.GSTIN && !this.header.GSTNo) this.header.GSTNo = acc.GSTIN;
      if (acc.City && !this.header.Location) this.header.Location = acc.City;
    }
  }

  onCreditDaysChange(): void {
    const dStr = this.header.DocDate;
    if (!dStr) return;
    const d = new Date(dStr + 'T00:00:00');
    const days = Number(this.header.CreditDays || 0);
    d.setDate(d.getDate() + (isNaN(days) ? 0 : days));
    this.header.DueDate = d.toISOString().slice(0, 10);
  }

  onPartyTypeChange(): void {
    const local = this.isLocal;
    for (const it of this.items) {
      const totalPct = Number(it.TaxPercent || (Number(it.SGSTPercent || 0) + Number(it.CGSTPercent || 0) + Number(it.IGSTPercent || 0)) || 0);
      it.TaxPercent = totalPct;
      if (local) {
        it.SGSTPercent = this.r2(totalPct / 2);
        it.CGSTPercent = this.r2(totalPct / 2);
        it.IGSTPercent = 0;
      } else {
        it.SGSTPercent = 0;
        it.CGSTPercent = 0;
        it.IGSTPercent = totalPct;
      }
    }
    for (const c of this.charges) {
      const totalPct = Number(c.SGSTPercent || 0) + Number(c.CGSTPercent || 0) + Number(c.IGSTPercent || 0);
      if (local) { c.SGSTPercent = this.r2(totalPct / 2); c.CGSTPercent = this.r2(totalPct / 2); c.IGSTPercent = 0; }
      else { c.SGSTPercent = 0; c.CGSTPercent = 0; c.IGSTPercent = totalPct; }
    }
  }

  onProductChange(it: ErpLineItem): void {
    const p = this.products.find(x => x.ProductID == it.ProductID);
    if (p) {
      it.Rate = Number(p.Price || p.PurchaseRate || 0);
      if (!it.MRP) it.MRP = Number(p.MRP || p.Price || 0);
      if (p.HSNCode) it.HSNSAC = String(p.HSNCode);
      if (p.GSTRate !== undefined && p.GSTRate !== null && Number(p.GSTRate) > 0 && this.header?.TaxType !== 'Exempt') {
        it.TaxPercent = Number(p.GSTRate);
        this.onTaxPctChange(it);
      }
      if (!it.UnitID && (p.StockUnitID || p.PackUnitID)) {
        it.UnitID = p.StockUnitID || p.PackUnitID;
      }
    }
  }

  onTaxPctChange(it: ErpLineItem): void {
    const t = Number(it.TaxPercent || 0);
    if (this.isLocal) {
      it.SGSTPercent = this.r2(t / 2);
      it.CGSTPercent = this.r2(t / 2);
      it.IGSTPercent = 0;
    } else {
      it.SGSTPercent = 0;
      it.CGSTPercent = 0;
      it.IGSTPercent = t;
    }
  }

  batchesFor(productId: any): any[] {
    if (!productId) return [];
    return this.batches.filter(b => b.ProductID == productId);
  }

  onBatchPick(it: ErpLineItem, batchNo: string): void {
    const b = this.batches.find(x => x.ProductID == it.ProductID && x.BatchNo === batchNo);
    if (b) {
      it.MfgDate = b.MfgDate ? String(b.MfgDate).slice(0, 10) : '';
      it.ExpiryDate = b.ExpiryDate ? String(b.ExpiryDate).slice(0, 10) : '';
    }
  }

  addItem(): void {
    const defGodown = this.godowns.find(g => g.IsDefault)?.GodownName || 'Main Godown';
    const next: ErpLineItem = {
      ProductID: '', ExpenseAccountID: '', IncomeAccountID: '', Description: '', HSNSAC: '',
      UnitID: '', Cases: 0, Qty: 1, FreeQty: 0, Rate: 0, MRP: 0, GodownName: defGodown,
      BatchNo: '', MfgDate: '', ExpiryDate: '',
      DiscPer: 'Pct', DiscRate: 0, SpecialDiscount: 0,
      TaxPercent: 18, SGSTPercent: this.isLocal ? 9 : 0, CGSTPercent: this.isLocal ? 9 : 0, IGSTPercent: this.isLocal ? 0 : 18,
      RebateAmount: 0, CessPercent: 0
    };
    this.items.push(next);
    this.selectedIndex = this.items.length - 1;
    this.itemsChange.emit(this.items);
  }

  removeItem(i: number): void {
    if (this.items.length <= 1) return;
    this.items.splice(i, 1);
    this.selectedIndex = Math.max(0, Math.min(this.selectedIndex, this.items.length - 1));
    this.itemsChange.emit(this.items);
  }

  addCharge(): void {
    this.charges.push({
      ChargeName: 'Freight On ' + this.mainAmtLabel,
      TaxableAmount: 0,
      SGSTPercent: this.isLocal ? 2.5 : 0,
      CGSTPercent: this.isLocal ? 2.5 : 0,
      IGSTPercent: this.isLocal ? 0 : 5
    });
    this.chargesChange.emit(this.charges);
  }

  removeCharge(i: number): void {
    this.charges.splice(i, 1);
    this.chargesChange.emit(this.charges);
  }

  productName(it: ErpLineItem): string {
    if (this.isNonTrading) {
      const aid = this.side === 'purchase' ? it.ExpenseAccountID : it.IncomeAccountID;
      const a = this.accounts.find(x => x.AccountID == aid);
      return it.Description || (a ? a.AccountName : '(Select Ledger)');
    }
    const p = this.products.find(x => x.ProductID == it.ProductID);
    return p ? p.ProductName : '(Select Product)';
  }

  // ---- Calculations ----
  r2(n: number): number { return Number((Number(n) || 0).toFixed(2)); }

  lineGross(it: ErpLineItem): number { return this.r2(Number(it.Qty || 0) * Number(it.Rate || 0)); }

  lineDiscount(it: ErpLineItem): number {
    const gross = this.lineGross(it);
    const dr = Number(it.DiscRate || 0);
    if (it.DiscPer === 'UOM') return this.r2(Number(it.Qty || 0) * dr);
    if (it.DiscPer === 'Amt') return this.r2(dr);
    return this.r2(gross * dr / 100);
  }

  lineTaxable(it: ErpLineItem): number {
    return Math.max(0, this.r2(this.lineGross(it) - this.lineDiscount(it) - Number(it.SpecialDiscount || 0)));
  }

  lineSGST(it: ErpLineItem): number { return this.isLocal ? this.r2(this.lineTaxable(it) * Number(it.SGSTPercent || 0) / 100) : 0; }
  lineCGST(it: ErpLineItem): number { return this.isLocal ? this.r2(this.lineTaxable(it) * Number(it.CGSTPercent || 0) / 100) : 0; }
  lineIGST(it: ErpLineItem): number { return !this.isLocal ? this.r2(this.lineTaxable(it) * Number(it.IGSTPercent || 0) / 100) : 0; }
  lineCess(it: ErpLineItem): number { return this.r2(this.lineTaxable(it) * Number(it.CessPercent || 0) / 100); }
  lineNet(it: ErpLineItem): number {
    return this.r2(this.lineTaxable(it) + this.lineSGST(it) + this.lineCGST(it) + this.lineIGST(it) + this.lineCess(it) - Number(it.RebateAmount || 0));
  }

  chargeSGST(c: ErpChargeRow): number { return this.isLocal ? this.r2(Number(c.TaxableAmount || 0) * Number(c.SGSTPercent || 0) / 100) : 0; }
  chargeCGST(c: ErpChargeRow): number { return this.isLocal ? this.r2(Number(c.TaxableAmount || 0) * Number(c.CGSTPercent || 0) / 100) : 0; }
  chargeIGST(c: ErpChargeRow): number { return !this.isLocal ? this.r2(Number(c.TaxableAmount || 0) * Number(c.IGSTPercent || 0) / 100) : 0; }
  chargeTotal(c: ErpChargeRow): number { return this.r2(Number(c.TaxableAmount || 0) + this.chargeSGST(c) + this.chargeCGST(c) + this.chargeIGST(c)); }

  get totalCases(): number { return this.r2(this.items.reduce((s, it) => s + Number(it.Cases || 0), 0)); }
  get totalQty(): number { return this.r2(this.items.reduce((s, it) => s + Number(it.Qty || 0), 0)); }
  get totalFreeQty(): number { return this.r2(this.items.reduce((s, it) => s + Number(it.FreeQty || 0), 0)); }
  get totalGross(): number { return this.r2(this.items.reduce((s, it) => s + this.lineGross(it), 0)); }
  get totalDiscount(): number { return this.r2(this.items.reduce((s, it) => s + this.lineDiscount(it), 0)); }
  get totalSpecialDisc(): number { return this.r2(this.items.reduce((s, it) => s + Number(it.SpecialDiscount || 0), 0)); }
  get subTotal(): number { return this.r2(this.items.reduce((s, it) => s + this.lineTaxable(it), 0)); }
  get otherTaxable(): number { return this.r2(this.charges.reduce((s, c) => s + Number(c.TaxableAmount || 0), 0)); }
  get totalSGST(): number { return this.r2(this.items.reduce((s, it) => s + this.lineSGST(it), 0) + this.charges.reduce((s, c) => s + this.chargeSGST(c), 0)); }
  get totalCGST(): number { return this.r2(this.items.reduce((s, it) => s + this.lineCGST(it), 0) + this.charges.reduce((s, c) => s + this.chargeCGST(c), 0)); }
  get totalIGST(): number { return this.r2(this.items.reduce((s, it) => s + this.lineIGST(it), 0) + this.charges.reduce((s, c) => s + this.chargeIGST(c), 0)); }
  get totalTax(): number { return this.r2(this.totalSGST + this.totalCGST + this.totalIGST); }
  get totalCess(): number { return this.r2(this.items.reduce((s, it) => s + this.lineCess(it), 0)); }
  get totalRebate(): number { return this.r2(this.items.reduce((s, it) => s + Number(it.RebateAmount || 0), 0)); }
  get totalItemNet(): number { return this.r2(this.items.reduce((s, it) => s + this.lineNet(it), 0)); }
  get chargeTotalSGST(): number { return this.r2(this.charges.reduce((s, c) => s + this.chargeSGST(c), 0)); }
  get chargeTotalCGST(): number { return this.r2(this.charges.reduce((s, c) => s + this.chargeCGST(c), 0)); }
  get chargeTotalIGST(): number { return this.r2(this.charges.reduce((s, c) => s + this.chargeIGST(c), 0)); }
  get totalChargesGross(): number { return this.r2(this.charges.reduce((s, c) => s + this.chargeTotal(c), 0)); }
  get tdsAmount(): number { return this.r2(Number(this.header.TDSApplicable || 0) * Number(this.header.TDSPercent || 0) / 100); }

  get rawNet(): number {
    return this.r2(
      this.subTotal + this.otherTaxable + this.totalTax + this.totalCess - this.totalRebate
      + Number(this.header.PFCharges || 0) + Number(this.header.FreightCharges || 0) + Number(this.header.TCSAmount || 0)
    );
  }
  get autoRoundOff(): number { return this.r2(Math.round(this.rawNet) - this.rawNet); }
  get netBillAmount(): number { return this.r2(this.rawNet + this.autoRoundOff); }

  get postingRows(): { account: string; debit: number; credit: number }[] {
    const partyAcc = this.accounts.find(a => a.AccountID == this.header.PartyAccountID);
    const partyName = partyAcc ? partyAcc.AccountName : `${this.partyLabel} Account`;
    const isReturn = this.docKind === 'return';
    const isDebitParty = (this.side === 'sales' && !isReturn) || (this.side === 'purchase' && isReturn);
    const isRCM = String(this.header?.RCM || 'NO').toUpperCase() === 'YES';
    const rows: { account: string; debit: number; credit: number }[] = [];

    // 1. Main Account(s) — Taxable SubTotal
    if (this.isNonTrading) {
      for (const it of this.items) {
        const aid = this.side === 'purchase' ? it.ExpenseAccountID : it.IncomeAccountID;
        const taxable = this.lineTaxable(it);
        if (taxable <= 0) continue;
        const label = this.configAccountName(aid, this.resolveTradingLabel());
        rows.push({ account: label, debit: isDebitParty ? 0 : taxable, credit: isDebitParty ? taxable : 0 });
      }
    } else if (this.subTotal > 0) {
      rows.push({ account: this.resolveTradingLabel(), debit: isDebitParty ? 0 : this.subTotal, credit: isDebitParty ? this.subTotal : 0 });
    }

    // 2. Rebate (opposite side of main)
    if (this.totalRebate > 0) {
      const rebLabel = this.configAccountName(
        this.side === 'purchase' ? this.sysConfig.PurRebateAccountID : this.sysConfig.SalRebateAccountID,
        this.side === 'purchase' ? 'Rebate On Purchase' : 'Rebate On Sales'
      );
      rows.push({ account: rebLabel, debit: isDebitParty ? this.totalRebate : 0, credit: isDebitParty ? 0 : this.totalRebate });
    }

    // 3. Other Taxable Charges
    for (const c of this.charges) {
      const amt = this.r2(Number(c.TaxableAmount || 0));
      if (amt <= 0) continue;
      rows.push({ account: c.ChargeName || 'Other Taxable Charges', debit: isDebitParty ? 0 : amt, credit: isDebitParty ? amt : 0 });
    }

    // 4. GST Tax Accounts from SystemConfig
    const sgstLabel = this.configAccountName(isRCM ? this.sysConfig.SGSTRCMAccountID : this.sysConfig.SGSTAccountID, isRCM ? 'SGST RCM' : 'S G S T');
    const cgstLabel = this.configAccountName(isRCM ? this.sysConfig.CGSTRCMAccountID : this.sysConfig.CGSTAccountID, isRCM ? 'CGST RCM' : 'C G S T');
    const igstLabel = this.configAccountName(isRCM ? this.sysConfig.IGSTRCMAccountID : this.sysConfig.IGSTAccountID, isRCM ? 'IGST RCM' : 'I G S T');
    const cessLabel = this.configAccountName(this.sysConfig.CessAccountID, 'GST Cess');

    if (this.totalSGST > 0) rows.push({ account: sgstLabel, debit: isDebitParty ? 0 : this.totalSGST, credit: isDebitParty ? this.totalSGST : 0 });
    if (this.totalCGST > 0) rows.push({ account: cgstLabel, debit: isDebitParty ? 0 : this.totalCGST, credit: isDebitParty ? this.totalCGST : 0 });
    if (this.totalIGST > 0) rows.push({ account: igstLabel, debit: isDebitParty ? 0 : this.totalIGST, credit: isDebitParty ? this.totalIGST : 0 });
    if (this.totalCess > 0) rows.push({ account: cessLabel, debit: isDebitParty ? 0 : this.totalCess, credit: isDebitParty ? this.totalCess : 0 });

    // 5. P&F, Freight, TCS from SystemConfig
    const pf = this.r2(Number(this.header.PFCharges || 0));
    const freight = this.r2(Number(this.header.FreightCharges || 0));
    const tcs = this.r2(Number(this.header.TCSAmount || 0));
    if (pf > 0) {
      const pfLabel = this.configAccountName(this.side === 'purchase' ? this.sysConfig.PurPFAccountID : this.sysConfig.SalPFAccountID, 'P & F Charges');
      rows.push({ account: pfLabel, debit: isDebitParty ? 0 : pf, credit: isDebitParty ? pf : 0 });
    }
    if (freight > 0) {
      const frLabel = this.configAccountName(this.side === 'purchase' ? this.sysConfig.PurFreightAccountID : this.sysConfig.SalFreightAccountID, 'Freight Charges');
      rows.push({ account: frLabel, debit: isDebitParty ? 0 : freight, credit: isDebitParty ? freight : 0 });
    }
    if (tcs > 0) {
      const tcsLabel = this.configAccountName(this.side === 'purchase' ? this.sysConfig.PurTCSReceivableAccountID : this.sysConfig.SalTCSPayableAccountID, 'TCS');
      rows.push({ account: tcsLabel, debit: isDebitParty ? 0 : tcs, credit: isDebitParty ? tcs : 0 });
    }

    // 6. Round Off
    if (this.autoRoundOff !== 0) {
      const ro = this.autoRoundOff;
      const roLabel = this.configAccountName(this.sysConfig.RoundOffAccountID, 'Round Off');
      if (isDebitParty) rows.push({ account: roLabel, debit: ro < 0 ? Math.abs(ro) : 0, credit: ro > 0 ? ro : 0 });
      else rows.push({ account: roLabel, debit: ro > 0 ? ro : 0, credit: ro < 0 ? Math.abs(ro) : 0 });
    }

    // 7. Party Account (+ TDS Payable split on Purchase)
    const tds = this.tdsAmount;
    const applyTds = this.side === 'purchase' && !isReturn && tds > 0 && tds < this.netBillAmount;
    if (applyTds) {
      const tdsLabel = this.configAccountName(this.sysConfig.PurTDSPayableAccountID, 'TDS Payable');
      rows.unshift({ account: tdsLabel, debit: 0, credit: tds });
      rows.unshift({ account: partyName, debit: 0, credit: this.r2(this.netBillAmount - tds) });
    } else if (isDebitParty) {
      rows.unshift({ account: partyName, debit: this.netBillAmount, credit: 0 });
    } else {
      rows.unshift({ account: partyName, debit: 0, credit: this.netBillAmount });
    }

    return rows;
  }
  get postingTotalDebit(): number { return this.r2(this.postingRows.reduce((s, r) => s + r.debit, 0)); }
  get postingTotalCredit(): number { return this.r2(this.postingRows.reduce((s, r) => s + r.credit, 0)); }

  onSave(): void {
    this.header.RoundOff = this.autoRoundOff;
    this.saveClick.emit();
  }
}
