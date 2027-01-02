const { getPool } = require('../config/database');

const round2 = (n) => Number((Number(n) || 0).toFixed(2));

async function getGodowns() {
    const res = await getPool().query(`SELECT * FROM "Godowns" WHERE "IsActive" = TRUE ORDER BY "IsDefault" DESC, "GodownName"`);
    return res.rows;
}

function normalizeCharges(charges = [], partyType = 'Local') {
    if (!Array.isArray(charges)) return [];
    return charges
        .filter(c => c && (c.ChargeName || '').toString().trim() && Number(c.TaxableAmount || 0) > 0)
        .map((c, idx) => {
            const taxable = round2(c.TaxableAmount);
            const isLocal = partyType !== 'Interstate';
            let sgstPct = Number(c.SGSTPercent || 0);
            let cgstPct = Number(c.CGSTPercent || 0);
            let igstPct = Number(c.IGSTPercent || 0);
            if (!isLocal && igstPct === 0 && (sgstPct + cgstPct) > 0) {
                igstPct = sgstPct + cgstPct; sgstPct = 0; cgstPct = 0;
            }
            const sgstAmt = isLocal ? round2(taxable * sgstPct / 100) : 0;
            const cgstAmt = isLocal ? round2(taxable * cgstPct / 100) : 0;
            const igstAmt = !isLocal ? round2(taxable * igstPct / 100) : 0;
            const total = round2(taxable + sgstAmt + cgstAmt + igstAmt);
            return {
                LineNo: idx + 1,
                ChargeName: c.ChargeName.toString().trim(),
                TaxableAmount: taxable,
                SGSTPercent: isLocal ? sgstPct : 0,
                SGSTAmount: sgstAmt,
                CGSTPercent: isLocal ? cgstPct : 0,
                CGSTAmount: cgstAmt,
                IGSTPercent: !isLocal ? igstPct : 0,
                IGSTAmount: igstAmt,
                TotalAmount: total
            };
        });
}

function computeLineErp(item, qty, partyType = 'Local') {
    const rate = Number(item.Rate || 0);
    const gross = round2(qty * rate);
    const discPer = (item.DiscPer || 'Pct').toString();
    const discRate = item.DiscRate !== undefined && item.DiscRate !== ''
        ? Number(item.DiscRate || 0)
        : Number(item.DiscountPercent || 0);
    let discountAmount = 0;
    if (discPer === 'UOM') {
        discountAmount = round2(qty * discRate);
    } else if (discPer === 'Amt') {
        discountAmount = round2(discRate);
    } else {
        discountAmount = round2(gross * discRate / 100);
    }
    const specialDiscount = round2(item.SpecialDiscount || 0);
    const taxable = Math.max(0, round2(gross - discountAmount - specialDiscount));
    const rebateAmount = round2(item.RebateAmount || 0);

    const isLocal = partyType !== 'Interstate';
    const taxPct = Number(item.TaxPercent || 0);
    const sgstPct = isLocal ? (item.SGSTPercent !== undefined && item.SGSTPercent !== '' ? Number(item.SGSTPercent) : round2(taxPct / 2)) : 0;
    const cgstPct = isLocal ? (item.CGSTPercent !== undefined && item.CGSTPercent !== '' ? Number(item.CGSTPercent) : round2(taxPct / 2)) : 0;
    const igstPct = !isLocal ? (item.IGSTPercent !== undefined && item.IGSTPercent !== '' ? Number(item.IGSTPercent) : taxPct) : 0;

    const sgstAmount = isLocal ? round2(taxable * sgstPct / 100) : 0;
    const cgstAmount = isLocal ? round2(taxable * cgstPct / 100) : 0;
    const igstAmount = !isLocal ? round2(taxable * igstPct / 100) : 0;
    const cessPct = Number(item.CessPercent || 0);
    const cessAmount = round2(taxable * cessPct / 100);

    return {
        Cases: Number(item.Cases || 0),
        MRP: Number(item.MRP || 0),
        GodownName: (item.GodownName || 'Main Godown').toString().trim(),
        DiscPer: discPer,
        DiscRate: discRate,
        DiscountAmount: discountAmount,
        SpecialDiscount: specialDiscount,
        TaxableAmount: taxable,
        SGSTPercent: sgstPct,
        SGSTAmount: sgstAmount,
        CGSTPercent: cgstPct,
        CGSTAmount: cgstAmount,
        IGSTPercent: igstPct,
        IGSTAmount: igstAmount,
        RebateAmount: rebateAmount,
        CessPercent: cessPct,
        CessAmount: cessAmount,
        TaxAmount: round2(sgstAmount + cgstAmount + igstAmount),
        LineTotal: round2(taxable + sgstAmount + cgstAmount + igstAmount + cessAmount - rebateAmount)
    };
}

function computeHeaderErpTotals(data, lineTotals, charges = []) {
    const partyType = data.PartyType || 'Local';
    const normCharges = normalizeCharges(charges, partyType);
    const subTotal = round2(lineTotals.reduce((s, l) => s + l.TaxableAmount, 0));
    const otherTaxable = round2(normCharges.reduce((s, c) => s + c.TaxableAmount, 0));
    const sgst = round2(lineTotals.reduce((s, l) => s + l.SGSTAmount, 0) + normCharges.reduce((s, c) => s + c.SGSTAmount, 0));
    const cgst = round2(lineTotals.reduce((s, l) => s + l.CGSTAmount, 0) + normCharges.reduce((s, c) => s + c.CGSTAmount, 0));
    const igst = round2(lineTotals.reduce((s, l) => s + l.IGSTAmount, 0) + normCharges.reduce((s, c) => s + c.IGSTAmount, 0));
    const taxAmount = round2(sgst + cgst + igst);
    const cess = round2(lineTotals.reduce((s, l) => s + l.CessAmount, 0));
    const rebate = round2(lineTotals.reduce((s, l) => s + l.RebateAmount, 0));
    const pf = round2(data.PFCharges || 0);
    const freight = round2(data.FreightCharges || 0);
    const tcs = round2(data.TCSAmount || 0);
    const tdsApplicable = round2(data.TDSApplicable || 0);
    const tdsPct = Number(data.TDSPercent || 0);
    const tdsAmt = round2(tdsApplicable * tdsPct / 100);
    const rawNet = round2(subTotal + otherTaxable + taxAmount + cess - rebate + pf + freight + tcs);
    const roundOff = data.RoundOff !== undefined && data.RoundOff !== '' && data.RoundOff !== null
        ? round2(data.RoundOff)
        : round2(Math.round(rawNet) - rawNet);
    const netAmount = round2(rawNet + roundOff);
    return {
        normCharges, subTotal, otherTaxable, sgst, cgst, igst, taxAmount,
        cess, rebate, pf, freight, tcs, tdsApplicable, tdsPct, tdsAmt, roundOff, netAmount
    };
}

const DEPT_ENABLED_TABLES = new Set([
    'PurchaseInwards', 'PurchaseInvoices', 'PurchaseReturns', 'OtherPurchases',
    'DeliveryChallans', 'SalesInvoices', 'SalesReturns', 'OtherSales'
]);
const GROUP_ENABLED_TABLES = new Set(['SalesInvoices', 'SalesReturns']);

async function persistHeaderErp(client, table, pkCol, docId, data, totals) {
    await client.query(`
        UPDATE "${table}" SET
            "CreditDays" = $2, "DueDate" = $3, "Transporter" = $4, "Location" = $5,
            "GSTNo" = $6, "DeliveryAt" = $7, "TaxType" = $8, "GSTRegType" = $9,
            "PartyType" = $10, "RCM" = $11, "WithTOD" = $12, "DCNo" = $13,
            "SubTotal" = $14, "OtherTaxableAmount" = $15, "SGSTAmount" = $16,
            "CGSTAmount" = $17, "IGSTAmount" = $18, "TaxAmount" = $19,
            "CessAmount" = $20, "RebateAmount" = $21, "PFCharges" = $22,
            "FreightCharges" = $23, "TCSAmount" = $24, "TDSApplicable" = $25,
            "TDSPercent" = $26, "TDSAmount" = $27, "RoundOff" = $28, "NetAmount" = $29
        WHERE "${pkCol}" = $1
    `, [
        docId,
        Number(data.CreditDays || 0), data.DueDate || null, data.Transporter || '', data.Location || '',
        data.GSTNo || '', data.DeliveryAt || '', data.TaxType || 'GST', data.GSTRegType || 'Regular',
        data.PartyType || 'Local', data.RCM || 'NO', Boolean(data.WithTOD), data.DCNo || '',
        totals.subTotal, totals.otherTaxable, totals.sgst, totals.cgst, totals.igst, totals.taxAmount,
        totals.cess, totals.rebate, totals.pf, totals.freight, totals.tcs,
        totals.tdsApplicable, totals.tdsPct, totals.tdsAmt, totals.roundOff, totals.netAmount
    ]);

    if (DEPT_ENABLED_TABLES.has(table)) {
        const deptId = data.DepartmentID ? Number(data.DepartmentID) : null;
        if (GROUP_ENABLED_TABLES.has(table)) {
            const grpId = data.ProductGroupID ? Number(data.ProductGroupID) : null;
            await client.query(
                `UPDATE "${table}" SET "DepartmentID" = $2, "ProductGroupID" = $3 WHERE "${pkCol}" = $1`,
                [docId, Number.isInteger(deptId) && deptId > 0 ? deptId : null, Number.isInteger(grpId) && grpId > 0 ? grpId : null]
            );
        } else {
            await client.query(
                `UPDATE "${table}" SET "DepartmentID" = $2 WHERE "${pkCol}" = $1`,
                [docId, Number.isInteger(deptId) && deptId > 0 ? deptId : null]
            );
        }
    }
}

async function persistLineErp(client, table, pkCol, itemId, erp) {
    await client.query(`
        UPDATE "${table}" SET
            "Cases" = $2, "MRP" = $3, "GodownName" = $4, "DiscPer" = $5, "DiscRate" = $6,
            "DiscountAmount" = $7, "SpecialDiscount" = $8,
            "SGSTPercent" = $9, "SGSTAmount" = $10, "CGSTPercent" = $11, "CGSTAmount" = $12,
            "IGSTPercent" = $13, "IGSTAmount" = $14, "RebateAmount" = $15,
            "CessPercent" = $16, "CessAmount" = $17, "TaxAmount" = $18, "LineTotal" = $19
        WHERE "${pkCol}" = $1
    `, [
        itemId, erp.Cases, erp.MRP, erp.GodownName, erp.DiscPer, erp.DiscRate,
        erp.DiscountAmount, erp.SpecialDiscount,
        erp.SGSTPercent, erp.SGSTAmount, erp.CGSTPercent, erp.CGSTAmount,
        erp.IGSTPercent, erp.IGSTAmount, erp.RebateAmount,
        erp.CessPercent, erp.CessAmount, erp.TaxAmount, erp.LineTotal
    ]);
}

async function saveCharges(client, docType, docId, normCharges = []) {
    await client.query(`DELETE FROM "TransactionCharges" WHERE "DocType" = $1 AND "DocID" = $2`, [docType, docId]);
    for (const c of normCharges) {
        await client.query(`
            INSERT INTO "TransactionCharges" (
                "DocType", "DocID", "LineNo", "ChargeName", "TaxableAmount",
                "SGSTPercent", "SGSTAmount", "CGSTPercent", "CGSTAmount",
                "IGSTPercent", "IGSTAmount", "TotalAmount"
            ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)
        `, [
            docType, docId, c.LineNo, c.ChargeName, c.TaxableAmount,
            c.SGSTPercent, c.SGSTAmount, c.CGSTPercent, c.CGSTAmount,
            c.IGSTPercent, c.IGSTAmount, c.TotalAmount
        ]);
    }
}

async function getCharges(docType, docId) {
    const res = await getPool().query(`
        SELECT * FROM "TransactionCharges"
        WHERE "DocType" = $1 AND "DocID" = $2
        ORDER BY "LineNo", "ChargeID"
    `, [docType, docId]);
    return res.rows;
}

async function deleteCharges(client, docType, docId) {
    await client.query(`DELETE FROM "TransactionCharges" WHERE "DocType" = $1 AND "DocID" = $2`, [docType, docId]);
}

module.exports = {
    getGodowns,
    normalizeCharges,
    computeLineErp,
    computeHeaderErpTotals,
    persistHeaderErp,
    persistLineErp,
    saveCharges,
    getCharges,
    deleteCharges
};
