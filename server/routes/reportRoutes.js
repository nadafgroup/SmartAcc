const express = require('express');
const router = express.Router();
const ReportModel = require('../models/ReportModel');
const { getPool } = require('../config/database');

const BI_VIEWS = {
    'daybook': 'vw_bi_daybook',
    'trial-balance': 'vw_bi_trial_balance',
    'profit-loss': 'vw_bi_profit_loss',
    'balance-sheet': 'vw_bi_balance_sheet',
    'stock-summary': 'vw_bi_stock_summary',
    'purchases': 'vw_bi_purchases',
    'accounts': 'vw_bi_dim_accounts'
};

function toCsv(rows) {
    if (!rows || rows.length === 0) return '';
    const cols = Object.keys(rows[0]);
    const esc = (v) => {
        if (v === null || v === undefined) return '';
        const s = v instanceof Date ? v.toISOString().slice(0, 10) : String(v);
        return /[",\n\r]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
    };
    return [cols.join(','), ...rows.map((r) => cols.map((c) => esc(r[c])).join(','))].join('\r\n');
}

router.get('/export/:report', async (req, res) => {
    try {
        const viewName = BI_VIEWS[req.params.report];
        if (!viewName) {
            return res.status(404).json({ success: false, message: `Unknown BI report "${req.params.report}". Available: ${Object.keys(BI_VIEWS).join(', ')}` });
        }
        const result = await getPool().query(`SELECT * FROM "${viewName}"`);
        const format = String(req.query.format || 'csv').toLowerCase();
        if (format === 'json') {
            return res.json({ success: true, report: req.params.report, view: viewName, count: result.rows.length, data: result.rows });
        }
        const csv = toCsv(result.rows);
        res.setHeader('Content-Type', 'text/csv; charset=utf-8');
        res.setHeader('Content-Disposition', `attachment; filename="AccSmart-${req.params.report}.csv"`);
        res.send(csv);
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/bi-views', async (req, res) => {
    try {
        const list = [];
        for (const [key, view] of Object.entries(BI_VIEWS)) {
            const cnt = await getPool().query(`SELECT COUNT(*) AS cnt FROM "${view}"`);
            list.push({ key, view, rows: cnt.rows[0].cnt, csvUrl: `/api/reports/export/${key}?format=csv`, jsonUrl: `/api/reports/export/${key}?format=json` });
        }
        res.json({ success: true, data: list });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/dashboard-stats', async (req, res) => {
    try {
        const data = await ReportModel.getDashboardStats();
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/daybook', async (req, res) => {
    try {
        const data = await ReportModel.getDaybook({ from: req.query.from, to: req.query.to, type: req.query.type });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/ledger', async (req, res) => {
    try {
        const data = await ReportModel.getLedger({ accountId: req.query.accountId, from: req.query.from, to: req.query.to });
        res.json({ success: true, data });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

router.get('/trial-balance', async (req, res) => {
    try {
        const data = await ReportModel.getTrialBalance({ from: req.query.from, to: req.query.to });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/trading-account', async (req, res) => {
    try {
        const data = await ReportModel.getTradingAccount({ from: req.query.from, to: req.query.to });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/profit-loss', async (req, res) => {
    try {
        const data = await ReportModel.getProfitLoss({ from: req.query.from, to: req.query.to });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/balance-sheet', async (req, res) => {
    try {
        const data = await ReportModel.getBalanceSheet({ from: req.query.from, to: req.query.to, asOf: req.query.asOf });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/stock-summary', async (req, res) => {
    try {
        const data = await ReportModel.getStockSummary({ from: req.query.from, to: req.query.to });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

module.exports = router;
