const express = require('express');
const crypto = require('crypto');
const { getPool, toBool } = require('../config/database');
const SecurityModel = require('../models/SecurityModel');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');

const configRouter = express.Router();
const gstRouter = express.Router();

const CONFIG_FIELDS = [
    'SGSTAccountID','CGSTAccountID','IGSTAccountID','SGSTRCMAccountID','CGSTRCMAccountID','IGSTRCMAccountID',
    'GSTInputRCMAccountID','CessAccountID','ITCNotEligibleAccountID','RoundOffAccountID','RoundOffAuto','RoundOffMidPoint',
    'DepreciationAccountID','StockTransferAccountID','ClosingStockType','ClosingStockAuto','DefaultSACCode','DefaultGSTPercent',
    'EnableGodownWise','ShowStockOnOutward','EnableBatchExpiry','EnableCostCenter',
    'PurDebitNoteAccountID','PurRebateAccountID','PurPFAccountID','PurFreightAccountID',
    'PurTCSReceivableAccountID','PurTDSPayableAccountID','PurTDSLimit','PurTDSRate',
    'SalDebitNoteAccountID','SalRebateAccountID','SalPFAccountID','SalFreightAccountID',
    'SalTCSPayableAccountID','SalTCSCriteria','SalTCSLimit','SalTCSWithPAN','SalTCSWithoutPAN',
    'RateInDC','SalesRateNegotiable','MaxRatePercent','BillDeptWise','BillGroupWise',
    'BillClientWiseDept','BillBookWise','BillCashCredit','SalesRateInclGST'
];

// =========================================================================
// 1. GST & ACCOUNTING CONFIGURATION
// =========================================================================
configRouter.get('/system', async (req, res) => {
    try {
        const r = await getPool().query(`SELECT * FROM "SystemConfig" WHERE "ConfigID" = 1`);
        res.json({ success: true, data: r.rows[0] || {} });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

configRouter.put('/system', async (req, res) => {
    try {
        const body = req.body || {};
        const sets = [];
        const params = [];
        const intNullCols = new Set(CONFIG_FIELDS.filter(c => c.endsWith('AccountID')));
        const boolCols = new Set(['RoundOffAuto','ClosingStockAuto','EnableGodownWise','ShowStockOnOutward','EnableBatchExpiry','EnableCostCenter','RateInDC','SalesRateNegotiable','BillDeptWise','BillGroupWise','BillClientWiseDept','BillBookWise','BillCashCredit','SalesRateInclGST']);
        const numCols = new Set(['RoundOffMidPoint','DefaultGSTPercent','PurTDSLimit','PurTDSRate','SalTCSLimit','SalTCSWithPAN','SalTCSWithoutPAN','MaxRatePercent']);

        for (const f of CONFIG_FIELDS) {
            if (!(f in body)) continue;
            let val = body[f];
            if (intNullCols.has(f)) val = val ? Number(val) : null;
            else if (boolCols.has(f)) val = toBool(val, false);
            else if (numCols.has(f)) val = Number(val || 0);
            params.push(val);
            sets.push(`"${f}" = $${params.length}`);
        }
        const scope = resolveScope(body);
        if (scope.FirmID) { params.push(scope.FirmID); sets.push(`"FirmID" = $${params.length}`); }
        if (scope.BranchID) { params.push(scope.BranchID); sets.push(`"BranchID" = $${params.length}`); }
        if (scope.FinancialYearID) { params.push(scope.FinancialYearID); sets.push(`"FinancialYearID" = $${params.length}`); }
        sets.push(`"ModifiedDate" = NOW()`);
        const r = await getPool().query(`UPDATE "SystemConfig" SET ${sets.join(', ')} WHERE "ConfigID" = 1 RETURNING *`, params);
        res.json({ success: true, data: r.rows[0], message: 'GST & Accounting Configuration updated!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

// =========================================================================
// 2. APPLICATION SETTINGS (Key-Value Parameters)
// =========================================================================
configRouter.get('/app-settings', async (req, res) => {
    try {
        const r = await getPool().query(`SELECT * FROM "AppSettings" ORDER BY "SortOrder", "SettingID"`);
        res.json({ success: true, data: r.rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

configRouter.put('/app-settings', async (req, res) => {
    const client = await getPool().connect();
    try {
        const settings = Array.isArray(req.body?.settings) ? req.body.settings : [];
        const scope = resolveScope(req.body || {});
        await client.query('BEGIN');
        for (const s of settings) {
            if (!s.ParamKey) continue;
            await client.query(`
                UPDATE "AppSettings"
                SET "ParamValue" = $2,
                    "FirmID" = COALESCE($3, "FirmID"),
                    "BranchID" = COALESCE($4, "BranchID"),
                    "FinancialYearID" = COALESCE($5, "FinancialYearID"),
                    "ModifiedDate" = NOW()
                WHERE "ParamKey" = $1
            `, [s.ParamKey, String(s.ParamValue ?? ''), scope.FirmID, scope.BranchID, scope.FinancialYearID]);
        }
        await client.query('COMMIT');
        const r = await getPool().query(`SELECT * FROM "AppSettings" ORDER BY "SortOrder", "SettingID"`);
        res.json({ success: true, data: r.rows, message: 'Application settings updated!' });
    } catch (err) {
        await client.query('ROLLBACK');
        res.status(400).json({ success: false, message: err.message });
    } finally { client.release(); }
});

// =========================================================================
// 3. VOUCHER PRINT SETTINGS
// =========================================================================
configRouter.get('/print-settings', async (req, res) => {
    try {
        const r = await getPool().query(`SELECT * FROM "VoucherPrintSettings" ORDER BY "PrintID"`);
        res.json({ success: true, data: r.rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

configRouter.post('/print-settings', async (req, res) => {
    try {
        const b = req.body || {};
        const scope = resolveScope(b);
        const r = await getPool().query(`
            INSERT INTO "VoucherPrintSettings" (
                "VoucherType", "BillType", "AccountGroup", "CashCredit", "TaxType",
                "TemplateName", "PrinterName", "PaperSize", "IsLandscape", "PromptPrint", "ShowPreview", "Copies",
                "FirmID", "BranchID", "FinancialYearID"
            ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15) RETURNING *
        `, [
            b.VoucherType || 'Sales Invoice', b.BillType || 'Not Applicable', b.AccountGroup || 'Not Applicable',
            b.CashCredit || 'All', b.TaxType || 'GST', b.TemplateName || 'Standard GST Tax Invoice',
            b.PrinterName || 'Microsoft Print to PDF', b.PaperSize || 'A4',
            toBool(b.IsLandscape, false), toBool(b.PromptPrint, false), toBool(b.ShowPreview, true), Number(b.Copies || 1),
            scope.FirmID, scope.BranchID, scope.FinancialYearID
        ]);
        res.status(201).json({ success: true, data: r.rows[0], message: 'Print profile added!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

configRouter.put('/print-settings', async (req, res) => {
    const client = await getPool().connect();
    try {
        const rows = Array.isArray(req.body?.rows) ? req.body.rows : [];
        const scope = resolveScope(req.body || {});
        await client.query('BEGIN');
        for (const b of rows) {
            if (!b.PrintID) continue;
            await client.query(`
                UPDATE "VoucherPrintSettings" SET
                    "VoucherType" = $2, "BillType" = $3, "AccountGroup" = $4, "CashCredit" = $5,
                    "TaxType" = $6, "TemplateName" = $7, "PrinterName" = $8, "PaperSize" = $9,
                    "IsLandscape" = $10, "PromptPrint" = $11, "ShowPreview" = $12, "Copies" = $13,
                    "FirmID" = COALESCE($14, "FirmID"), "BranchID" = COALESCE($15, "BranchID"), "FinancialYearID" = COALESCE($16, "FinancialYearID"),
                    "ModifiedDate" = NOW()
                WHERE "PrintID" = $1
            `, [
                Number(b.PrintID), b.VoucherType, b.BillType, b.AccountGroup, b.CashCredit,
                b.TaxType, b.TemplateName, b.PrinterName, b.PaperSize,
                toBool(b.IsLandscape, false), toBool(b.PromptPrint, false), toBool(b.ShowPreview, true), Number(b.Copies || 1),
                scope.FirmID, scope.BranchID, scope.FinancialYearID
            ]);
        }
        await client.query('COMMIT');
        const r = await getPool().query(`SELECT * FROM "VoucherPrintSettings" ORDER BY "PrintID"`);
        res.json({ success: true, data: r.rows, message: 'Voucher print profiles saved!' });
    } catch (err) {
        await client.query('ROLLBACK');
        res.status(400).json({ success: false, message: err.message });
    } finally { client.release(); }
});

configRouter.delete('/print-settings/:id', async (req, res) => {
    try {
        await getPool().query(`DELETE FROM "VoucherPrintSettings" WHERE "PrintID" = $1`, [req.params.id]);
        res.json({ success: true, message: 'Print profile deleted' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

// =========================================================================
// 4. GST E-INVOICE (NIC v1.1 JSON + IRN) & E-WAY BILL (Rule 138)
// =========================================================================
async function buildNICPayload(saleId) {
    const pool = getPool();
    const sRes = await pool.query(`
        SELECT s.*, ai."AccountName" AS "BuyerName", ai."GSTIN" AS "BuyerGSTIN",
               ai."Address" AS "BuyerAddress", ai."City" AS "BuyerCity", ai."Pincode" AS "BuyerPin", ai."State" AS "BuyerState"
        FROM "SalesInvoices" s
        INNER JOIN "AccountInfo" ai ON s."CustomerAccountID" = ai."AccountID"
        WHERE s."SaleID" = $1
    `, [saleId]);
    if (!sRes.rows.length) return null;
    const inv = sRes.rows[0];
    const itemsRes = await pool.query(`
        SELECT i.*, p."ProductCode", p."ProductName", u."UnitCode"
        FROM "SalesInvoiceItems" i
        INNER JOIN "Products" p ON i."ProductID" = p."ProductID"
        LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
        WHERE i."SaleID" = $1 ORDER BY i."LineNo"
    `, [saleId]);
    const firmRes = await pool.query(`SELECT * FROM "Firms" ORDER BY "FirmID" LIMIT 1`);
    const firm = firmRes.rows[0] || {};

    return {
        Version: '1.1',
        TranDtls: { TaxSch: 'GST', SupTyp: 'B2B', RegRev: inv.RCM === 'YES' ? 'Y' : 'N', IgstOnIntra: 'N' },
        DocDtls: { Typ: 'INV', No: inv.InvoiceNo, Dt: String(inv.InvoiceDate || '').slice(0, 10) },
        SellerDtls: {
            Gstin: firm.GSTIN || '27AAAAA0000A1Z5',
            LglNm: firm.LegalName || firm.TradeName || 'BizNex ERP Trading Pvt Ltd',
            Addr1: firm.Address1 || 'Head Office',
            Loc: firm.Place || 'Pune',
            Pin: Number(firm.Pincode || 411001),
            Stcd: '27'
        },
        BuyerDtls: {
            Gstin: inv.GSTNo || inv.BuyerGSTIN || 'URP',
            LglNm: inv.BuyerName,
            Pos: '27',
            Addr1: inv.DeliveryAt || inv.BuyerAddress || 'Local',
            Loc: inv.Location || inv.BuyerCity || 'Pune',
            Pin: Number(inv.BuyerPin || 411001),
            Stcd: inv.PartyType === 'Interstate' ? '29' : '27'
        },
        ItemList: itemsRes.rows.map((it, idx) => ({
            SlNo: String(idx + 1),
            PrdDesc: it.ProductName,
            IsServc: 'N',
            HsnCd: it.HSNCode || '3808',
            Qty: Number(it.Quantity),
            Unit: it.UnitCode || 'NOS',
            UnitPrice: Number(it.Rate),
            TotAmt: Number((Number(it.Quantity) * Number(it.Rate)).toFixed(2)),
            Discount: Number(it.DiscountAmount || 0),
            AssAmt: Number((Number(it.Quantity) * Number(it.Rate) - Number(it.DiscountAmount || 0) - Number(it.SpecialDiscount || 0)).toFixed(2)),
            GstRt: Number(it.TaxPercent || 0),
            SgstAmt: Number(it.SGSTAmount || 0),
            CgstAmt: Number(it.CGSTAmount || 0),
            IgstAmt: Number(it.IGSTAmount || 0),
            CesAmt: Number(it.CessAmount || 0),
            TotItemVal: Number(it.LineTotal || 0)
        })),
        ValDtls: {
            AssVal: Number(inv.SubTotal || 0),
            CgstVal: Number(inv.CGSTAmount || 0),
            SgstVal: Number(inv.SGSTAmount || 0),
            IgstVal: Number(inv.IGSTAmount || 0),
            CesVal: Number(inv.CessAmount || 0),
            OthChrg: Number(inv.OtherTaxableAmount || 0) + Number(inv.PFCharges || 0) + Number(inv.FreightCharges || 0),
            RndOffAmt: Number(inv.RoundOff || 0),
            TotInvVal: Number(inv.NetAmount || 0)
        }
    };
}

gstRouter.get('/overview', async (req, res) => {
    try {
        const pool = getPool();
        const invParams = [];
        const invConds = buildScopeConditions('s', invParams);
        const invWhere = invConds.length ? `WHERE ${invConds.join(' AND ')}` : '';
        const invs = await pool.query(`
            SELECT s."SaleID", s."InvoiceNo", s."InvoiceDate", ai."AccountName" AS "CustomerName",
                   s."GSTNo", s."NetAmount", s."PartyType",
                   COALESCE(s."EInvoiceStatus", 'Pending') AS "EInvoiceStatus",
                   s."EInvoiceIRN", s."EInvoiceAckNo", s."EInvoiceAckDate", s."EInvoiceCancelDate",
                   s."EWayBillNo", s."EWayValidUpto"
            FROM "SalesInvoices" s
            INNER JOIN "AccountInfo" ai ON s."CustomerAccountID" = ai."AccountID"
            ${invWhere}
            ORDER BY s."InvoiceDate" DESC, s."SaleID" DESC
        `, invParams);
        const ewParams = [];
        const ewConds = buildScopeConditions('', ewParams);
        const ewWhere = ewConds.length ? `WHERE ${ewConds.join(' AND ')}` : '';
        const eways = await pool.query(`SELECT * FROM "EWayBills" ${ewWhere} ORDER BY "ModifiedDate" DESC`, ewParams);
        res.json({ success: true, data: { invoices: invs.rows, ewayBills: eways.rows } });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

gstRouter.get('/einvoice/:saleId/json', async (req, res) => {
    try {
        const payload = await buildNICPayload(req.params.saleId);
        if (!payload) return res.status(404).json({ success: false, message: 'Sales invoice not found' });
        res.setHeader('Content-Disposition', `attachment; filename="EInvoice-${payload.DocDtls.No}.json"`);
        res.json(payload);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

gstRouter.post('/einvoice/:saleId/generate', async (req, res) => {
    try {
        const saleId = Number(req.params.saleId);
        const payload = await buildNICPayload(saleId);
        if (!payload) return res.status(404).json({ success: false, message: 'Sales invoice not found' });

        // Deterministic NIC-compatible 64-char SHA-256 IRN + 15-digit AckNo (Sandbox / Offline Mode)
        const irn = crypto.createHash('sha256')
            .update(`${payload.SellerDtls.Gstin}|${payload.DocDtls.Typ}|${payload.DocDtls.No}|${payload.DocDtls.Dt}|${Date.now()}`)
            .digest('hex');
        const ackNo = String(112400000000000 + Math.floor(Math.random() * 899999999999));
        const ackDate = new Date();

        const up = await getPool().query(`
            UPDATE "SalesInvoices"
            SET "EInvoiceStatus" = 'Generated',
                "EInvoiceIRN" = $2,
                "EInvoiceAckNo" = $3,
                "EInvoiceAckDate" = $4,
                "EInvoiceCancelDate" = NULL,
                "EInvoiceCancelReason" = NULL,
                "ModifiedDate" = NOW()
            WHERE "SaleID" = $1
            RETURNING "SaleID", "InvoiceNo", "EInvoiceStatus", "EInvoiceIRN", "EInvoiceAckNo", "EInvoiceAckDate"
        `, [saleId, irn, ackNo, ackDate.toISOString()]);

        await SecurityModel.logAudit({
            username: 'Admin', action: 'EINVOICE_GENERATED', module: 'GST Compliance',
            entityName: 'SalesInvoices', entityId: saleId,
            details: `IRN generated for ${payload.DocDtls.No} (Ack: ${ackNo})`
        });
        res.json({ success: true, data: { ...up.rows[0], payload }, message: 'E-Invoice IRN generated (Sandbox / NIC v1.1)!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

gstRouter.post('/einvoice/:saleId/cancel', async (req, res) => {
    try {
        const saleId = Number(req.params.saleId);
        const reason = String(req.body?.reason || 'Data entry error').trim();
        const up = await getPool().query(`
            UPDATE "SalesInvoices"
            SET "EInvoiceStatus" = 'Cancelled',
                "EInvoiceCancelDate" = NOW(),
                "EInvoiceCancelReason" = $2,
                "ModifiedDate" = NOW()
            WHERE "SaleID" = $1
            RETURNING "SaleID", "InvoiceNo", "EInvoiceStatus", "EInvoiceCancelDate", "EInvoiceCancelReason"
        `, [saleId, reason]);
        if (!up.rows.length) return res.status(404).json({ success: false, message: 'Sales invoice not found' });

        await SecurityModel.logAudit({
            username: 'Admin', action: 'EINVOICE_CANCELLED', module: 'GST Compliance',
            entityName: 'SalesInvoices', entityId: saleId,
            details: `IRN cancelled for ${up.rows[0].InvoiceNo} — Reason: ${reason}`
        });
        res.json({ success: true, data: up.rows[0], message: 'E-Invoice IRN cancelled!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

// ---- E-Way Bill ----
gstRouter.get('/eway/:docType/:docId', async (req, res) => {
    try {
        const r = await getPool().query(`
            SELECT * FROM "EWayBills" WHERE "DocType" = $1 AND "DocID" = $2
        `, [req.params.docType, Number(req.params.docId)]);
        res.json({ success: true, data: r.rows[0] || null });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

gstRouter.post('/eway/save', async (req, res) => {
    try {
        const b = req.body || {};
        const docType = b.DocType || 'SalesInvoice';
        const docId = Number(b.DocID);
        if (!docId) return res.status(400).json({ success: false, message: 'Document ID is required.' });
        const mode = b.mode || 'save'; // 'save' | 'generate' | 'by-irn'
        const distanceKm = Math.max(0, Number(b.DistanceKm || 0));
        const billDate = b.BillDate ? new Date(b.BillDate) : new Date();
        // GST Rule 138 validity: 1 day per 200 km (minimum 1 day)
        const validDays = Math.max(1, Math.ceil((distanceKm || 1) / 200));
        const validUpto = b.ValidUptoDate ? new Date(b.ValidUptoDate) : new Date(billDate.getTime() + validDays * 24 * 60 * 60 * 1000);

        let ewayNo = (b.EWayBillNo || '').toString().trim();
        let status = 'Saved';
        if (mode === 'generate' || mode === 'by-irn') {
            if (!ewayNo) ewayNo = String(321000000000 + Math.floor(Math.random() * 8999999999));
            status = 'Generated';
        }

        const payload = {
            version: '1.0.0421',
            docType: docType === 'DeliveryChallan' ? 'CHL' : 'INV',
            docNo: b.DocNo || `${docType}-${docId}`,
            transDistance: distanceKm,
            transporterName: b.Transporter || '',
            transporterId: b.TransporterID || '',
            transDocNo: b.LRNo || '',
            transDocDate: b.LRDate || null,
            vehicleNo: b.VehicleNo || '',
            irn: b.IRN || null,
            ewayBillNo: ewayNo || null,
            validUpto: validUpto.toISOString()
        };

        const scope = resolveScope(b);
        const r = await getPool().query(`
            INSERT INTO "EWayBills" (
                "DocType", "DocID", "DocNo", "EWayBillNo", "IRN", "DistanceKm",
                "Transporter", "TransporterID", "LRNo", "LRDate", "VehicleNo",
                "BillDate", "ValidUptoDate", "Status", "PayloadJSON",
                "FirmID", "BranchID", "FinancialYearID", "ModifiedDate"
            )
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,NOW())
            ON CONFLICT ("DocType", "DocID")
            DO UPDATE SET
                "EWayBillNo"      = EXCLUDED."EWayBillNo",
                "IRN"             = EXCLUDED."IRN",
                "DistanceKm"      = EXCLUDED."DistanceKm",
                "Transporter"     = EXCLUDED."Transporter",
                "TransporterID"   = EXCLUDED."TransporterID",
                "LRNo"            = EXCLUDED."LRNo",
                "LRDate"          = EXCLUDED."LRDate",
                "VehicleNo"       = EXCLUDED."VehicleNo",
                "BillDate"        = EXCLUDED."BillDate",
                "ValidUptoDate"   = EXCLUDED."ValidUptoDate",
                "Status"          = EXCLUDED."Status",
                "PayloadJSON"     = EXCLUDED."PayloadJSON",
                "FirmID"          = COALESCE(EXCLUDED."FirmID", "EWayBills"."FirmID"),
                "BranchID"        = COALESCE(EXCLUDED."BranchID", "EWayBills"."BranchID"),
                "FinancialYearID" = COALESCE(EXCLUDED."FinancialYearID", "EWayBills"."FinancialYearID"),
                "ModifiedDate"    = NOW()
            RETURNING *
        `, [
            docType, docId, b.DocNo || '', ewayNo || null, b.IRN || null, distanceKm,
            b.Transporter || '', b.TransporterID || '', b.LRNo || '', b.LRDate || null, b.VehicleNo || '',
            billDate.toISOString(), validUpto.toISOString(), status, JSON.stringify(payload),
            scope.FirmID, scope.BranchID, scope.FinancialYearID
        ]);

        // Mirror E-Way No & Validity onto header table
        if (docType === 'SalesInvoice') {
            await getPool().query(`UPDATE "SalesInvoices" SET "EWayBillNo" = $2, "EWayValidUpto" = $3 WHERE "SaleID" = $1`, [docId, ewayNo || null, validUpto.toISOString()]);
        } else if (docType === 'DeliveryChallan') {
            await getPool().query(`UPDATE "DeliveryChallans" SET "EWayBillNo" = $2, "EWayValidUpto" = $3 WHERE "ChallanID" = $1`, [docId, ewayNo || null, validUpto.toISOString()]);
        }

        await SecurityModel.logAudit({
            username: 'Admin',
            action: status === 'Generated' ? 'EWAY_GENERATED' : 'EWAY_SAVED',
            module: 'GST Compliance', entityName: docType, entityId: docId,
            details: `E-Way ${status} for ${b.DocNo || docId}${ewayNo ? ' (No: ' + ewayNo + ', ' + distanceKm + ' km)' : ''}`
        });
        res.json({ success: true, data: r.rows[0], message: status === 'Generated' ? `E-Way Bill ${ewayNo} generated (Valid ${validDays} day${validDays>1?'s':''})!` : 'E-Way Bill details saved!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

gstRouter.get('/eway/:docType/:docId/json', async (req, res) => {
    try {
        const r = await getPool().query(`SELECT * FROM "EWayBills" WHERE "DocType" = $1 AND "DocID" = $2`, [req.params.docType, Number(req.params.docId)]);
        if (!r.rows.length) return res.status(404).json({ success: false, message: 'No E-Way Bill saved for this document.' });
        const rec = r.rows[0];
        res.setHeader('Content-Disposition', `attachment; filename="EWayBill-${rec.DocNo || rec.DocID}.json"`);
        res.json(rec.PayloadJSON || rec);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = { configRouter, gstRouter };
