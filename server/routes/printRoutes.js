const express = require('express');
const router = express.Router();
const ReportModel = require('../models/ReportModel');
const PurchaseInvoiceModel = require('../models/PurchaseInvoiceModel');
const { PurchaseCycleModel } = require('../models/PurchaseCycleModel');
const { SalesCycleModel } = require('../models/SalesCycleModel');
const VoucherModel = require('../models/VoucherModel');
const { getCompanyHeader, sendPdf, fmtDate } = require('../reports/pdfEngine');
const T = require('../reports/reportTemplates');
const X = require('../reports/excelExporter');

const periodText = (from, to) => (from && to) ? `Period: ${fmtDate(from)} to ${fmtDate(to)}` : (to ? `As On: ${fmtDate(to)}` : 'All Dates');

async function respondDoc(res, fmt, html, filename, opts = {}) {
    if (fmt === 'html') { res.setHeader('Content-Type', 'text/html; charset=utf-8'); return res.send(html); }
    return sendPdf(res, html, filename, opts);
}

// ---- Financial Reports (PDF / HTML / Excel) ----
router.get('/ledger/:fmt', async (req, res) => {
    try {
        const { accountId, from, to } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getLedger({ accountId, from, to })]);
        if (req.params.fmt === 'excel') return X.exportLedgerExcel(res, firm, data, periodText(from, to));
        return respondDoc(res, req.params.fmt, T.buildLedgerHtml(firm, data, { from, to }), `Ledger-${data.account?.AccountCode || accountId}.pdf`);
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

router.get('/daybook/:fmt', async (req, res) => {
    try {
        const { from, to, type } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getDaybook({ from, to, type })]);
        if (req.params.fmt === 'excel') return X.exportDaybookExcel(res, firm, data, periodText(from, to));
        return respondDoc(res, req.params.fmt, T.buildDaybookHtml(firm, data, { from, to, type }), 'Daybook.pdf', { landscape: true });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/trial-balance/:fmt', async (req, res) => {
    try {
        const { from, to } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getTrialBalance({ from, to })]);
        if (req.params.fmt === 'excel') return X.exportTrialBalanceExcel(res, firm, data, periodText(from, to));
        return respondDoc(res, req.params.fmt, T.buildTrialBalanceHtml(firm, data, { from, to }), 'Trial-Balance.pdf');
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/trading-account/:fmt', async (req, res) => {
    try {
        const { from, to } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getTradingAccount({ from, to })]);
        if (req.params.fmt === 'excel') {
            const left = (data.debitItems || []).map(r => ({ label: r.AccountName, amount: r.Amount }));
            if (data.grossProfit > 0) left.push({ label: 'Gross Profit', amount: data.grossProfit, bold: true });
            const right = (data.creditItems || []).map(r => ({ label: r.AccountName, amount: r.Amount }));
            if (data.grossLoss > 0) right.push({ label: 'Gross Loss', amount: data.grossLoss, bold: true });
            return X.exportTwoSideExcel(res, firm, 'Trading Account', 'Trading Account', periodText(from, to), 'Expenses (Dr)', 'Income (Cr)', left, right, data.total, 'Trading-Account.xlsx');
        }
        return respondDoc(res, req.params.fmt, T.buildTradingHtml(firm, data, { from, to }), 'Trading-Account.pdf');
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/profit-loss/:fmt', async (req, res) => {
    try {
        const { from, to } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getProfitLoss({ from, to })]);
        if (req.params.fmt === 'excel') {
            const left = [];
            if (data.grossLoss > 0) left.push({ label: 'Trading Account (Gross Loss b/d)', amount: data.grossLoss, bold: true });
            for (const r of (data.expenses || [])) left.push({ label: r.AccountName, amount: r.Amount });
            if (data.netProfitOnly > 0) left.push({ label: 'Net Profit', amount: data.netProfitOnly, bold: true });
            const right = [];
            for (const r of (data.income || [])) right.push({ label: r.AccountName, amount: r.Amount });
            if (data.grossProfit > 0) right.push({ label: 'Trading Account (Gross Profit b/d)', amount: data.grossProfit, bold: true });
            if (data.netLossOnly > 0) right.push({ label: 'Net Loss', amount: data.netLossOnly, bold: true });
            return X.exportTwoSideExcel(res, firm, 'Profit & Loss', 'Profit & Loss Account', periodText(from, to), 'Expenses (Dr)', 'Income (Cr)', left, right, data.total, 'Profit-and-Loss.xlsx');
        }
        return respondDoc(res, req.params.fmt, T.buildProfitLossHtml(firm, data, { from, to }), 'Profit-and-Loss.pdf');
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/balance-sheet/:fmt', async (req, res) => {
    try {
        const { from, to } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getBalanceSheet({ from, to })]);
        if (req.params.fmt === 'excel') {
            const left = (data.liabilityGroups || []).map(g => ({ label: g.GroupName, amount: g.Amount, bold: true }));
            if (data.netProfitOnly > 0) left.push({ label: 'Net Profit', amount: data.netProfitOnly, bold: true });
            if (data.openingDiffOnLiabilities > 0) left.push({ label: 'Opening Balance Difference', amount: data.openingDiffOnLiabilities, bold: true });
            const right = [];
            if (data.openingDiffOnAssets > 0) right.push({ label: 'Opening Balance Difference', amount: data.openingDiffOnAssets, bold: true });
            for (const g of (data.assetGroups || [])) right.push({ label: g.GroupName, amount: g.Amount, bold: true });
            if (data.netLossOnly > 0) right.push({ label: 'Net Loss', amount: data.netLossOnly, bold: true });
            return X.exportTwoSideExcel(res, firm, 'Balance Sheet', 'Balance Sheet', periodText(from, to), 'Capital And Liability', 'Assets', left, right, data.grandTotal, 'Balance-Sheet.xlsx');
        }
        return respondDoc(res, req.params.fmt, T.buildBalanceSheetHtml(firm, data, { from, to }), 'Balance-Sheet.pdf');
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/stock-summary/:fmt', async (req, res) => {
    try {
        const { from, to } = req.query;
        const [firm, data] = await Promise.all([getCompanyHeader(), ReportModel.getStockSummary({ from, to })]);
        if (req.params.fmt === 'excel') return X.exportStockSummaryExcel(res, firm, data, periodText(from, to));
        return respondDoc(res, req.params.fmt, T.buildStockSummaryHtml(firm, data, { from, to }), 'Stock-Summary.pdf');
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// ---- GST Invoices, Returns, Other Bills & Vouchers (PDF / HTML) ----
router.get('/purchase-invoice/:id/:fmt', async (req, res) => {
    try {
        const [firm, doc] = await Promise.all([getCompanyHeader(), PurchaseInvoiceModel.getById(Number(req.params.id))]);
        if (!doc) return res.status(404).json({ success: false, message: 'Purchase invoice not found' });
        return respondDoc(res, req.params.fmt, T.buildTradeDocHtml(firm, doc, { title: 'Purchase Invoice', docNoKey: 'InvoiceNo', dateKey: 'InvoiceDate', partyLabel: 'Supplier', partyNameKey: 'SupplierName' }), `${doc.InvoiceNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/purchase-return/:id/:fmt', async (req, res) => {
    try {
        const [firm, doc] = await Promise.all([getCompanyHeader(), PurchaseCycleModel.getReturnById(Number(req.params.id))]);
        if (!doc) return res.status(404).json({ success: false, message: 'Purchase return not found' });
        return respondDoc(res, req.params.fmt, T.buildTradeDocHtml(firm, doc, { title: 'Debit Note (Purchase Return)', docNoKey: 'ReturnNo', dateKey: 'ReturnDate', partyLabel: 'Supplier', partyNameKey: 'SupplierName', qtyKey: 'ReturnQty' }), `${doc.ReturnNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/other-purchase/:id/:fmt', async (req, res) => {
    try {
        const [firm, doc] = await Promise.all([getCompanyHeader(), PurchaseCycleModel.getOtherPurchaseById(Number(req.params.id))]);
        if (!doc) return res.status(404).json({ success: false, message: 'Other purchase bill not found' });
        return respondDoc(res, req.params.fmt, T.buildTradeDocHtml(firm, doc, { title: 'Other Purchase Bill', docNoKey: 'BillNo', dateKey: 'BillDate', partyLabel: 'Vendor / Supplier', partyNameKey: 'SupplierName', isNonTrading: true }), `${doc.BillNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/sales-invoice/:id/:fmt', async (req, res) => {
    try {
        const [firm, doc] = await Promise.all([getCompanyHeader(), SalesCycleModel.getInvoiceById(Number(req.params.id))]);
        if (!doc) return res.status(404).json({ success: false, message: 'Sales invoice not found' });
        return respondDoc(res, req.params.fmt, T.buildTradeDocHtml(firm, doc, { title: 'Tax Invoice', docNoKey: 'InvoiceNo', dateKey: 'InvoiceDate', partyLabel: 'Buyer / Customer', partyNameKey: 'CustomerName' }), `${doc.InvoiceNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/sales-return/:id/:fmt', async (req, res) => {
    try {
        const [firm, doc] = await Promise.all([getCompanyHeader(), SalesCycleModel.getReturnById(Number(req.params.id))]);
        if (!doc) return res.status(404).json({ success: false, message: 'Sales return not found' });
        return respondDoc(res, req.params.fmt, T.buildTradeDocHtml(firm, doc, { title: 'Credit Note (Sales Return)', docNoKey: 'ReturnNo', dateKey: 'ReturnDate', partyLabel: 'Customer', partyNameKey: 'CustomerName', qtyKey: 'ReturnQty' }), `${doc.ReturnNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/other-sales/:id/:fmt', async (req, res) => {
    try {
        const [firm, doc] = await Promise.all([getCompanyHeader(), SalesCycleModel.getOtherSaleById(Number(req.params.id))]);
        if (!doc) return res.status(404).json({ success: false, message: 'Other sales bill not found' });
        return respondDoc(res, req.params.fmt, T.buildTradeDocHtml(firm, doc, { title: 'Tax Invoice (Service / Other)', docNoKey: 'BillNo', dateKey: 'BillDate', partyLabel: 'Customer', partyNameKey: 'CustomerName', isNonTrading: true }), `${doc.BillNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/voucher/:id/:fmt', async (req, res) => {
    try {
        const [firm, v] = await Promise.all([getCompanyHeader(), VoucherModel.getById(Number(req.params.id))]);
        if (!v) return res.status(404).json({ success: false, message: 'Voucher not found' });
        return respondDoc(res, req.params.fmt, T.buildVoucherHtml(firm, v), `${v.VoucherNo}.pdf`);
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
