const PDFDocument = require('pdfkit');
const { fmtAmt, fmtDate, amountInWordsINR } = require('./pdfEngine');

const NAVY = '#0f2447';
const TEAL = '#0f766e';
const BORDER = '#cbd5e1';
const STRIPE = '#f8fafc';
const TOT_BG = '#e2e8f0';
const MUTED = '#475569';

function createDoc(res, filename, { landscape = false } = {}) {
    const doc = new PDFDocument({
        size: 'A4',
        layout: landscape ? 'landscape' : 'portrait',
        margin: 28,
        bufferPages: true
    });
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', `inline; filename="${filename}"`);
    doc.pipe(res);
    return doc;
}

function drawLetterhead(doc, firm, title, subtitle) {
    const left = doc.page.margins.left;
    const width = doc.page.width - doc.page.margins.left - doc.page.margins.right;
    const y = doc.y;

    doc.font('Helvetica-Bold').fontSize(14).fillColor(NAVY).text(firm.name || 'BizNex ERP', left, y, { width: width * 0.62 });
    const afterName = doc.y;
    const info = [firm.address, firm.mobile ? `Mob: ${firm.mobile}` : '', firm.email ? `Email: ${firm.email}` : ''].filter(Boolean).join('  |  ');
    if (info) {
        doc.font('Helvetica').fontSize(8).fillColor(MUTED).text(info, left, afterName + 1, { width: width * 0.62 });
    }

    doc.font('Helvetica-Bold').fontSize(11).fillColor(TEAL).text(String(title).toUpperCase(), left + width * 0.62, y, { width: width * 0.38, align: 'right' });
    if (subtitle) {
        doc.font('Helvetica').fontSize(8).fillColor(MUTED).text(subtitle, left + width * 0.62, y + 15, { width: width * 0.38, align: 'right' });
    }

    const lineY = Math.max(doc.y, y + 32) + 4;
    doc.moveTo(left, lineY).lineTo(left + width, lineY).lineWidth(1.5).strokeColor(TEAL).stroke();
    doc.y = lineY + 10;
    return { left, width };
}

function addFooters(doc) {
    const range = doc.bufferedPageRange();
    for (let i = range.start; i < range.start + range.count; i++) {
        doc.switchToPage(i);
        const y = doc.page.height - 22;
        doc.font('Helvetica').fontSize(7).fillColor(MUTED)
            .text(`BizNex ERP  |  Page ${i + 1} of ${range.count}`, doc.page.margins.left, y, {
                width: doc.page.width - doc.page.margins.left - doc.page.margins.right,
                align: 'center'
            });
    }
}

function drawTable(doc, headers, rows, colWidths, aligns = [], totalRow = null) {
    const left = doc.page.margins.left;
    const maxY = doc.page.height - 38;
    const rowH = 17;

    const renderHeader = () => {
        let x = left;
        const y = doc.y;
        doc.rect(left, y, colWidths.reduce((a, b) => a + b, 0), rowH).fill(NAVY);
        headers.forEach((h, i) => {
            doc.font('Helvetica-Bold').fontSize(7.5).fillColor('#ffffff')
                .text(String(h), x + 4, y + 5, { width: colWidths[i] - 8, align: aligns[i] || 'left', ellipsis: true, lineBreak: false });
            x += colWidths[i];
        });
        doc.y = y + rowH;
    };

    renderHeader();

    rows.forEach((r, idx) => {
        if (doc.y + rowH > maxY) {
            doc.addPage();
            doc.y = doc.page.margins.top;
            renderHeader();
        }
        const y = doc.y;
        const totalW = colWidths.reduce((a, b) => a + b, 0);
        const isBold = Boolean(r._bold);
        const bg = r._bg || (idx % 2 === 1 ? STRIPE : '#ffffff');
        const cells = Array.isArray(r) ? r : r.cells;

        doc.rect(left, y, totalW, rowH).fill(bg);
        let x = left;
        cells.forEach((val, i) => {
            doc.rect(x, y, colWidths[i], rowH).lineWidth(0.4).strokeColor(BORDER).stroke();
            doc.font(isBold ? 'Helvetica-Bold' : 'Helvetica').fontSize(7.5).fillColor(r._color || '#0f172a')
                .text(String(val ?? ''), x + 4, y + 5, { width: colWidths[i] - 8, align: aligns[i] || 'left', ellipsis: true, lineBreak: false });
            x += colWidths[i];
        });
        doc.y = y + rowH;
    });

    if (totalRow) {
        if (doc.y + rowH > maxY) {
            doc.addPage();
            doc.y = doc.page.margins.top;
        }
        const y = doc.y;
        const totalW = colWidths.reduce((a, b) => a + b, 0);
        doc.rect(left, y, totalW, rowH + 2).fill(TOT_BG);
        let x = left;
        totalRow.forEach((val, i) => {
            doc.rect(x, y, colWidths[i], rowH + 2).lineWidth(0.6).strokeColor(NAVY).stroke();
            doc.font('Helvetica-Bold').fontSize(8).fillColor(NAVY)
                .text(String(val ?? ''), x + 4, y + 5, { width: colWidths[i] - 8, align: aligns[i] || 'left', ellipsis: true, lineBreak: false });
            x += colWidths[i];
        });
        doc.y = y + rowH + 2;
    }
}

function periodText(from, to) {
    if (from && to) return `Period: ${fmtDate(from)} to ${fmtDate(to)}`;
    if (to) return `As On: ${fmtDate(to)}`;
    if (from) return `From: ${fmtDate(from)}`;
    return 'All Dates';
}

function streamLedgerPdf(res, firm, data, { from, to }) {
    const doc = createDoc(res, `Ledger-${data.account?.AccountCode || 'report'}.pdf`);
    const { width } = drawLetterhead(doc, firm, 'Account Ledger', periodText(from, to));
    doc.font('Helvetica-Bold').fontSize(9).fillColor(NAVY)
        .text(`${data.account?.AccountName || ''} (${data.account?.AccountCode || ''})   |   Opening: Rs. ${fmtAmt(data.openingBalance)} ${data.openingType}   |   Closing: Rs. ${fmtAmt(data.closingBalance)} ${data.closingType}`);
    doc.moveDown(0.5);
    const cols = [58, 86, 58, width - 58 - 86 - 58 - 66 - 66 - 78, 66, 66, 78];
    const rows = [
        { cells: ['', '', '', 'Opening Balance', '', '', `${fmtAmt(data.openingBalance)} ${data.openingType}`], _bold: true, _bg: '#f1f5f9' },
        ...(data.rows || []).map(r => [
            fmtDate(r.VoucherDate), r.VoucherNo, r.VoucherType, r.Narration || '-',
            Number(r.DebitAmount) > 0 ? fmtAmt(r.DebitAmount) : '-',
            Number(r.CreditAmount) > 0 ? fmtAmt(r.CreditAmount) : '-',
            `${fmtAmt(r.RunningBalance)} ${r.RunningType}`
        ])
    ];
    drawTable(doc, ['Date', 'Voucher No', 'Type', 'Narration', 'Debit', 'Credit', 'Balance'], rows, cols,
        ['left', 'left', 'left', 'left', 'right', 'right', 'right'],
        ['', '', '', 'Closing Totals', fmtAmt(data.totalDebit), fmtAmt(data.totalCredit), `${fmtAmt(data.closingBalance)} ${data.closingType}`]);
    addFooters(doc); doc.end();
}

function streamDaybookPdf(res, firm, data, { from, to, type }) {
    const doc = createDoc(res, 'Daybook.pdf', { landscape: true });
    const sub = `${periodText(from, to)}${type ? ' | ' + type : ''}`;
    const { width } = drawLetterhead(doc, firm, 'Daily Day Book', sub);
    const fixed = 58 + 90 + 62 + 125 + 100 + 70 + 70;
    const cols = [58, 90, 62, 125, 100, Math.max(80, width - fixed), 70, 70];
    const rows = (data.rows || []).map(r => [
        fmtDate(r.VoucherDate), r.VoucherNo, r.VoucherType, r.AccountName, r.GroupName || '-',
        r.LineNarration || r.VoucherNarration || '-',
        Number(r.DebitAmount) > 0 ? fmtAmt(r.DebitAmount) : '-',
        Number(r.CreditAmount) > 0 ? fmtAmt(r.CreditAmount) : '-'
    ]);
    drawTable(doc, ['Date', 'Voucher No', 'Type', 'Account', 'Group', 'Narration', 'Debit', 'Credit'], rows, cols,
        ['left', 'left', 'left', 'left', 'left', 'left', 'right', 'right'],
        ['', '', '', '', '', 'Grand Total', fmtAmt(data.totalDebit), fmtAmt(data.totalCredit)]);
    addFooters(doc); doc.end();
}

function streamTrialBalancePdf(res, firm, data, { from, to }) {
    const doc = createDoc(res, 'Trial-Balance.pdf');
    const { width } = drawLetterhead(doc, firm, 'Trial Balance', periodText(from, to));
    const cols = [width - 200, 100, 100];
    const rows = [];
    for (const g of (data.groups || [])) {
        rows.push({ cells: [`${g.GroupName} (${g.accounts.length})`, fmtAmt(g.ClosingDebit), fmtAmt(g.ClosingCredit)], _bold: true, _bg: '#f1f5f9' });
        for (const a of g.accounts) {
            rows.push({ cells: [`   - ${a.AccountName} (${a.AccountCode})`, fmtAmt(a.ClosingDebit), fmtAmt(a.ClosingCredit)] });
        }
    }
    if (data.difference !== 0) {
        rows.push({
            cells: ['Opening Balance Difference', data.difference < 0 ? fmtAmt(-data.difference) : '0.00', data.difference > 0 ? fmtAmt(data.difference) : '0.00'],
            _bold: true, _bg: '#fef2f2', _color: '#b91c1c'
        });
    }
    const grand = Math.max(Number(data.totalClosingDebit || 0), Number(data.totalClosingCredit || 0));
    drawTable(doc, ['Group / Account', 'Debit (Rs.)', 'Credit (Rs.)'], rows, cols, ['left', 'right', 'right'],
        ['Total', fmtAmt(grand), fmtAmt(grand)]);
    addFooters(doc); doc.end();
}

function streamTwoSidePdf(res, firm, title, filename, leftTitle, rightTitle, leftRows, rightRows, total, { from, to }) {
    const doc = createDoc(res, filename);
    const { width } = drawLetterhead(doc, firm, title, periodText(from, to));
    const half = width / 2;
    const cols = [half - 84, 84, half - 84, 84];
    const len = Math.max(leftRows.length, rightRows.length, 1);
    const rows = [];
    for (let i = 0; i < len; i++) {
        const l = leftRows[i];
        const r = rightRows[i];
        rows.push({
            cells: [l ? l.label : '', l ? fmtAmt(l.amount) : '', r ? r.label : '', r ? fmtAmt(r.amount) : ''],
            _bold: Boolean(l?.bold || r?.bold)
        });
    }
    drawTable(doc, [leftTitle, 'Amount (Rs.)', rightTitle, 'Amount (Rs.)'], rows, cols,
        ['left', 'right', 'left', 'right'],
        ['Total', fmtAmt(total), 'Total', fmtAmt(total)]);
    addFooters(doc); doc.end();
}

function streamStockSummaryPdf(res, firm, data, { from, to }) {
    const doc = createDoc(res, 'Stock-Summary.pdf');
    const { width } = drawLetterhead(doc, firm, 'Inventory Stock Summary', periodText(from, to));
    doc.font('Helvetica-Bold').fontSize(9).fillColor(NAVY)
        .text(`Total Products: ${(data.rows || []).length}   |   Total Stock Qty: ${data.totalQty}   |   Total Valuation: Rs. ${fmtAmt(data.totalValue)}`);
    doc.moveDown(0.5);
    const fixed = 58 + 78 + 60 + 56 + 56 + 78;
    const cols = [58, Math.max(90, width - fixed), 78, 60, 56, 56, 78];
    const rows = (data.rows || []).map(r => [
        r.ProductCode, r.ProductName, r.Category || '-', fmtAmt(r.Price),
        r.TotalPurchasedQty, r.StockQuantity, fmtAmt(r.StockValue)
    ]);
    drawTable(doc, ['Code', 'Product Name', 'Category', 'Rate', 'Pur. Qty', 'Stock', 'Value (Rs.)'], rows, cols,
        ['left', 'left', 'left', 'right', 'right', 'right', 'right'],
        ['', '', '', '', 'Total', String(data.totalQty), fmtAmt(data.totalValue)]);
    addFooters(doc); doc.end();
}

function streamTradeDocPdf(res, firm, d, { title, docNoKey, dateKey, partyLabel, partyNameKey, qtyKey = 'Quantity', isNonTrading = false }) {
    const doc = createDoc(res, `${d[docNoKey]}.pdf`);
    const { width } = drawLetterhead(doc, firm, title, `${d[docNoKey]} | ${fmtDate(d[dateKey])}`);
    doc.font('Helvetica-Bold').fontSize(9).fillColor(NAVY).text(`${partyLabel}: ${d[partyNameKey] || ''}`);
    const meta = [d.GSTNo ? `GSTIN: ${d.GSTNo}` : '', d.Location ? `Location: ${d.Location}` : '', `Type: ${d.PartyType || 'Local'}`, `Mode: ${d.PaymentMode || 'Credit'}`, `RCM: ${d.RCM || 'NO'}`].filter(Boolean).join('  |  ');
    doc.font('Helvetica').fontSize(8).fillColor(MUTED).text(meta);
    if (d.EInvoiceIRN) doc.text(`IRN: ${d.EInvoiceIRN}`);
    if (d.EWayBillNo) doc.text(`E-Way Bill No: ${d.EWayBillNo}`);
    doc.moveDown(0.5);

    const fixed = isNonTrading ? (28 + 46 + 60 + 54 + 44 + 60 + 74) : (28 + 44 + 38 + 56 + 50 + 40 + 56 + 70);
    const cols = isNonTrading
        ? [28, Math.max(100, width - fixed), 46, 60, 54, 44, 60, 74]
        : [28, Math.max(90, width - fixed), 44, 38, 56, 50, 40, 56, 70];
    const rows = (d.items || []).map((it, i) => {
        const desc = isNonTrading ? (it.Description || it.ExpenseAccountName || it.IncomeAccountName || '') : `${it.ProductName || ''}${it.BatchNo ? ' [Batch ' + it.BatchNo + ']' : ''}`;
        const taxPct = Number(it.TaxPercent || (Number(it.SGSTPercent || 0) + Number(it.CGSTPercent || 0) + Number(it.IGSTPercent || 0)));
        if (isNonTrading) {
            return [i + 1, desc, Number(it[qtyKey] ?? it.Quantity ?? 0), fmtAmt(it.Rate), fmtAmt(it.DiscountAmount || 0), `${taxPct}%`, fmtAmt(it.TaxAmount || 0), fmtAmt(it.LineTotal || 0)];
        }
        return [i + 1, desc, Number(it[qtyKey] ?? it.Quantity ?? 0), Number(it.FreeQty || 0) || '-', fmtAmt(it.Rate), fmtAmt(it.DiscountAmount || 0), `${taxPct}%`, fmtAmt(it.TaxAmount || 0), fmtAmt(it.LineTotal || 0)];
    });
    const headers = isNonTrading
        ? ['#', 'Description / Product', 'Qty', 'Rate', 'Disc.', 'GST%', 'Tax', 'Amount']
        : ['#', 'Description / Product', 'Qty', 'Free', 'Rate', 'Disc.', 'GST%', 'Tax', 'Amount'];
    const aligns = isNonTrading
        ? ['center', 'left', 'right', 'right', 'right', 'right', 'right', 'right']
        : ['center', 'left', 'right', 'right', 'right', 'right', 'right', 'right', 'right'];
    const totals = isNonTrading
        ? ['', 'Net Bill Amount', '', '', '', '', fmtAmt(d.TaxAmount), `Rs. ${fmtAmt(d.NetAmount)}`]
        : ['', 'Net Bill Amount', '', '', '', '', '', fmtAmt(d.TaxAmount), `Rs. ${fmtAmt(d.NetAmount)}`];
    drawTable(doc, headers, rows, cols, aligns, totals);
    doc.moveDown(0.6);
    doc.font('Helvetica').fontSize(8).fillColor(NAVY)
        .text(`Taxable: Rs. ${fmtAmt(d.SubTotal)}   |   SGST: Rs. ${fmtAmt(d.SGSTAmount)}   |   CGST: Rs. ${fmtAmt(d.CGSTAmount)}   |   IGST: Rs. ${fmtAmt(d.IGSTAmount)}   |   Round Off: Rs. ${fmtAmt(d.RoundOff)}`);
    doc.font('Helvetica-Bold').fontSize(8.5).text(`Amount in Words: ${amountInWordsINR(d.NetAmount)}`);
    addFooters(doc); doc.end();
}

function streamVoucherPdf(res, firm, v) {
    const doc = createDoc(res, `${v.VoucherNo}.pdf`);
    const { width } = drawLetterhead(doc, firm, `${v.VoucherType} Voucher`, `${v.VoucherNo} | ${fmtDate(v.VoucherDate)}`);
    if (v.Narration) { doc.font('Helvetica').fontSize(8.5).fillColor(MUTED).text(`Narration: ${v.Narration}`); doc.moveDown(0.4); }
    const fixed = 28 + 100 + 82 + 82;
    const cols = [28, Math.max(120, width - fixed), 100, 82, 82];
    const rows = (v.lines || []).map((l, i) => [
        i + 1, `${l.AccountName} (${l.AccountCode})`, l.GroupName || '-',
        Number(l.DebitAmount) > 0 ? fmtAmt(l.DebitAmount) : '-',
        Number(l.CreditAmount) > 0 ? fmtAmt(l.CreditAmount) : '-'
    ]);
    drawTable(doc, ['#', 'Account Name', 'Group', 'Debit (Rs.)', 'Credit (Rs.)'], rows, cols,
        ['center', 'left', 'left', 'right', 'right'],
        ['', 'Total', '', fmtAmt(v.TotalDebit), fmtAmt(v.TotalCredit)]);
    doc.moveDown(0.6);
    doc.font('Helvetica-Bold').fontSize(8.5).fillColor(NAVY).text(`Amount in Words: ${amountInWordsINR(v.TotalDebit)}`);
    addFooters(doc); doc.end();
}

module.exports = {
    streamLedgerPdf,
    streamDaybookPdf,
    streamTrialBalancePdf,
    streamTwoSidePdf,
    streamStockSummaryPdf,
    streamTradeDocPdf,
    streamVoucherPdf
};
