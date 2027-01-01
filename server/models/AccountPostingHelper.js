/**
 * AccountPostingHelper.js
 * Builds balanced double-entry VoucherLines for:
 *   Purchase Module: Purchase Invoice, Purchase Return (Debit Note), Other Purchase
 *   Sales Module:    Sales Invoice, Sales Return (Credit Note), Other Sales
 * (Purchase Order, Goods Receipt/Inward, Sales Order, Delivery Challan do NOT post to GL.)
 *
 * Reads all GST & Accounting ledgers directly from "SystemConfig" (SGST, CGST, IGST,
 * RCM, Cess, Round Off, Debit Note, Rebate, P&F, Freight, TCS, TDS).
 */

const round2 = (n) => Number((Number(n) || 0).toFixed(2));

async function getSystemConfig(client) {
    const r = await client.query(`SELECT * FROM "SystemConfig" WHERE "ConfigID" = 1`);
    return r.rows[0] || {};
}

async function resolveTradingAccountId(client, side, isReturn, cfg, preferredId = null) {
    if (preferredId) return Number(preferredId);

    // For returns, prefer the configured Debit Note / Credit Note ledger if set
    if (isReturn) {
        if (side === 'purchase' && cfg.PurDebitNoteAccountID) return Number(cfg.PurDebitNoteAccountID);
        if (side === 'sales' && cfg.SalDebitNoteAccountID) return Number(cfg.SalDebitNoteAccountID);
    }

    // Try explicit DefaultPurchaseAccountID / DefaultSalesAccountID if present
    if (side === 'purchase' && cfg.DefaultPurchaseAccountID) return Number(cfg.DefaultPurchaseAccountID);
    if (side === 'sales' && cfg.DefaultSalesAccountID) return Number(cfg.DefaultSalesAccountID);

    // Look up a real Trading Purchase / Sales account from AccountGroups (skip transfer accounts)
    const groupPattern = side === 'purchase' ? '%purchase account%' : '%sales account%';
    const r = await client.query(`
        SELECT ai."AccountID"
        FROM "AccountInfo" ai
        INNER JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
        WHERE ai."IsActive" = TRUE
          AND ag."GroupName" ILIKE $1
          AND ai."AccountName" NOT ILIKE '%transper%'
          AND ai."AccountName" NOT ILIKE '%transfer%'
        ORDER BY
          CASE
            WHEN ai."AccountName" ILIKE '%pesticide%' THEN 0
            WHEN ai."AccountName" ILIKE '%general%' THEN 1
            WHEN ai."AccountName" ILIKE '%trading%' THEN 1
            ELSE 2
          END,
          ai."AccountID" ASC
        LIMIT 1
    `, [groupPattern]);
    if (r.rows[0]?.AccountID) return Number(r.rows[0].AccountID);

    // Secondary fallback by name
    const namePattern = side === 'purchase' ? '%purchase account%' : '%sale account%';
    const r2 = await client.query(`
        SELECT "AccountID" FROM "AccountInfo"
        WHERE "IsActive" = TRUE AND "AccountName" ILIKE $1
        ORDER BY "AccountID" ASC LIMIT 1
    `, [namePattern]);
    if (r2.rows[0]?.AccountID) return Number(r2.rows[0].AccountID);

    throw new Error(`No ${side === 'purchase' ? 'Purchase' : 'Sales'} Ledger Account found. Please create one under the "${side === 'purchase' ? 'Purchase Account' : 'Sales Account'}" group.`);
}

async function resolveChargeAccountId(client, chargeName, side, cfg, fallbackAccountId) {
    const clean = (chargeName || '').toString().trim();
    if (clean) {
        const exact = await client.query(`
            SELECT "AccountID" FROM "AccountInfo"
            WHERE LOWER(TRIM("AccountName")) = LOWER($1) AND "IsActive" = TRUE
            LIMIT 1
        `, [clean]);
        if (exact.rows[0]?.AccountID) return Number(exact.rows[0].AccountID);

        const lower = clean.toLowerCase();
        if (lower.includes('freight') || lower.includes('transport') || lower.includes('cartage')) {
            const fid = side === 'purchase' ? cfg.PurFreightAccountID : cfg.SalFreightAccountID;
            if (fid) return Number(fid);
        }
        if (lower.includes('p & f') || lower.includes('p&f') || lower.includes('packing')) {
            const pfid = side === 'purchase' ? cfg.PurPFAccountID : cfg.SalPFAccountID;
            if (pfid) return Number(pfid);
        }
        if (lower.includes('rebate') || lower.includes('rebet')) {
            const rid = side === 'purchase' ? cfg.PurRebateAccountID : cfg.SalRebateAccountID;
            if (rid) return Number(rid);
        }
    }
    return Number(side === 'purchase' ? (cfg.PurFreightAccountID || fallbackAccountId) : (cfg.SalFreightAccountID || fallbackAccountId));
}

function pushLine(lines, accountId, side, amount, narration) {
    const amt = round2(amount);
    if (!accountId || amt <= 0) return;
    lines.push({
        AccountID: Number(accountId),
        DebitAmount: side === 'Dr' ? amt : 0,
        CreditAmount: side === 'Cr' ? amt : 0,
        Narration: narration || ''
    });
}

/**
 * Merges duplicate lines on the same AccountID + side (keeps voucher clean and compact).
 */
function mergeLines(lines) {
    const merged = [];
    const map = new Map();
    for (const l of lines) {
        const dr = round2(l.DebitAmount);
        const cr = round2(l.CreditAmount);
        if (dr <= 0 && cr <= 0) continue;
        const side = dr > 0 ? 'Dr' : 'Cr';
        const key = `${l.AccountID}:${side}`;
        if (map.has(key)) {
            const idx = map.get(key);
            merged[idx].DebitAmount = round2(merged[idx].DebitAmount + dr);
            merged[idx].CreditAmount = round2(merged[idx].CreditAmount + cr);
        } else {
            map.set(key, merged.length);
            merged.push({
                AccountID: Number(l.AccountID),
                DebitAmount: dr,
                CreditAmount: cr,
                Narration: l.Narration || ''
            });
        }
    }
    return merged;
}

/**
 * Builds balanced VoucherLines from document totals & SystemConfig.
 *
 * @param {object} client - pg client inside active transaction
 * @param {object} opts
 * @param {'purchase'|'sales'} opts.side
 * @param {'invoice'|'return'|'other'} opts.docKind
 * @param {string} opts.docNo
 * @param {number} opts.partyAccountId
 * @param {string} [opts.rcm='NO']
 * @param {number|null} [opts.preferredMainAccountId]
 * @param {Array<{AccountID:number, TaxableAmount:number, Narration?:string}>} [opts.mainAccountLines] - for Other Purchase / Other Sales
 * @param {object} opts.totals - output of ErpCalcHelper.computeHeaderErpTotals
 */
async function buildPostingLines(client, opts) {
    const {
        side,
        docKind,
        docNo,
        partyAccountId,
        rcm = 'NO',
        preferredMainAccountId = null,
        mainAccountLines = null,
        totals
    } = opts;

    const cfg = await getSystemConfig(client);
    const isReturn = docKind === 'return';
    const isDebitParty = (side === 'sales' && !isReturn) || (side === 'purchase' && isReturn);
    const partySide = isDebitParty ? 'Dr' : 'Cr';
    const contraSide = isDebitParty ? 'Cr' : 'Dr';
    const isRCM = String(rcm || 'NO').toUpperCase() === 'YES';

    const labelPrefix = side === 'purchase'
        ? (isReturn ? 'Purchase Return' : (docKind === 'other' ? 'Other Purchase' : 'Purchase'))
        : (isReturn ? 'Sales Return' : (docKind === 'other' ? 'Other Sales' : 'Sales'));

    const lines = [];

    // 1. Main Ledger Account(s) — Taxable SubTotal
    let fallbackMainId = null;
    if (Array.isArray(mainAccountLines) && mainAccountLines.length > 0) {
        fallbackMainId = Number(mainAccountLines[0].AccountID);
        for (const ml of mainAccountLines) {
            pushLine(lines, ml.AccountID, contraSide, ml.TaxableAmount, ml.Narration || `${labelPrefix} ${docNo}`);
        }
    } else {
        const mainId = await resolveTradingAccountId(client, side, isReturn, cfg, preferredMainAccountId);
        fallbackMainId = mainId;
        pushLine(lines, mainId, contraSide, totals.subTotal, `${labelPrefix} ${docNo}`);
    }

    // 2. Rebate (reduces NetAmount, so posted on opposite side of contraSide = partySide)
    const rebate = round2(totals.rebate);
    if (rebate > 0) {
        const rebateAccId = side === 'purchase' ? cfg.PurRebateAccountID : cfg.SalRebateAccountID;
        if (rebateAccId) {
            pushLine(lines, rebateAccId, partySide, rebate, `Rebate ${docNo}`);
        } else {
            // Adjust main line if no rebate account mapped
            const idx = lines.findIndex(l => l.AccountID === fallbackMainId && (contraSide === 'Dr' ? l.DebitAmount > 0 : l.CreditAmount > 0));
            if (idx >= 0) {
                if (contraSide === 'Dr') lines[idx].DebitAmount = round2(lines[idx].DebitAmount - rebate);
                else lines[idx].CreditAmount = round2(lines[idx].CreditAmount - rebate);
            }
        }
    }

    // 3. Other Taxable Charges (Bill Sundry)
    const normCharges = Array.isArray(totals.normCharges) ? totals.normCharges : [];
    for (const ch of normCharges) {
        const chAmt = round2(ch.TaxableAmount);
        if (chAmt <= 0) continue;
        const chAccId = await resolveChargeAccountId(client, ch.ChargeName, side, cfg, fallbackMainId);
        pushLine(lines, chAccId, contraSide, chAmt, `${ch.ChargeName} (${docNo})`);
    }

    // 4. GST Tax Accounts (SGST, CGST, IGST, Cess) from SystemConfig
    const sgst = round2(totals.sgst);
    const cgst = round2(totals.cgst);
    const igst = round2(totals.igst);
    const cess = round2(totals.cess);

    const sgstAccId = (isRCM && cfg.SGSTRCMAccountID) ? cfg.SGSTRCMAccountID : cfg.SGSTAccountID;
    const cgstAccId = (isRCM && cfg.CGSTRCMAccountID) ? cfg.CGSTRCMAccountID : cfg.CGSTAccountID;
    const igstAccId = (isRCM && cfg.IGSTRCMAccountID) ? cfg.IGSTRCMAccountID : cfg.IGSTAccountID;
    const cessAccId = cfg.CessAccountID;

    if (sgst > 0) {
        if (!sgstAccId) throw new Error('SGST Account is not configured in Administration → GST & Accounting Configuration.');
        pushLine(lines, sgstAccId, contraSide, sgst, `${isRCM ? 'SGST RCM' : 'SGST'} ${docNo}`);
    }
    if (cgst > 0) {
        if (!cgstAccId) throw new Error('CGST Account is not configured in Administration → GST & Accounting Configuration.');
        pushLine(lines, cgstAccId, contraSide, cgst, `${isRCM ? 'CGST RCM' : 'CGST'} ${docNo}`);
    }
    if (igst > 0) {
        if (!igstAccId) throw new Error('IGST Account is not configured in Administration → GST & Accounting Configuration.');
        pushLine(lines, igstAccId, contraSide, igst, `${isRCM ? 'IGST RCM' : 'IGST'} ${docNo}`);
    }
    if (cess > 0) {
        if (!cessAccId) throw new Error('Cess Account is not configured in Administration → GST & Accounting Configuration.');
        pushLine(lines, cessAccId, contraSide, cess, `GST Cess ${docNo}`);
    }

    // 5. P&F, Freight, TCS
    const pf = round2(totals.pf);
    const freight = round2(totals.freight);
    const tcs = round2(totals.tcs);

    if (pf > 0) {
        const pfAccId = (side === 'purchase' ? cfg.PurPFAccountID : cfg.SalPFAccountID) || fallbackMainId;
        pushLine(lines, pfAccId, contraSide, pf, `P & F Charges ${docNo}`);
    }
    if (freight > 0) {
        const frAccId = (side === 'purchase' ? cfg.PurFreightAccountID : cfg.SalFreightAccountID) || fallbackMainId;
        pushLine(lines, frAccId, contraSide, freight, `Freight Charges ${docNo}`);
    }
    if (tcs > 0) {
        const tcsAccId = (side === 'purchase' ? cfg.PurTCSReceivableAccountID : cfg.SalTCSPayableAccountID) || fallbackMainId;
        pushLine(lines, tcsAccId, contraSide, tcs, `TCS ${docNo}`);
    }

    // 6. Round Off
    const roundOff = round2(totals.roundOff);
    if (roundOff !== 0) {
        const roAccId = cfg.RoundOffAccountID || fallbackMainId;
        const roSide = roundOff > 0 ? contraSide : partySide;
        pushLine(lines, roAccId, roSide, Math.abs(roundOff), `Round Off ${docNo}`);
    }

    // 7. Party Account (+ TDS Payable split on Purchase Invoice/Bill when applicable)
    const netAmount = round2(totals.netAmount);
    const tdsAmt = round2(totals.tdsAmt);
    const applyTds = side === 'purchase' && !isReturn && tdsAmt > 0 && cfg.PurTDSPayableAccountID && tdsAmt < netAmount;
    if (applyTds) {
        pushLine(lines, partyAccountId, partySide, round2(netAmount - tdsAmt), `${labelPrefix} party ${docNo} (Net of TDS)`);
        pushLine(lines, cfg.PurTDSPayableAccountID, partySide, tdsAmt, `TDS Payable ${docNo}`);
    } else {
        pushLine(lines, partyAccountId, partySide, netAmount, `${labelPrefix} party ${docNo}`);
    }

    // 8. Merge duplicates & absorb any tiny rounding residual (<= 0.05) into Round Off / main account
    const merged = mergeLines(lines);
    const sumDr = round2(merged.reduce((s, l) => s + l.DebitAmount, 0));
    const sumCr = round2(merged.reduce((s, l) => s + l.CreditAmount, 0));
    const diff = round2(sumDr - sumCr);
    if (diff !== 0 && Math.abs(diff) <= 0.10) {
        const adjustAccId = cfg.RoundOffAccountID || fallbackMainId;
        const adjSide = diff > 0 ? 'Cr' : 'Dr';
        const existing = merged.find(l => l.AccountID === Number(adjustAccId) && (adjSide === 'Dr' ? l.DebitAmount > 0 : l.CreditAmount > 0));
        if (existing) {
            if (adjSide === 'Dr') existing.DebitAmount = round2(existing.DebitAmount + Math.abs(diff));
            else existing.CreditAmount = round2(existing.CreditAmount + Math.abs(diff));
        } else {
            merged.push({
                AccountID: Number(adjustAccId),
                DebitAmount: adjSide === 'Dr' ? Math.abs(diff) : 0,
                CreditAmount: adjSide === 'Cr' ? Math.abs(diff) : 0,
                Narration: `Round Off ${docNo}`
            });
        }
    }

    return merged;
}

module.exports = {
    getSystemConfig,
    resolveTradingAccountId,
    buildPostingLines
};
