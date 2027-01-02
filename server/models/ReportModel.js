const { getPool } = require('../config/database');
const { buildScopeConditions } = require('../utils/requestContext');

const round2 = (n) => Number((Number(n) || 0).toFixed(2));

function classifyAccount(row) {
    const gt = String(row.GroupType || '').toLowerCase().trim();
    const na = String(row.NatureOfAccount || '').toLowerCase().trim();
    if (gt.includes('asset') || na === 'assets' || na === 'asset') return 'asset';
    if (gt.includes('liabilit') || gt.includes('equity') || gt.includes('capital') || na === 'liabilities' || na === 'liability' || na === 'equity' || na === 'capital') return 'liability';
    if (gt.includes('income') || gt.includes('revenue') || na === 'income' || na === 'revenue') return 'income';
    if (gt.includes('expense') || na === 'expenses' || na === 'expense') return 'expense';
    return 'other';
}

function isTradingGroup(row) {
    const gn = String(row.GroupName || '').toLowerCase().trim();
    const mg = String(row.MainGroupName || '').toLowerCase().trim();
    const names = [gn, mg];
    return names.some(n =>
        n === 'purchase account' || n === 'sales account' ||
        n === 'purchase' || n === 'sales' ||
        n.includes('trading (') ||
        n.includes('direct expense') || n.includes('direct income')
    );
}

class ReportModel {
    static async getDashboardStats() {
        const pool = getPool();
        const vParams = [];
        const vConds = buildScopeConditions('', vParams);
        const vWhere = vConds.length ? `WHERE ${vConds.join(' AND ')}` : '';
        const pParams = [];
        const pConds = buildScopeConditions('', pParams);
        const pWhere = pConds.length ? `WHERE ${pConds.join(' AND ')}` : '';

        const [acc, grp, prd, vch, pur, sum, recent] = await Promise.all([
            pool.query(`SELECT COUNT(*) AS cnt FROM "AccountInfo" WHERE "IsActive" = TRUE`),
            pool.query(`SELECT COUNT(*) AS cnt FROM "AccountGroups" WHERE "IsActive" = TRUE`),
            pool.query(`SELECT COUNT(*) AS cnt, COALESCE(SUM("Price" * "StockQuantity"), 0) AS stock_val FROM "Products" WHERE "IsActive" = TRUE`),
            pool.query(`SELECT COUNT(*) AS cnt, COALESCE(SUM("TotalDebit"), 0) AS total_vol FROM "Vouchers" ${vWhere}`, vParams),
            pool.query(`SELECT COUNT(*) AS cnt, COALESCE(SUM("NetAmount"), 0) AS total_pur FROM "PurchaseInvoices" ${pWhere}`, pParams),
            pool.query(`SELECT COUNT(*) AS cnt FROM "Firms" WHERE "IsActive" = TRUE`),
            pool.query(`
                SELECT "VoucherID", "VoucherNo", "VoucherDate", "VoucherType", "Narration", "TotalDebit", "TotalCredit", "Status"
                FROM "Vouchers"
                ${vWhere}
                ORDER BY "VoucherDate" DESC, "VoucherID" DESC
                LIMIT 8
            `, vParams)
        ]);

        return {
            totalAccounts: acc.rows[0].cnt,
            totalGroups: grp.rows[0].cnt,
            totalProducts: prd.rows[0].cnt,
            stockValue: prd.rows[0].stock_val,
            totalVouchers: vch.rows[0].cnt,
            voucherVolume: vch.rows[0].total_vol,
            totalPurchases: pur.rows[0].cnt,
            purchaseAmount: pur.rows[0].total_pur,
            totalFirms: sum.rows[0].cnt,
            recentVouchers: recent.rows
        };
    }

    static async getDaybook({ from, to, type } = {}) {
        const conds = [];
        const params = [];
        if (from) { params.push(from); conds.push(`v."VoucherDate" >= $${params.length}`); }
        if (to)   { params.push(to);   conds.push(`v."VoucherDate" <= $${params.length}`); }
        if (type) { params.push(type); conds.push(`v."VoucherType" = $${params.length}`); }
        conds.push(...buildScopeConditions('v', params));
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';

        const res = await getPool().query(`
            SELECT
                v."VoucherID",
                v."VoucherNo",
                v."VoucherDate",
                v."VoucherType",
                v."ReferenceNo",
                v."Narration" AS "VoucherNarration",
                vl."LineNo",
                ai."AccountCode",
                ai."AccountName",
                ag."GroupName",
                vl."DebitAmount",
                vl."CreditAmount",
                vl."Narration" AS "LineNarration",
                CASE
                    WHEN pi."PurchaseID" IS NOT NULL THEN 'PurchaseInvoice'
                    WHEN pr."ReturnID" IS NOT NULL THEN 'PurchaseReturn'
                    WHEN op."OtherPurchaseID" IS NOT NULL THEN 'OtherPurchase'
                    WHEN si."SaleID" IS NOT NULL THEN 'SalesInvoice'
                    WHEN sr."ReturnID" IS NOT NULL THEN 'SalesReturn'
                    WHEN os."OtherSaleID" IS NOT NULL THEN 'OtherSale'
                    WHEN fn."NoteID" IS NOT NULL THEN fn."NoteType"
                    ELSE 'Voucher'
                END AS "SourceDocType",
                COALESCE(pi."PurchaseID", pr."ReturnID", op."OtherPurchaseID", si."SaleID", sr."ReturnID", os."OtherSaleID", fn."NoteID", v."VoucherID") AS "SourceDocID",
                CASE
                    WHEN pi."PurchaseID" IS NOT NULL THEN '/purchase/invoice'
                    WHEN pr."ReturnID" IS NOT NULL THEN '/purchase/return'
                    WHEN op."OtherPurchaseID" IS NOT NULL THEN '/purchase/other'
                    WHEN si."SaleID" IS NOT NULL THEN '/sales/invoice'
                    WHEN sr."ReturnID" IS NOT NULL THEN '/sales/return'
                    WHEN os."OtherSaleID" IS NOT NULL THEN '/sales/other'
                    WHEN fn."NoteType" = 'CreditNote' THEN '/finance/credit-note'
                    WHEN fn."NoteType" = 'DebitNote' THEN '/finance/debit-note'
                    ELSE '/vouchers'
                END AS "SourceRoute"
            FROM "Vouchers" v
            INNER JOIN "VoucherLines" vl ON v."VoucherID" = vl."VoucherID"
            INNER JOIN "AccountInfo" ai ON vl."AccountID" = ai."AccountID"
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            LEFT JOIN "PurchaseInvoices" pi ON pi."VoucherID" = v."VoucherID"
            LEFT JOIN "PurchaseReturns" pr ON pr."VoucherID" = v."VoucherID"
            LEFT JOIN "OtherPurchases" op ON op."VoucherID" = v."VoucherID"
            LEFT JOIN "SalesInvoices" si ON si."VoucherID" = v."VoucherID"
            LEFT JOIN "SalesReturns" sr ON sr."VoucherID" = v."VoucherID"
            LEFT JOIN "OtherSales" os ON os."VoucherID" = v."VoucherID"
            LEFT JOIN "FinanceNotes" fn ON fn."VoucherID" = v."VoucherID"
            ${where}
            ORDER BY v."VoucherDate" ASC, v."VoucherID" ASC, vl."LineNo" ASC
        `, params);

        const totals = res.rows.reduce((acc, r) => {
            acc.totalDebit += Number(r.DebitAmount || 0);
            acc.totalCredit += Number(r.CreditAmount || 0);
            return acc;
        }, { totalDebit: 0, totalCredit: 0 });

        return { rows: res.rows, totalDebit: Number(totals.totalDebit.toFixed(2)), totalCredit: Number(totals.totalCredit.toFixed(2)) };
    }

    static async getLedger({ accountId, from, to }) {
        if (!accountId) throw new Error('Account ID is required.');
        const pool = getPool();

        const accRes = await pool.query(`
            SELECT ai.*, ag."GroupName", ag."GroupType", ag."NatureOfAccount"
            FROM "AccountInfo" ai
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            WHERE ai."AccountID" = $1
        `, [Number(accountId)]);
        if (accRes.rows.length === 0) throw new Error('Account not found.');
        const account = accRes.rows[0];

        // Opening balance (signed: +Dr, -Cr)
        let openingSigned = (account.BalanceType === 'Cr' ? -1 : 1) * Number(account.OpeningBalance || 0);

        if (from) {
            const priorParams = [Number(accountId), from];
            const priorScope = buildScopeConditions('v', priorParams);
            const priorScopeSql = priorScope.length ? ` AND ${priorScope.join(' AND ')}` : '';
            const priorRes = await pool.query(`
                SELECT COALESCE(SUM(vl."DebitAmount" - vl."CreditAmount"), 0) AS prior_net
                FROM "VoucherLines" vl
                INNER JOIN "Vouchers" v ON vl."VoucherID" = v."VoucherID"
                WHERE vl."AccountID" = $1 AND v."VoucherDate" < $2 ${priorScopeSql}
            `, priorParams);
            openingSigned += Number(priorRes.rows[0].prior_net || 0);
        }

        const params = [Number(accountId)];
        let dateFilter = '';
        if (from) { params.push(from); dateFilter += ` AND v."VoucherDate" >= $${params.length}`; }
        if (to)   { params.push(to);   dateFilter += ` AND v."VoucherDate" <= $${params.length}`; }
        const scopeConds = buildScopeConditions('v', params);
        if (scopeConds.length) dateFilter += ` AND ${scopeConds.join(' AND ')}`;

        const txRes = await pool.query(`
            SELECT
                v."VoucherID",
                v."VoucherNo",
                v."VoucherDate",
                v."VoucherType",
                v."ReferenceNo",
                COALESCE(NULLIF(vl."Narration", ''), v."Narration") AS "Narration",
                vl."DebitAmount",
                vl."CreditAmount",
                CASE
                    WHEN pi."PurchaseID" IS NOT NULL THEN 'PurchaseInvoice'
                    WHEN pr."ReturnID" IS NOT NULL THEN 'PurchaseReturn'
                    WHEN op."OtherPurchaseID" IS NOT NULL THEN 'OtherPurchase'
                    WHEN si."SaleID" IS NOT NULL THEN 'SalesInvoice'
                    WHEN sr."ReturnID" IS NOT NULL THEN 'SalesReturn'
                    WHEN os."OtherSaleID" IS NOT NULL THEN 'OtherSale'
                    WHEN fn."NoteID" IS NOT NULL THEN fn."NoteType"
                    ELSE 'Voucher'
                END AS "SourceDocType",
                COALESCE(pi."PurchaseID", pr."ReturnID", op."OtherPurchaseID", si."SaleID", sr."ReturnID", os."OtherSaleID", fn."NoteID", v."VoucherID") AS "SourceDocID",
                CASE
                    WHEN pi."PurchaseID" IS NOT NULL THEN '/purchase/invoice'
                    WHEN pr."ReturnID" IS NOT NULL THEN '/purchase/return'
                    WHEN op."OtherPurchaseID" IS NOT NULL THEN '/purchase/other'
                    WHEN si."SaleID" IS NOT NULL THEN '/sales/invoice'
                    WHEN sr."ReturnID" IS NOT NULL THEN '/sales/return'
                    WHEN os."OtherSaleID" IS NOT NULL THEN '/sales/other'
                    WHEN fn."NoteType" = 'CreditNote' THEN '/finance/credit-note'
                    WHEN fn."NoteType" = 'DebitNote' THEN '/finance/debit-note'
                    ELSE '/vouchers'
                END AS "SourceRoute"
            FROM "VoucherLines" vl
            INNER JOIN "Vouchers" v ON vl."VoucherID" = v."VoucherID"
            LEFT JOIN "PurchaseInvoices" pi ON pi."VoucherID" = v."VoucherID"
            LEFT JOIN "PurchaseReturns" pr ON pr."VoucherID" = v."VoucherID"
            LEFT JOIN "OtherPurchases" op ON op."VoucherID" = v."VoucherID"
            LEFT JOIN "SalesInvoices" si ON si."VoucherID" = v."VoucherID"
            LEFT JOIN "SalesReturns" sr ON sr."VoucherID" = v."VoucherID"
            LEFT JOIN "OtherSales" os ON os."VoucherID" = v."VoucherID"
            LEFT JOIN "FinanceNotes" fn ON fn."VoucherID" = v."VoucherID"
            WHERE vl."AccountID" = $1 ${dateFilter}
            ORDER BY v."VoucherDate" ASC, v."VoucherID" ASC, vl."LineNo" ASC
        `, params);

        let running = openingSigned;
        let totalDebit = 0;
        let totalCredit = 0;
        const rows = txRes.rows.map((r) => {
            const dr = Number(r.DebitAmount || 0);
            const cr = Number(r.CreditAmount || 0);
            totalDebit += dr;
            totalCredit += cr;
            running = Number((running + dr - cr).toFixed(2));
            return {
                ...r,
                RunningBalance: Math.abs(running),
                RunningType: running >= 0 ? 'Dr' : 'Cr'
            };
        });

        return {
            account,
            openingBalance: Math.abs(Number(openingSigned.toFixed(2))),
            openingType: openingSigned >= 0 ? 'Dr' : 'Cr',
            totalDebit: Number(totalDebit.toFixed(2)),
            totalCredit: Number(totalCredit.toFixed(2)),
            closingBalance: Math.abs(Number(running.toFixed(2))),
            closingType: running >= 0 ? 'Dr' : 'Cr',
            rows
        };
    }

    static async getTrialBalance({ from, to } = {}) {
        const params = [];
        let priorExpr = '0';
        const periodConds = [];
        if (from) {
            params.push(from);
            const p = `$${params.length}`;
            priorExpr = `CASE WHEN v."VoucherDate" < ${p} THEN (vl."DebitAmount" - vl."CreditAmount") ELSE 0 END`;
            periodConds.push(`v."VoucherDate" >= ${p}`);
        }
        if (to) {
            params.push(to);
            periodConds.push(`v."VoucherDate" <= $${params.length}`);
        }
        const periodCond = periodConds.length ? periodConds.join(' AND ') : 'TRUE';
        const tbScopeConds = buildScopeConditions('v', params);
        const tbScopeWhere = tbScopeConds.length ? `WHERE ${tbScopeConds.join(' AND ')}` : '';

        const res = await getPool().query(`
            SELECT
                ai."AccountID",
                ai."AccountCode",
                ai."AccountName",
                ag."GroupID",
                COALESCE(ag."GroupName", 'Ungrouped') AS "GroupName",
                ag."GroupType",
                ag."NatureOfAccount",
                mg."MainGroupName",
                ai."OpeningBalance",
                ai."BalanceType",
                COALESCE(mv."PriorNet", 0) AS "PriorNet",
                COALESCE(mv."PeriodDebit", 0) AS "PeriodDebit",
                COALESCE(mv."PeriodCredit", 0) AS "PeriodCredit"
            FROM "AccountInfo" ai
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            LEFT JOIN "MainGroups" mg ON ag."MainGroupID" = mg."MainGroupID"
            LEFT JOIN (
                SELECT
                    vl."AccountID",
                    COALESCE(SUM(${priorExpr}), 0) AS "PriorNet",
                    COALESCE(SUM(CASE WHEN ${periodCond} THEN vl."DebitAmount" ELSE 0 END), 0) AS "PeriodDebit",
                    COALESCE(SUM(CASE WHEN ${periodCond} THEN vl."CreditAmount" ELSE 0 END), 0) AS "PeriodCredit"
                FROM "VoucherLines" vl
                INNER JOIN "Vouchers" v ON vl."VoucherID" = v."VoucherID"
                ${tbScopeWhere}
                GROUP BY vl."AccountID"
            ) mv ON mv."AccountID" = ai."AccountID"
            WHERE ai."IsActive" = TRUE
            ORDER BY ag."GroupType", ag."GroupName", ai."AccountCode"
        `, params);

        let sumOpeningDr = 0, sumOpeningCr = 0;
        let sumClosingDr = 0, sumClosingCr = 0, sumPeriodDr = 0, sumPeriodCr = 0;
        const groupMap = new Map();

        const rows = res.rows.map((r) => {
            const opSigned = (r.BalanceType === 'Cr' ? -1 : 1) * Number(r.OpeningBalance || 0) + Number(r.PriorNet || 0);
            const opDr = opSigned > 0 ? round2(opSigned) : 0;
            const opCr = opSigned < 0 ? round2(Math.abs(opSigned)) : 0;
            const pDr = round2(r.PeriodDebit || 0);
            const pCr = round2(r.PeriodCredit || 0);
            const net = round2(opSigned + pDr - pCr);
            const closingDr = net > 0 ? net : 0;
            const closingCr = net < 0 ? round2(Math.abs(net)) : 0;
            sumOpeningDr += opDr;
            sumOpeningCr += opCr;
            sumPeriodDr += pDr;
            sumPeriodCr += pCr;
            sumClosingDr += closingDr;
            sumClosingCr += closingCr;

            const rowObj = {
                ...r,
                OpeningDebit: opDr,
                OpeningCredit: opCr,
                PeriodDebit: pDr,
                PeriodCredit: pCr,
                ClosingDebit: closingDr,
                ClosingCredit: closingCr
            };

            const gKey = r.GroupName || 'Ungrouped';
            if (!groupMap.has(gKey)) {
                groupMap.set(gKey, {
                    GroupName: gKey,
                    GroupType: r.GroupType || '',
                    NatureOfAccount: r.NatureOfAccount || '',
                    MainGroupName: r.MainGroupName || '',
                    OpeningDebit: 0, OpeningCredit: 0,
                    PeriodDebit: 0, PeriodCredit: 0,
                    ClosingDebit: 0, ClosingCredit: 0,
                    accounts: []
                });
            }
            const g = groupMap.get(gKey);
            g.OpeningDebit = round2(g.OpeningDebit + opDr);
            g.OpeningCredit = round2(g.OpeningCredit + opCr);
            g.PeriodDebit = round2(g.PeriodDebit + pDr);
            g.PeriodCredit = round2(g.PeriodCredit + pCr);
            g.ClosingDebit = round2(g.ClosingDebit + closingDr);
            g.ClosingCredit = round2(g.ClosingCredit + closingCr);
            if (opDr > 0 || opCr > 0 || pDr > 0 || pCr > 0 || closingDr > 0 || closingCr > 0) {
                g.accounts.push(rowObj);
            }
            return rowObj;
        });

        const groups = Array.from(groupMap.values()).filter(g =>
            g.OpeningDebit > 0 || g.OpeningCredit > 0 ||
            g.PeriodDebit > 0 || g.PeriodCredit > 0 ||
            g.ClosingDebit > 0 || g.ClosingCredit > 0
        );

        return {
            rows,
            groups,
            totalOpeningDebit: round2(sumOpeningDr),
            totalOpeningCredit: round2(sumOpeningCr),
            totalPeriodDebit: round2(sumPeriodDr),
            totalPeriodCredit: round2(sumPeriodCr),
            totalClosingDebit: round2(sumClosingDr),
            totalClosingCredit: round2(sumClosingCr),
            difference: round2(sumClosingDr - sumClosingCr)
        };
    }

    static async getClosingStockBreakdown() {
        const res = await getPool().query(`
            SELECT
                COALESCE(NULLIF(TRIM("Category"), ''), 'General') AS "Category",
                COALESCE(SUM("StockQuantity"), 0)::numeric(14,2) AS "Qty",
                ROUND(COALESCE(SUM("Price" * "StockQuantity"), 0)::numeric, 2) AS "StockValue"
            FROM "Products"
            WHERE "IsActive" = TRUE
            GROUP BY COALESCE(NULLIF(TRIM("Category"), ''), 'General')
            HAVING ROUND(COALESCE(SUM("Price" * "StockQuantity"), 0)::numeric, 2) > 0
            ORDER BY 1
        `);
        const rows = res.rows.map(r => ({
            Category: r.Category,
            Label: `Closing ${r.Category} Stock Account`,
            Qty: Number(r.Qty || 0),
            Amount: round2(r.StockValue)
        }));
        const totalValue = round2(rows.reduce((s, r) => s + r.Amount, 0));
        return { rows, totalValue };
    }

    static async getTradingAccount({ from, to } = {}) {
        const [tb, closingStock] = await Promise.all([
            this.getTrialBalance({ from, to }),
            this.getClosingStockBreakdown()
        ]);

        const debitItems = [];
        const creditItems = [];

        for (const r of tb.rows) {
            const cls = classifyAccount(r);
            if (!isTradingGroup(r)) continue;
            if (cls === 'expense') {
                const amt = round2(r.ClosingDebit - r.ClosingCredit);
                if (amt > 0) debitItems.push({ ...r, Amount: amt, IsStock: false });
                else if (amt < 0) creditItems.push({ ...r, Amount: Math.abs(amt), IsStock: false });
            } else if (cls === 'income') {
                const amt = round2(r.ClosingCredit - r.ClosingDebit);
                if (amt > 0) creditItems.push({ ...r, Amount: amt, IsStock: false });
                else if (amt < 0) debitItems.push({ ...r, Amount: Math.abs(amt), IsStock: false });
            }
        }

        // Add Closing Stock by Category on Credit (Income) side — standard Indian Trading Account
        for (const cs of closingStock.rows) {
            creditItems.push({
                AccountID: null,
                AccountName: cs.Label,
                GroupName: 'Stock In Hand',
                Category: cs.Category,
                Qty: cs.Qty,
                Amount: cs.Amount,
                IsStock: true
            });
        }

        const totalDebitBeforeGP = round2(debitItems.reduce((s, r) => s + r.Amount, 0));
        const totalCreditBeforeGP = round2(creditItems.reduce((s, r) => s + r.Amount, 0));
        const grossProfit = totalCreditBeforeGP >= totalDebitBeforeGP ? round2(totalCreditBeforeGP - totalDebitBeforeGP) : 0;
        const grossLoss = totalDebitBeforeGP > totalCreditBeforeGP ? round2(totalDebitBeforeGP - totalCreditBeforeGP) : 0;
        const total = round2(Math.max(totalDebitBeforeGP, totalCreditBeforeGP));

        return {
            debitItems,
            creditItems,
            closingStock: closingStock.rows,
            closingStockTotal: closingStock.totalValue,
            totalDebitBeforeGP,
            totalCreditBeforeGP,
            grossProfit,
            grossLoss,
            total
        };
    }

    static async getProfitLoss({ from, to } = {}) {
        const [tb, trading] = await Promise.all([
            this.getTrialBalance({ from, to }),
            this.getTradingAccount({ from, to })
        ]);
        const income = [];
        const expenses = [];

        for (const r of tb.rows) {
            if (isTradingGroup(r)) continue;
            const cls = classifyAccount(r);
            if (cls === 'income') {
                const amount = round2(r.ClosingCredit - r.ClosingDebit);
                if (amount > 0) income.push({ ...r, Amount: amount });
                else if (amount < 0) expenses.push({ ...r, Amount: Math.abs(amount) });
            } else if (cls === 'expense') {
                const amount = round2(r.ClosingDebit - r.ClosingCredit);
                if (amount > 0) expenses.push({ ...r, Amount: amount });
                else if (amount < 0) income.push({ ...r, Amount: Math.abs(amount) });
            }
        }

        const expBeforeNP = round2(expenses.reduce((s, r) => s + r.Amount, 0) + trading.grossLoss);
        const incBeforeNP = round2(income.reduce((s, r) => s + r.Amount, 0) + trading.grossProfit);
        const netProfitSigned = round2(incBeforeNP - expBeforeNP);
        const netProfit = netProfitSigned >= 0 ? netProfitSigned : 0;
        const netLoss = netProfitSigned < 0 ? Math.abs(netProfitSigned) : 0;
        const total = round2(Math.max(expBeforeNP, incBeforeNP));

        return {
            trading,
            expenses,
            income,
            grossProfit: trading.grossProfit,
            grossLoss: trading.grossLoss,
            totalExpense: expBeforeNP,
            totalIncome: incBeforeNP,
            netProfit: netProfitSigned,
            netProfitOnly: netProfit,
            netLossOnly: netLoss,
            total
        };
    }

    static async getBalanceSheet({ from, to, asOf } = {}) {
        const dateTo = to || asOf;
        const [tb, pl] = await Promise.all([
            this.getTrialBalance({ from, to: dateTo }),
            this.getProfitLoss({ from, to: dateTo })
        ]);

        // Group Balance Sheet accounts by GroupName AND split Dr (Assets) vs Cr (Liabilities)
        // Exact standard accounting rule: Duties & Taxes Dr -> Assets, Cr -> Liabilities;
        // Sundry Debtors Dr -> Assets, Cr -> Liabilities; Sundry Creditors Cr -> Liabilities, Dr -> Assets.
        const assetGroupMap = new Map();
        const liabGroupMap = new Map();

        const addToGroup = (map, row, amount) => {
            if (amount <= 0) return;
            const gName = row.GroupName || 'Ungrouped';
            if (!map.has(gName)) {
                map.set(gName, {
                    GroupName: gName,
                    GroupType: row.GroupType || '',
                    Amount: 0,
                    IsStock: false,
                    accounts: []
                });
            }
            const g = map.get(gName);
            g.Amount = round2(g.Amount + amount);
            g.accounts.push({ ...row, Amount: amount });
        };

        for (const r of tb.rows) {
            const cls = classifyAccount(r);
            if (cls !== 'asset' && cls !== 'liability') continue;
            if (r.ClosingDebit > 0) addToGroup(assetGroupMap, r, round2(r.ClosingDebit));
            if (r.ClosingCredit > 0) addToGroup(liabGroupMap, r, round2(r.ClosingCredit));
        }

        // Add live Closing Stock valuation under "Stock In Hand" on Assets side
        if (pl.trading.closingStockTotal > 0) {
            const stockKey = 'Stock In Hand';
            if (!assetGroupMap.has(stockKey)) {
                assetGroupMap.set(stockKey, {
                    GroupName: stockKey,
                    GroupType: 'Current Asset',
                    Amount: 0,
                    IsStock: true,
                    accounts: []
                });
            }
            const sg = assetGroupMap.get(stockKey);
            sg.IsStock = true;
            sg.Amount = round2(sg.Amount + pl.trading.closingStockTotal);
            for (const cs of pl.trading.closingStock) {
                sg.accounts.push({
                    AccountID: null,
                    AccountName: cs.Label,
                    GroupName: stockKey,
                    Qty: cs.Qty,
                    Amount: cs.Amount,
                    IsStock: true
                });
            }
        }

        const assetGroups = Array.from(assetGroupMap.values());
        const liabilityGroups = Array.from(liabGroupMap.values());

        // Exact accounting identity: Opening Balance Difference balances Assets vs Capital & Liabilities
        const totalAssetBeforeBal = round2(assetGroups.reduce((s, g) => s + g.Amount, 0) + pl.netLossOnly);
        const totalLiabBeforeBal = round2(liabilityGroups.reduce((s, g) => s + g.Amount, 0) + pl.netProfitOnly);
        const rawDiff = round2(totalAssetBeforeBal - totalLiabBeforeBal);
        const openingDiffOnLiabilities = rawDiff > 0 ? rawDiff : 0;
        const openingDiffOnAssets = rawDiff < 0 ? Math.abs(rawDiff) : 0;
        const grandTotal = round2(Math.max(totalAssetBeforeBal, totalLiabBeforeBal));

        // Flat lists kept for compatibility
        const assets = assetGroups.flatMap(g => g.accounts);
        const liabilities = liabilityGroups.flatMap(g => g.accounts);

        return {
            liabilityGroups,
            assetGroups,
            liabilities,
            assets,
            netProfit: pl.netProfit,
            netProfitOnly: pl.netProfitOnly,
            netLossOnly: pl.netLossOnly,
            closingStockTotal: pl.trading.closingStockTotal,
            openingDiffOnLiabilities,
            openingDiffOnAssets,
            totalAssets: totalAssetBeforeBal,
            totalLiabilities: totalLiabBeforeBal,
            difference: rawDiff,
            grandTotal
        };
    }

    static async getStockSummary({ from, to } = {}) {
        const params = [];
        const dateConds = [];
        if (from) { params.push(from); dateConds.push(`pur."InvoiceDate" >= $${params.length}`); }
        if (to)   { params.push(to);   dateConds.push(`pur."InvoiceDate" <= $${params.length}`); }
        dateConds.push(...buildScopeConditions('pur', params));
        const qtyExpr = dateConds.length
            ? `COALESCE(SUM(CASE WHEN ${dateConds.join(' AND ')} THEN pi."Quantity" ELSE 0 END), 0)`
            : `COALESCE(SUM(pi."Quantity"), 0)`;

        const res = await getPool().query(`
            SELECT
                p."ProductID",
                p."ProductCode",
                p."ProductName",
                p."Category",
                p."Price",
                p."StockQuantity",
                ROUND((p."Price" * p."StockQuantity")::numeric, 2) AS "StockValue",
                p."IsActive",
                ${qtyExpr} AS "TotalPurchasedQty"
            FROM "Products" p
            LEFT JOIN "PurchaseInvoiceItems" pi ON pi."ProductID" = p."ProductID"
            LEFT JOIN "PurchaseInvoices" pur ON pur."PurchaseID" = pi."PurchaseID"
            GROUP BY p."ProductID"
            ORDER BY p."Category", p."ProductCode"
        `, params);

        const totalQty = res.rows.reduce((s, r) => s + Number(r.StockQuantity || 0), 0);
        const totalValue = Number(res.rows.reduce((s, r) => s + Number(r.StockValue || 0), 0).toFixed(2));
        return { rows: res.rows, totalQty, totalValue };
    }
}

module.exports = ReportModel;
