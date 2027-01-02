import { ErpLineItem, ErpChargeRow } from './erp-trade-form.component';

export function emptyErpHeader(extra: any = {}): any {
  const today = new Date().toISOString().slice(0, 10);
  return {
    DocNo: '',
    DocDate: today,
    BillNo: '',
    BillDate: today,
    PartyAccountID: '',
    CreditDays: 0,
    DueDate: today,
    Transporter: '',
    Location: '',
    GSTNo: '',
    DeliveryAt: '',
    TaxType: 'GST',
    GSTRegType: 'Regular',
    PartyType: 'Local',
    RCM: 'NO',
    WithTOD: false,
    DCNo: '',
    PaymentMode: 'Credit',
    RefOrderID: null,
    RefOrderNo: '',
    RefSecondID: null,
    RefSecondNo: '',
    PFCharges: 0,
    FreightCharges: 0,
    TCSAmount: 0,
    TDSApplicable: 0,
    TDSPercent: 0,
    RoundOff: 0,
    Remarks: '',
    Status: '',
    DepartmentID: null,
    ProductGroupID: null,
    ...extra
  };
}

export function emptyErpLine(godown = 'Main Godown'): ErpLineItem {
  return {
    ProductID: '', ExpenseAccountID: '', IncomeAccountID: '', Description: '', HSNSAC: '',
    UnitID: '', Cases: 0, Qty: 1, FreeQty: 0, Rate: 0, MRP: 0, GodownName: godown,
    BatchNo: '', MfgDate: '', ExpiryDate: '',
    DiscPer: 'Pct', DiscRate: 0, SpecialDiscount: 0,
    TaxPercent: 18, SGSTPercent: 9, CGSTPercent: 9, IGSTPercent: 0,
    RebateAmount: 0, CessPercent: 0
  };
}

export function mapHeaderFromApi(d: any, docNoKey: string, dateKey: string, partyKey: string): any {
  return {
    DocNo: d[docNoKey] || '',
    DocDate: d[dateKey] ? String(d[dateKey]).slice(0, 10) : '',
    BillNo: d.BillNo || d.SupplierBillNo || d.ChallanNo || '',
    BillDate: (d.BillDate || d.SupplierBillDate || d.ChallanDate) ? String(d.BillDate || d.SupplierBillDate || d.ChallanDate).slice(0, 10) : '',
    PartyAccountID: d[partyKey] || '',
    CreditDays: Number(d.CreditDays || 0),
    DueDate: d.DueDate ? String(d.DueDate).slice(0, 10) : '',
    Transporter: d.Transporter || d.TransporterName || '',
    Location: d.Location || '',
    GSTNo: d.GSTNo || '',
    DeliveryAt: d.DeliveryAt || '',
    TaxType: d.TaxType || 'GST',
    GSTRegType: d.GSTRegType || 'Regular',
    PartyType: d.PartyType || 'Local',
    RCM: d.RCM || 'NO',
    WithTOD: Boolean(d.WithTOD),
    DCNo: d.DCNo || d.VehicleNo || '',
    PaymentMode: d.PaymentMode || 'Credit',
    RefOrderID: d.RefPOID || d.RefSOID || null,
    RefOrderNo: d.RefPONo || d.RefSONo || (d.RefType === 'PO' || d.RefType === 'SO' ? (d.RefNo || '') : ''),
    RefSecondID: d.SourcePurchaseID || d.SourceSaleID || (d.RefType === 'Inward' || d.RefType === 'Challan' ? d.RefID : null),
    RefSecondNo: d.SourceInvoiceNo || (d.RefType === 'Inward' || d.RefType === 'Challan' ? (d.RefNo || '') : ''),
    PFCharges: Number(d.PFCharges || 0),
    FreightCharges: Number(d.FreightCharges || 0),
    TCSAmount: Number(d.TCSAmount || 0),
    TDSApplicable: Number(d.TDSApplicable || 0),
    TDSPercent: Number(d.TDSPercent || 0),
    RoundOff: Number(d.RoundOff || 0),
    Category: d.Category || 'Service',
    Reason: d.Reason || 'Damaged / Defective',
    Remarks: d.Remarks || '',
    Status: d.Status || '',
    EInvoiceStatus: d.EInvoiceStatus || 'Pending',
    EInvoiceIRN: d.EInvoiceIRN || '',
    EInvoiceAckNo: d.EInvoiceAckNo || '',
    EInvoiceAckDate: d.EInvoiceAckDate || '',
    EInvoiceCancelDate: d.EInvoiceCancelDate || '',
    EWayBillNo: d.EWayBillNo || '',
    EWayValidUpto: d.EWayValidUpto || '',
    DepartmentID: d.DepartmentID ? Number(d.DepartmentID) : null,
    ProductGroupID: d.ProductGroupID ? Number(d.ProductGroupID) : null,
    _loadedFromApi: true
  };
}

export function mapLineFromApi(it: any, qtyKey = 'Quantity'): ErpLineItem {
  const taxPct = Number(it.TaxPercent || (Number(it.SGSTPercent || 0) + Number(it.CGSTPercent || 0) + Number(it.IGSTPercent || 0)) || 0);
  return {
    ProductID: it.ProductID || '',
    ExpenseAccountID: it.ExpenseAccountID || '',
    IncomeAccountID: it.IncomeAccountID || '',
    Description: it.Description || '',
    HSNSAC: it.HSNSAC || '',
    UnitID: it.UnitID || '',
    SourcePOID: it.SourcePOID || null,
    SourcePOItemID: it.SourcePOItemID || null,
    SourceInwardID: it.SourceInwardID || null,
    SourceInwardItemID: it.SourceInwardItemID || null,
    SourceSOID: it.SourceSOID || null,
    SourceSOItemID: it.SourceSOItemID || null,
    SourceChallanID: it.SourceChallanID || null,
    SourceChallanItemID: it.SourceChallanItemID || null,
    SourceInvoiceItemID: it.SourceInvoiceItemID || null,
    SourceSaleItemID: it.SourceSaleItemID || null,
    Cases: Number(it.Cases || 0),
    Qty: Number(it[qtyKey] ?? it.Quantity ?? it.OrderedQty ?? it.ReceivedQty ?? it.DeliveredQty ?? it.ReturnQty ?? 1),
    FreeQty: Number(it.FreeQty || 0),
    Rate: Number(it.Rate || 0),
    MRP: Number(it.MRP || 0),
    GodownName: it.GodownName || 'Main Godown',
    BatchNo: it.BatchNo || '',
    MfgDate: it.MfgDate ? String(it.MfgDate).slice(0, 10) : '',
    ExpiryDate: it.ExpiryDate ? String(it.ExpiryDate).slice(0, 10) : '',
    DiscPer: (it.DiscPer || 'Pct') as any,
    DiscRate: Number(it.DiscRate ?? it.DiscountPercent ?? 0),
    SpecialDiscount: Number(it.SpecialDiscount || 0),
    TaxPercent: taxPct,
    SGSTPercent: Number(it.SGSTPercent || (taxPct / 2)),
    CGSTPercent: Number(it.CGSTPercent || (taxPct / 2)),
    IGSTPercent: Number(it.IGSTPercent || 0),
    RebateAmount: Number(it.RebateAmount || 0),
    CessPercent: Number(it.CessPercent || 0)
  };
}

export function mapChargesFromApi(list: any[]): ErpChargeRow[] {
  return (list || []).map(c => ({
    ChargeName: c.ChargeName || '',
    TaxableAmount: Number(c.TaxableAmount || 0),
    SGSTPercent: Number(c.SGSTPercent || 0),
    CGSTPercent: Number(c.CGSTPercent || 0),
    IGSTPercent: Number(c.IGSTPercent || 0)
  }));
}

export function buildErpPayload(header: any, items: ErpLineItem[], charges: ErpChargeRow[], docNoKey: string, dateKey: string, partyKey: string, qtyKey: string): any {
  const payload: any = {
    [docNoKey]: header.DocNo,
    [dateKey]: header.DocDate,
    [partyKey]: header.PartyAccountID,
    BillNo: header.BillNo,
    BillDate: header.BillDate,
    SupplierBillNo: header.BillNo,
    SupplierBillDate: header.BillDate,
    CreditDays: header.CreditDays,
    DueDate: header.DueDate || null,
    Transporter: header.Transporter,
    TransporterName: header.Transporter,
    Location: header.Location,
    GSTNo: header.GSTNo,
    DeliveryAt: header.DeliveryAt,
    TaxType: header.TaxType,
    GSTRegType: header.GSTRegType,
    PartyType: header.PartyType,
    RCM: header.RCM,
    WithTOD: header.WithTOD,
    DCNo: header.DCNo,
    PaymentMode: header.PaymentMode,
    PFCharges: header.PFCharges,
    FreightCharges: header.FreightCharges,
    TCSAmount: header.TCSAmount,
    TDSApplicable: header.TDSApplicable,
    TDSPercent: header.TDSPercent,
    RoundOff: header.RoundOff,
    Category: header.Category,
    Reason: header.Reason,
    Remarks: header.Remarks,
    DepartmentID: header.DepartmentID ? Number(header.DepartmentID) : null,
    ProductGroupID: header.ProductGroupID ? Number(header.ProductGroupID) : null,
    charges,
    items: items.map(it => ({
      ...it,
      [qtyKey]: it.Qty,
      Quantity: it.Qty,
      FreeQty: Math.max(0, Number(it.FreeQty || 0)),
      DiscountPercent: it.DiscPer === 'Pct' ? it.DiscRate : 0
    }))
  };
  return payload;
}
