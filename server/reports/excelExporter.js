const ExcelJS = require('exceljs');

const CURR_FMT = '₹#,##0.00';
const HEADER_FILL = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF0F2447' } };
const SUB_FILL = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE2E8F0' } };
const GROUP_FILL = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF1F5F9' } };
const WHITE_BOLD = { bold: true, color: { argb: 'FFFFFFFF' }, size: 11 };
const THIN_BORDER = {
    top: { style: 'thin', color: { argb: 'FFCBD5E1' } },
    left: { style: 'thin', color: { argb: 'FFCBD5E1' } },
    bottom: { style: 'thin', color: { argb: 'FFCBD5E1' } },
    right: { style: 'thin', color: { argb: 'FFCBD5E1' } }
};

function styleHeader(ws, title, subtitle, colCount) {
    ws.mergeCells(1, 1, 1, colCount);
    const t = ws.getCell(1, 1);
    t.value = title;
    t.font = { bold: true, size: 14, color: { argb: 'FF0F2447' } };
    ws.mergeCells(2, 1, 2, colCount);
    const s = ws.getCell(2, 1);
    s.value = subtitle;
    s.font = { size: 10, color: { argb: 'FF475569' } };
    ws.addRow([]);
}

function addTableHeader(ws, labels) {
    const r = ws.addRow(labels);
    r.eachCell((cell) => {
        cell.fill = HEADER_FILL;
        cell.font = WHITE_BOLD;
        cell.border = THIN_BORDER;
    });
    return r;
}

function applyBorders(row, currencyCols = []) {
    row.eachCell((cell, colNumber) => {
        cell.border = THIN_BORDER;
        if (currencyCols.includes(colNumber)) cell.numFmt = CURR_FMT;
    });
}

async function sendWorkbook(res, wb, filename) {
    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', `attachment; filename="${filename}"`);
    await wb.xlsx.write(res);
    res.end();
}

async function exportLedgerExcel(res, firm, data, subtitle) {
    const wb = new ExcelJS.Workbook();
    const ws = wb.addWorksheet('Account Ledger');
    styleHeader(ws, `${firm.name} — Account Ledger (${data.account?.AccountName || ''})`, subtitle, 7);
    addTableHeader(ws, ['Date', 'Voucher No', 'Type', 'Narration', 'Debit', 'Credit', 'Balance']);
    const op = ws.addRow(['', '', '', `Opening Balance (${data.openingType})`, 0, 0, data.openingBalance]);
    op.font = { bold: true }; op.fill = GROUP_FILL; applyBorders(op, [5, 6, 7]);
    for (const r of (data.rows || [])) {
        const row = ws.addRow([r.VoucherDate, r.VoucherNo, r.VoucherType, r.Narration || '', Number(r.DebitAmount || 0), Number(r.CreditAmount || 0), `${Number(r.RunningBalance || 0).toFixed(2)} ${r.RunningType}`]);
        applyBorders(row, [5, 6]);
    }
    const tot = ws.addRow(['', '', '', `Closing Totals (${data.closingType})`, data.totalDebit, data.totalCredit, data.closingBalance]);
    tot.font = { bold: true }; tot.fill = SUB_FILL; applyBorders(tot, [5, 6, 7]);
    ws.columns = [{ width: 13 }, { width: 20 }, { width: 15 }, { width: 38 }, { width: 15 }, { width: 15 }, { width: 18 }];
    await sendWorkbook(res, wb, `Ledger-${(data.account?.AccountCode || 'report')}.xlsx`);
}

async function exportDaybookExcel(res, firm, data, subtitle) {
    const wb = new ExcelJS.Workbook();
    const ws = wb.addWorksheet('Daybook');
    styleHeader(ws, `${firm.name} — Daily Day Book`, subtitle, 8);
    addTableHeader(ws, ['Date', 'Voucher No', 'Type', 'Account', 'Group', 'Narration', 'Debit', 'Credit']);
    for (const r of (data.rows || [])) {
        const row = ws.addRow([r.VoucherDate, r.VoucherNo, r.VoucherType, r.AccountName, r.GroupName || '', r.LineNarration || r.VoucherNarration || '', Number(r.DebitAmount || 0), Number(r.CreditAmount || 0)]);
        applyBorders(row, [7, 8]);
    }
    const tot = ws.addRow(['', '', '', '', '', 'Grand Total', data.totalDebit, data.totalCredit]);
    tot.font = { bold: true }; tot.fill = SUB_FILL; applyBorders(tot, [7, 8]);
    ws.columns = [{ width: 13 }, { width: 20 }, { width: 15 }, { width: 28 }, { width: 22 }, { width: 30 }, { width: 15 }, { width: 15 }];
    await sendWorkbook(res, wb, 'Daybook.xlsx');
}

async function exportTrialBalanceExcel(res, firm, data, subtitle) {
    const wb = new ExcelJS.Workbook();
    const ws = wb.addWorksheet('Trial Balance');
    styleHeader(ws, `${firm.name} — Trial Balance (Grouped)`, subtitle, 3);
    addTableHeader(ws, ['Group / Account', 'Debit', 'Credit']);
    for (const g of (data.groups || [])) {
        const gr = ws.addRow([g.GroupName, g.ClosingDebit, g.ClosingCredit]);
        gr.font = { bold: true }; gr.fill = GROUP_FILL; applyBorders(gr, [2, 3]);
        for (const a of g.accounts) {
            const ar = ws.addRow([`   ${a.AccountName} (${a.AccountCode})`, a.ClosingDebit, a.ClosingCredit]);
            applyBorders(ar, [2, 3]);
        }
    }
    if (data.difference !== 0) {
        const dr = ws.addRow(['Opening Balance Difference', data.difference < 0 ? -data.difference : 0, data.difference > 0 ? data.difference : 0]);
        dr.font = { bold: true, color: { argb: 'FFB91C1C' } }; applyBorders(dr, [2, 3]);
    }
    const grand = Math.max(data.totalClosingDebit, data.totalClosingCredit);
    const tot = ws.addRow(['Total', grand, grand]);
    tot.font = { bold: true }; tot.fill = SUB_FILL; applyBorders(tot, [2, 3]);
    ws.columns = [{ width: 46 }, { width: 18 }, { width: 18 }];
    await sendWorkbook(res, wb, 'Trial-Balance.xlsx');
}

async function exportTwoSideExcel(res, firm, sheetName, title, subtitle, leftLabel, rightLabel, leftRows, rightRows, total, filename) {
    const wb = new ExcelJS.Workbook();
    const ws = wb.addWorksheet(sheetName);
    styleHeader(ws, `${firm.name} — ${title}`, subtitle, 4);
    addTableHeader(ws, [leftLabel, 'Amount', rightLabel, 'Amount']);
    const len = Math.max(leftRows.length, rightRows.length, 1);
    for (let i = 0; i < len; i++) {
        const l = leftRows[i];
        const r = rightRows[i];
        const row = ws.addRow([l ? l.label : '', l ? l.amount : '', r ? r.label : '', r ? r.amount : '']);
        if (l?.bold) { row.getCell(1).font = { bold: true }; row.getCell(2).font = { bold: true }; }
        if (r?.bold) { row.getCell(3).font = { bold: true }; row.getCell(4).font = { bold: true }; }
        applyBorders(row, [2, 4]);
    }
    const tot = ws.addRow(['Total', total, 'Total', total]);
    tot.font = { bold: true }; tot.fill = SUB_FILL; applyBorders(tot, [2, 4]);
    ws.columns = [{ width: 38 }, { width: 16 }, { width: 38 }, { width: 16 }];
    await sendWorkbook(res, wb, filename);
}

async function exportStockSummaryExcel(res, firm, data, subtitle) {
    const wb = new ExcelJS.Workbook();
    const ws = wb.addWorksheet('Stock Summary');
    styleHeader(ws, `${firm.name} — Inventory Stock Summary`, subtitle, 7);
    addTableHeader(ws, ['Code', 'Product Name', 'Category', 'Rate', 'Purchased Qty', 'Current Stock', 'Stock Value']);
    for (const r of (data.rows || [])) {
        const row = ws.addRow([r.ProductCode, r.ProductName, r.Category || '', Number(r.Price || 0), Number(r.TotalPurchasedQty || 0), Number(r.StockQuantity || 0), Number(r.StockValue || 0)]);
        applyBorders(row, [4, 7]);
    }
    const tot = ws.addRow(['', '', '', '', 'Grand Total', data.totalQty, data.totalValue]);
    tot.font = { bold: true }; tot.fill = SUB_FILL; applyBorders(tot, [7]);
    ws.columns = [{ width: 14 }, { width: 32 }, { width: 18 }, { width: 14 }, { width: 15 }, { width: 15 }, { width: 18 }];
    await sendWorkbook(res, wb, 'Stock-Summary.xlsx');
}

module.exports = {
    exportLedgerExcel,
    exportDaybookExcel,
    exportTrialBalanceExcel,
    exportTwoSideExcel,
    exportStockSummaryExcel
};
