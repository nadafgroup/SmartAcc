const { esc, fmtAmt, fmtDate, amountInWordsINR, wrapPage } = require('./pdfEngine');

const periodLabel = (from, to) => {
    if (from && to) return `Period: ${fmtDate(from)} to ${fmtDate(to)}`;
    if (to) return `As On: ${fmtDate(to)}`;
    if (from) return `From: ${fmtDate(from)}`;
    return 'All Dates';
};

// =========================================================================
// 1. ACCOUNT LEDGER
// =========================================================================
function buildLedgerHtml(firm, data, { from, to }) {
    const acc = data.account || {};
    const body = `
      <div class="meta-grid">
        <div class="meta-box">
          <h6>Account Details</h6>
          <div class="meta-line"><strong>${esc(acc.AccountName)}</strong> (${esc(acc.AccountCode)})</div>
          <div class="meta-line muted">${esc(acc.GroupName || '')} ${acc.City ? '· ' + esc(acc.City) : ''} ${acc.GSTIN ? '· GSTIN: ' + esc(acc.GSTIN) : ''}</div>
        </div>
        <div class="meta-box">
          <h6>Summary</h6>
          <div class="meta-line">Opening: <strong>₹${fmtAmt(data.openingBalance)} ${esc(data.openingType)}</strong></div>
          <div class="meta-line">Closing: <strong>₹${fmtAmt(data.closingBalance)} ${esc(data.closingType)}</strong></div>
        </div>
      </div>
      <table>
        <thead>
          <tr>
            <th style="width:78px">Date</th>
            <th style="width:118px">Voucher No</th>
            <th style="width:82px">Type</th>
            <th>Particulars / Narration</th>
            <th class="r" style="width:92px">Debit (₹)</th>
            <th class="r" style="width:92px">Credit (₹)</th>
            <th class="r" style="width:112px">Balance (₹)</th>
          </tr>
        </thead>
        <tbody>
          <tr class="grp-row">
            <td colspan="6">Opening Balance</td>
            <td class="r">${fmtAmt(data.openingBalance)} ${esc(data.openingType)}</td>
          </tr>
          ${(data.rows || []).map(r => `
            <tr>
              <td>${fmtDate(r.VoucherDate)}</td>
              <td class="b">${esc(r.VoucherNo)}</td>
              <td>${esc(r.VoucherType)}</td>
              <td>${esc(r.Narration || '-')}</td>
              <td class="r">${Number(r.DebitAmount) > 0 ? fmtAmt(r.DebitAmount) : '-'}</td>
              <td class="r">${Number(r.CreditAmount) > 0 ? fmtAmt(r.CreditAmount) : '-'}</td>
              <td class="r b">${fmtAmt(r.RunningBalance)} ${esc(r.RunningType)}</td>
            </tr>
          `).join('')}
          ${(data.rows || []).length === 0 ? '<tr><td colspan="7" class="c muted">No transactions in selected period.</td></tr>' : ''}
        </tbody>
        <tfoot>
          <tr>
            <td colspan="4" class="r">Closing Totals:</td>
            <td class="r">₹${fmtAmt(data.totalDebit)}</td>
            <td class="r">₹${fmtAmt(data.totalCredit)}</td>
            <td class="r">₹${fmtAmt(data.closingBalance)} ${esc(data.closingType)}</td>
          </tr>
        </tfoot>
      </table>`;
    return wrapPage(firm, 'Account Ledger', periodLabel(from, to), body);
}

// =========================================================================
// 2. DAYBOOK
// =========================================================================
function buildDaybookHtml(firm, data, { from, to, type }) {
    const sub = `${periodLabel(from, to)}${type ? ' | Type: ' + type : ''}`;
    const body = `
      <table>
        <thead>
          <tr>
            <th style="width:74px">Date</th>
            <th style="width:112px">Voucher No</th>
            <th style="width:80px">Type</th>
            <th>Account</th>
            <th>Group</th>
            <th>Narration</th>
            <th class="r" style="width:90px">Debit (₹)</th>
            <th class="r" style="width:90px">Credit (₹)</th>
          </tr>
        </thead>
        <tbody>
          ${(data.rows || []).map(r => `
            <tr>
              <td>${fmtDate(r.VoucherDate)}</td>
              <td class="b">${esc(r.VoucherNo)}</td>
              <td>${esc(r.VoucherType)}</td>
              <td>${esc(r.AccountName)}</td>
              <td>${esc(r.GroupName || '-')}</td>
              <td>${esc(r.LineNarration || r.VoucherNarration || '-')}</td>
              <td class="r">${Number(r.DebitAmount) > 0 ? fmtAmt(r.DebitAmount) : '-'}</td>
              <td class="r">${Number(r.CreditAmount) > 0 ? fmtAmt(r.CreditAmount) : '-'}</td>
            </tr>
          `).join('')}
        </tbody>
        <tfoot>
          <tr>
            <td colspan="6" class="r">Grand Total:</td>
            <td class="r">₹${fmtAmt(data.totalDebit)}</td>
            <td class="r">₹${fmtAmt(data.totalCredit)}</td>
          </tr>
        </tfoot>
      </table>`;
    return wrapPage(firm, 'Daily Day Book', sub, body, { landscape: true });
}

// =========================================================================
// 3. TRIAL BALANCE (GROUPED TREE)
// =========================================================================
function buildTrialBalanceHtml(firm, data, { from, to }) {
    const grand = Math.max(Number(data.totalClosingDebit || 0), Number(data.totalClosingCredit || 0));
    const rows = (data.groups || []).map(g => `
      <tr class="grp-row">
        <td>${esc(g.GroupName)} <span class="muted">(${g.accounts.length})</span></td>
        <td class="r">${fmtAmt(g.ClosingDebit)}</td>
        <td class="r">${fmtAmt(g.ClosingCredit)}</td>
      </tr>
      ${g.accounts.map(a => `
        <tr>
          <td class="child-cell">${esc(a.AccountName)} <span class="muted">(${esc(a.AccountCode)})</span></td>
          <td class="r">${fmtAmt(a.ClosingDebit)}</td>
          <td class="r">${fmtAmt(a.ClosingCredit)}</td>
        </tr>
      `).join('')}
    `).join('');

    const diffRow = data.difference !== 0
        ? `<tr class="diff-row">
             <td>Opening Balance Difference</td>
             <td class="r">${data.difference < 0 ? fmtAmt(-data.difference) : '0.00'}</td>
             <td class="r">${data.difference > 0 ? fmtAmt(data.difference) : '0.00'}</td>
           </tr>`
        : '';

    const body = `
      <table>
        <thead>
          <tr><th>Group / Account</th><th class="r" style="width:140px">Debit (₹)</th><th class="r" style="width:140px">Credit (₹)</th></tr>
        </thead>
        <tbody>${rows}${diffRow}</tbody>
        <tfoot>
          <tr><td>Total</td><td class="r">₹${fmtAmt(grand)}</td><td class="r">₹${fmtAmt(grand)}</td></tr>
        </tfoot>
      </table>`;
    return wrapPage(firm, 'Trial Balance', periodLabel(from, to), body);
}

// =========================================================================
// 4. TRADING ACCOUNT (2-SIDE T-FORMAT)
// =========================================================================
function buildTAccountTable(leftTitle, rightTitle, leftRows, rightRows, total) {
    const len = Math.max(leftRows.length, rightRows.length, 1);
    let rowsHtml = '';
    for (let i = 0; i < len; i++) {
        const l = leftRows[i];
        const r = rightRows[i];
        rowsHtml += `<tr>
          <td class="${l?.cls || ''}">${l ? esc(l.label) : ''}</td>
          <td class="r ${l?.cls || ''}">${l ? fmtAmt(l.amount) : ''}</td>
          <td class="${r?.cls || ''}" style="border-left:2px solid #0f2447;">${r ? esc(r.label) : ''}</td>
          <td class="r ${r?.cls || ''}">${r ? fmtAmt(r.amount) : ''}</td>
        </tr>`;
    }
    return `
      <table>
        <thead>
          <tr>
            <th style="width:34%">${esc(leftTitle)}</th>
            <th class="r" style="width:16%">Amount (₹)</th>
            <th style="width:34%;border-left:2px solid #fff;">${esc(rightTitle)}</th>
            <th class="r" style="width:16%">Amount (₹)</th>
          </tr>
        </thead>
        <tbody>${rowsHtml}</tbody>
        <tfoot>
          <tr>
            <td>Total</td><td class="r">₹${fmtAmt(total)}</td>
            <td style="border-left:2px solid #0f2447;">Total</td><td class="r">₹${fmtAmt(total)}</td>
          </tr>
        </tfoot>
      </table>`;
}

function buildTradingHtml(firm, data, { from, to }) {
    const left = (data.debitItems || []).map(r => ({ label: r.AccountName, amount: r.Amount }));
    if (data.grossProfit > 0) left.push({ label: 'Gross Profit', amount: data.grossProfit, cls: 'b' });
    const right = (data.creditItems || []).map(r => ({ label: r.AccountName, amount: r.Amount }));
    if (data.grossLoss > 0) right.push({ label: 'Gross Loss', amount: data.grossLoss, cls: 'b' });
    return wrapPage(firm, 'Trading Account', periodLabel(from, to), buildTAccountTable('Expenses (Dr)', 'Income (Cr)', left, right, data.total));
}

// =========================================================================
// 5. PROFIT & LOSS ACCOUNT (2-SIDE T-FORMAT)
// =========================================================================
function buildProfitLossHtml(firm, data, { from, to }) {
    const left = [];
    if (data.grossLoss > 0) left.push({ label: 'Trading Account (Gross Loss b/d)', amount: data.grossLoss, cls: 'b' });
    for (const r of (data.expenses || [])) left.push({ label: r.AccountName, amount: r.Amount });
    if (data.netProfitOnly > 0) left.push({ label: 'Net Profit', amount: data.netProfitOnly, cls: 'b' });

    const right = [];
    for (const r of (data.income || [])) right.push({ label: r.AccountName, amount: r.Amount });
    if (data.grossProfit > 0) right.push({ label: 'Trading Account (Gross Profit b/d)', amount: data.grossProfit, cls: 'b' });
    if (data.netLossOnly > 0) right.push({ label: 'Net Loss', amount: data.netLossOnly, cls: 'b' });

    return wrapPage(firm, 'Profit & Loss Account', periodLabel(from, to), buildTAccountTable('Expenses (Dr)', 'Income (Cr)', left, right, data.total));
}

// =========================================================================
// 6. BALANCE SHEET (GROUPED 2-SIDE T-FORMAT)
// =========================================================================
function buildBalanceSheetHtml(firm, data, { from, to }) {
    const left = [];
    for (const g of (data.liabilityGroups || [])) {
        left.push({ label: g.GroupName, amount: g.Amount, cls: 'b' });
    }
    if (data.netProfitOnly > 0) left.push({ label: 'Net Profit', amount: data.netProfitOnly, cls: 'b' });
    if (data.openingDiffOnLiabilities > 0) left.push({ label: 'Opening Balance Difference', amount: data.openingDiffOnLiabilities, cls: 'b' });

    const right = [];
    if (data.openingDiffOnAssets > 0) right.push({ label: 'Opening Balance Difference', amount: data.openingDiffOnAssets, cls: 'b' });
    for (const g of (data.assetGroups || [])) {
        right.push({ label: g.GroupName, amount: g.Amount, cls: 'b' });
    }
    if (data.netLossOnly > 0) right.push({ label: 'Net Loss', amount: data.netLossOnly, cls: 'b' });

    return wrapPage(firm, 'Balance Sheet', periodLabel(from, to), buildTAccountTable('Capital And Liability', 'Assets', left, right, data.grandTotal));
}

// =========================================================================
// 7. STOCK SUMMARY
// =========================================================================
function buildStockSummaryHtml(firm, data, { from, to }) {
    const body = `
      <div class="kpi-row">
        <div class="kpi-box"><div class="kpi-lbl">Total Products</div><div class="kpi-val">${(data.rows || []).length}</div></div>
        <div class="kpi-box"><div class="kpi-lbl">Total Stock Qty</div><div class="kpi-val">${fmtAmt(data.totalQty)}</div></div>
        <div class="kpi-box"><div class="kpi-lbl">Total Valuation</div><div class="kpi-val">₹${fmtAmt(data.totalValue)}</div></div>
      </div>
      <table>
        <thead>
          <tr>
            <th style="width:36px" class="c">#</th>
            <th style="width:90px">Code</th>
            <th>Product Name</th>
            <th>Category</th>
            <th class="r" style="width:85px">Rate (₹)</th>
            <th class="r" style="width:85px">Purchased</th>
            <th class="r" style="width:85px">Stock Qty</th>
            <th class="r" style="width:105px">Value (₹)</th>
          </tr>
        </thead>
        <tbody>
          ${(data.rows || []).map((r, i) => `
            <tr>
              <td class="c">${i + 1}</td>
              <td class="b">${esc(r.ProductCode)}</td>
              <td>${esc(r.ProductName)}</td>
              <td>${esc(r.Category || '-')}</td>
              <td class="r">${fmtAmt(r.Price)}</td>
              <td class="r">${r.TotalPurchasedQty}</td>
              <td class="r b">${r.StockQuantity}</td>
              <td class="r b">${fmtAmt(r.StockValue)}</td>
            </tr>
          `).join('')}
        </tbody>
        <tfoot>
          <tr>
            <td colspan="6" class="r">Grand Total:</td>
            <td class="r">${data.totalQty}</td>
            <td class="r">₹${fmtAmt(data.totalValue)}</td>
          </tr>
        </tfoot>
      </table>`;
    return wrapPage(firm, 'Inventory Stock Summary', periodLabel(from, to), body);
}

// =========================================================================
// 8. GST TAX INVOICE / RETURN / OTHER BILL (ALL 6 TRADE DOCS)
// =========================================================================
function buildTradeDocHtml(firm, doc, { title, docNoKey, dateKey, partyLabel, partyNameKey, qtyKey = 'Quantity', isNonTrading = false }) {
    const items = doc.items || [];
    const charges = doc.charges || [];
    const itemRows = items.map((it, idx) => {
        const qty = Number(it[qtyKey] ?? it.Quantity ?? 0);
        const freeQty = Number(it.FreeQty || 0);
        const desc = isNonTrading
            ? `${esc(it.Description || it.ExpenseAccountName || it.IncomeAccountName || '')}${it.HSNSAC ? ` <span class="muted">[SAC: ${esc(it.HSNSAC)}]</span>` : ''}`
            : `<strong>${esc(it.ProductName || '')}</strong>${it.BatchNo ? `<div class="muted" style="font-size:9px">Batch: ${esc(it.BatchNo)}${it.ExpiryDate ? ' | Exp: ' + fmtDate(it.ExpiryDate) : ''}</div>` : ''}`;
        const taxPct = Number(it.TaxPercent || (Number(it.SGSTPercent || 0) + Number(it.CGSTPercent || 0) + Number(it.IGSTPercent || 0)));
        return `
          <tr>
            <td class="c">${idx + 1}</td>
            <td>${desc}</td>
            <td class="r">${qty}</td>
            ${isNonTrading ? '' : `<td class="r">${freeQty || '-'}</td>`}
            <td class="r">${fmtAmt(it.Rate)}</td>
            <td class="r">${fmtAmt(it.DiscountAmount || 0)}</td>
            <td class="r">${taxPct}%</td>
            <td class="r">${fmtAmt(it.TaxAmount || 0)}</td>
            <td class="r b">${fmtAmt(it.LineTotal || 0)}</td>
          </tr>`;
    }).join('');

    const chargeRows = charges.map(c => `
      <tr>
        <td colspan="${isNonTrading ? 6 : 7}" class="r muted">${esc(c.ChargeName)} (Taxable ₹${fmtAmt(c.TaxableAmount)})</td>
        <td class="r">${fmtAmt(Number(c.SGSTAmount || 0) + Number(c.CGSTAmount || 0) + Number(c.IGSTAmount || 0))}</td>
        <td class="r b">${fmtAmt(c.TotalAmount)}</td>
      </tr>
    `).join('');

    const eInvBlock = (doc.EInvoiceIRN || doc.EWayBillNo)
        ? `<div class="meta-box" style="margin-bottom:8px;">
             <h6>GST E-Invoice / E-Way Bill Details</h6>
             ${doc.EInvoiceIRN ? `<div class="meta-line"><strong>IRN:</strong> <span style="font-size:9px;">${esc(doc.EInvoiceIRN)}</span></div>` : ''}
             ${doc.EInvoiceAckNo ? `<div class="meta-line"><strong>Ack No:</strong> ${esc(doc.EInvoiceAckNo)} &nbsp;|&nbsp; <strong>Ack Date:</strong> ${fmtDate(doc.EInvoiceAckDate)}</div>` : ''}
             ${doc.EWayBillNo ? `<div class="meta-line"><strong>E-Way Bill No:</strong> ${esc(doc.EWayBillNo)} &nbsp;|&nbsp; <strong>Valid Upto:</strong> ${fmtDate(doc.EWayValidUpto)}</div>` : ''}
           </div>`
        : '';

    const body = `
      <div class="meta-grid">
        <div class="meta-box">
          <h6>${esc(partyLabel)} Details</h6>
          <div class="meta-line"><strong>${esc(doc[partyNameKey] || '')}</strong></div>
          ${doc.GSTNo ? `<div class="meta-line">GSTIN: ${esc(doc.GSTNo)}</div>` : ''}
          ${doc.Location ? `<div class="meta-line">Location: ${esc(doc.Location)}</div>` : ''}
          ${doc.DeliveryAt ? `<div class="meta-line">Delivery: ${esc(doc.DeliveryAt)}</div>` : ''}
        </div>
        <div class="meta-box">
          <h6>Document Info</h6>
          <div class="meta-line"><strong>No:</strong> ${esc(doc[docNoKey])} &nbsp;|&nbsp; <strong>Date:</strong> ${fmtDate(doc[dateKey])}</div>
          ${doc.BillNo || doc.SupplierBillNo ? `<div class="meta-line"><strong>Ref Bill:</strong> ${esc(doc.BillNo || doc.SupplierBillNo)} ${doc.BillDate ? '(' + fmtDate(doc.BillDate) + ')' : ''}</div>` : ''}
          <div class="meta-line"><strong>Type:</strong> ${esc(doc.PartyType || 'Local')} · ${esc(doc.PaymentMode || 'Credit')} · RCM: ${esc(doc.RCM || 'NO')}</div>
          ${doc.Transporter ? `<div class="meta-line"><strong>Transporter:</strong> ${esc(doc.Transporter)}</div>` : ''}
        </div>
      </div>
      ${eInvBlock}
      <table>
        <thead>
          <tr>
            <th class="c" style="width:32px">#</th>
            <th>Description / Product</th>
            <th class="r" style="width:55px">Qty</th>
            ${isNonTrading ? '' : '<th class="r" style="width:48px">Free</th>'}
            <th class="r" style="width:78px">Rate</th>
            <th class="r" style="width:72px">Disc.</th>
            <th class="r" style="width:52px">GST%</th>
            <th class="r" style="width:78px">Tax Amt</th>
            <th class="r" style="width:92px">Amount (₹)</th>
          </tr>
        </thead>
        <tbody>${itemRows}${chargeRows}</tbody>
      </table>
      <div class="totals-wrap">
        <div class="words-box">
          <div class="kpi-lbl">Amount Chargeable (in words)</div>
          <div style="font-weight:700;margin-top:4px;">${esc(amountInWordsINR(doc.NetAmount))}</div>
          ${doc.Remarks ? `<div class="muted" style="margin-top:8px;"><strong>Remarks:</strong> ${esc(doc.Remarks)}</div>` : ''}
          ${doc.Reason ? `<div class="muted" style="margin-top:6px;"><strong>Reason:</strong> ${esc(doc.Reason)}</div>` : ''}
        </div>
        <div class="sum-box">
          <table style="margin-top:0;">
            <tr><td>Taxable Amount</td><td class="r">${fmtAmt(doc.SubTotal)}</td></tr>
            ${Number(doc.OtherTaxableAmount || 0) > 0 ? `<tr><td>Other Taxable Charges</td><td class="r">${fmtAmt(doc.OtherTaxableAmount)}</td></tr>` : ''}
            ${Number(doc.SGSTAmount || 0) > 0 ? `<tr><td>SGST</td><td class="r">${fmtAmt(doc.SGSTAmount)}</td></tr>` : ''}
            ${Number(doc.CGSTAmount || 0) > 0 ? `<tr><td>CGST</td><td class="r">${fmtAmt(doc.CGSTAmount)}</td></tr>` : ''}
            ${Number(doc.IGSTAmount || 0) > 0 ? `<tr><td>IGST</td><td class="r">${fmtAmt(doc.IGSTAmount)}</td></tr>` : ''}
            ${Number(doc.CessAmount || 0) > 0 ? `<tr><td>GST Cess</td><td class="r">${fmtAmt(doc.CessAmount)}</td></tr>` : ''}
            ${Number(doc.RebateAmount || 0) > 0 ? `<tr><td>Less: Rebate</td><td class="r">-${fmtAmt(doc.RebateAmount)}</td></tr>` : ''}
            ${Number(doc.PFCharges || 0) > 0 ? `<tr><td>P &amp; F Charges</td><td class="r">${fmtAmt(doc.PFCharges)}</td></tr>` : ''}
            ${Number(doc.FreightCharges || 0) > 0 ? `<tr><td>Freight Charges</td><td class="r">${fmtAmt(doc.FreightCharges)}</td></tr>` : ''}
            ${Number(doc.TCSAmount || 0) > 0 ? `<tr><td>TCS</td><td class="r">${fmtAmt(doc.TCSAmount)}</td></tr>` : ''}
            ${Number(doc.RoundOff || 0) !== 0 ? `<tr><td>Round Off</td><td class="r">${fmtAmt(doc.RoundOff)}</td></tr>` : ''}
            <tr class="grand-row"><td>Net Amount</td><td class="r">₹${fmtAmt(doc.NetAmount)}</td></tr>
            ${Number(doc.TDSAmount || 0) > 0 ? `<tr><td>TDS Deducted (${doc.TDSPercent}%)</td><td class="r">${fmtAmt(doc.TDSAmount)}</td></tr>` : ''}
          </table>
        </div>
      </div>
      <div class="sign-row">
        <div class="sign-box">Receiver's Signature</div>
        <div class="sign-box">For ${esc(firm.tradeName)}<br/>Authorised Signatory</div>
      </div>`;

    return wrapPage(firm, title, `${doc[docNoKey]} · ${fmtDate(doc[dateKey])}`, body);
}

// =========================================================================
// 9. ACCOUNTING VOUCHER (RECEIPT / PAYMENT / CONTRA / JOURNAL)
// =========================================================================
function buildVoucherHtml(firm, v) {
    const body = `
      <div class="meta-grid">
        <div class="meta-box">
          <h6>Voucher Details</h6>
          <div class="meta-line"><strong>Voucher No:</strong> ${esc(v.VoucherNo)} &nbsp;|&nbsp; <strong>Date:</strong> ${fmtDate(v.VoucherDate)}</div>
          <div class="meta-line"><strong>Type:</strong> ${esc(v.VoucherType)} ${v.ReferenceNo ? '| <strong>Ref:</strong> ' + esc(v.ReferenceNo) : ''}</div>
        </div>
        <div class="meta-box">
          <h6>Status</h6>
          <div class="meta-line"><strong>${esc(v.Status || 'Posted')}</strong></div>
          <div class="meta-line muted">${esc(v.Narration || '')}</div>
        </div>
      </div>
      <table>
        <thead>
          <tr>
            <th class="c" style="width:40px">#</th>
            <th>Account Name</th>
            <th>Group</th>
            <th>Narration</th>
            <th class="r" style="width:110px">Debit (₹)</th>
            <th class="r" style="width:110px">Credit (₹)</th>
          </tr>
        </thead>
        <tbody>
          ${(v.lines || []).map((l, idx) => `
            <tr>
              <td class="c">${idx + 1}</td>
              <td class="b">${esc(l.AccountName)} <span class="muted">(${esc(l.AccountCode)})</span></td>
              <td>${esc(l.GroupName || '-')}</td>
              <td>${esc(l.Narration || '-')}</td>
              <td class="r">${Number(l.DebitAmount) > 0 ? fmtAmt(l.DebitAmount) : '-'}</td>
              <td class="r">${Number(l.CreditAmount) > 0 ? fmtAmt(l.CreditAmount) : '-'}</td>
            </tr>
          `).join('')}
        </tbody>
        <tfoot>
          <tr>
            <td colspan="4" class="r">Total:</td>
            <td class="r">₹${fmtAmt(v.TotalDebit)}</td>
            <td class="r">₹${fmtAmt(v.TotalCredit)}</td>
          </tr>
        </tfoot>
      </table>
      <div class="words-box" style="margin-top:10px;">
        <div class="kpi-lbl">Amount (in words)</div>
        <div style="font-weight:700;margin-top:3px;">${esc(amountInWordsINR(v.TotalDebit))}</div>
      </div>
      <div class="sign-row">
        <div class="sign-box">Prepared By</div>
        <div class="sign-box">Checked By</div>
        <div class="sign-box">Authorised Signatory</div>
      </div>`;
    return wrapPage(firm, `${v.VoucherType} Voucher`, `${v.VoucherNo} · ${fmtDate(v.VoucherDate)}`, body);
}

module.exports = {
    buildLedgerHtml,
    buildDaybookHtml,
    buildTrialBalanceHtml,
    buildTradingHtml,
    buildProfitLossHtml,
    buildBalanceSheetHtml,
    buildStockSummaryHtml,
    buildTradeDocHtml,
    buildVoucherHtml
};
