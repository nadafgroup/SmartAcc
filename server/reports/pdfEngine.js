const fs = require('fs');
const puppeteer = require('puppeteer-core');
const { getPool } = require('../config/database');

const BROWSER_CANDIDATES = [
    process.env.PUPPETEER_EXECUTABLE_PATH,
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe',
    'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
    '/usr/bin/google-chrome'
].filter(Boolean);

let browserPromise = null;

function findBrowserExecutable() {
    for (const p of BROWSER_CANDIDATES) {
        if (fs.existsSync(p)) return p;
    }
    return null;
}

function hasBrowserExecutable() {
    return Boolean(findBrowserExecutable());
}

async function getBrowser() {
    if (!browserPromise) {
        const executablePath = findBrowserExecutable();
        if (!executablePath) {
            throw new Error('No Chromium/Chrome/Edge executable found.');
        }
        browserPromise = puppeteer.launch({
            executablePath,
            headless: true,
            args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage']
        }).then((browser) => {
            browser.on('disconnected', () => { browserPromise = null; });
            return browser;
        }).catch((err) => {
            browserPromise = null;
            throw err;
        });
    }
    return browserPromise;
}

async function getCompanyHeader() {
    try {
        const r = await getPool().query(`SELECT * FROM "Firms" ORDER BY "FirmID" LIMIT 1`);
        const f = r.rows[0] || {};
        return {
            name: f.LegalName || f.TradeName || 'BizNex ERP',
            tradeName: f.TradeName || f.LegalName || 'BizNex ERP',
            address: [f.Address1, f.Address2, f.Place, f.State, f.Pincode].filter(Boolean).join(', '),
            mobile: f.MobileNo || f.LandlineNo || '',
            email: f.EmailId || '',
            pan: f.PanNo || '',
            cin: f.CINNo || '',
            gstin: f.GSTIN || ''
        };
    } catch {
        return { name: 'BizNex ERP', tradeName: 'BizNex ERP', address: '', mobile: '', email: '', pan: '', cin: '', gstin: '' };
    }
}

const esc = (v) => String(v ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

const fmtAmt = (n) => Number(n || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

const fmtDate = (d) => {
    if (!d) return '';
    const s = String(d).slice(0, 10);
    const m = s.match(/^(\d{4})-(\d{2})-(\d{2})$/);
    return m ? `${m[3]}/${m[2]}/${m[1]}` : s;
};

function amountInWordsINR(value) {
    const num = Math.abs(Number(value || 0));
    const whole = Math.floor(num);
    const paise = Math.round((num - whole) * 100);
    const ones = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
        'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    const twoDigits = (n) => n < 20 ? ones[n] : `${tens[Math.floor(n / 10)]}${n % 10 ? ' ' + ones[n % 10] : ''}`;
    const threeDigits = (n) => {
        const h = Math.floor(n / 100);
        const rem = n % 100;
        return `${h ? ones[h] + ' Hundred' + (rem ? ' ' : '') : ''}${rem ? twoDigits(rem) : ''}`;
    };

    if (whole === 0 && paise === 0) return 'Rupees Zero Only';
    let rem = whole;
    const parts = [];
    const crore = Math.floor(rem / 10000000); rem %= 10000000;
    const lakh = Math.floor(rem / 100000); rem %= 100000;
    const thousand = Math.floor(rem / 1000); rem %= 1000;
    if (crore) parts.push(`${twoDigits(crore)} Crore`);
    if (lakh) parts.push(`${twoDigits(lakh)} Lakh`);
    if (thousand) parts.push(`${twoDigits(thousand)} Thousand`);
    if (rem) parts.push(threeDigits(rem));
    const rupeePart = parts.length ? `Rupees ${parts.join(' ')}` : '';
    const paisePart = paise ? `${rupeePart ? ' and ' : ''}${twoDigits(paise)} Paise` : '';
    return `${rupeePart}${paisePart} Only`;
}

function wrapPage(firm, title, subtitle, bodyHtml, { landscape = false } = {}) {
    const contact = [firm.mobile ? `Mob: ${esc(firm.mobile)}` : '', firm.email ? `Email: ${esc(firm.email)}` : '', firm.pan ? `PAN: ${esc(firm.pan)}` : '', firm.gstin ? `GSTIN: ${esc(firm.gstin)}` : ''].filter(Boolean).join(' &nbsp;|&nbsp; ');
    return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<title>${esc(title)}</title>
<style>
  @page { size: A4 ${landscape ? 'landscape' : 'portrait'}; margin: 12mm 10mm 14mm 10mm; }
  * { box-sizing: border-box; }
  body { font-family: 'Segoe UI', Arial, sans-serif; color: #0f172a; font-size: 11px; margin: 0; padding: 0; }
  .letterhead { border-bottom: 2.5px solid #0f766e; padding-bottom: 8px; margin-bottom: 10px; display: flex; justify-content: space-between; align-items: flex-end; }
  .firm-name { font-size: 18px; font-weight: 800; color: #0f2447; letter-spacing: 0.2px; }
  .firm-sub { font-size: 10px; color: #475569; margin-top: 2px; }
  .doc-badge { text-align: right; }
  .doc-title { font-size: 14px; font-weight: 800; color: #0f766e; text-transform: uppercase; }
  .doc-period { font-size: 10px; color: #475569; margin-top: 2px; }
  table { width: 100%; border-collapse: collapse; margin-top: 6px; }
  th { background: #0f2447; color: #ffffff; font-weight: 700; font-size: 10px; text-transform: uppercase; padding: 6px 7px; border: 1px solid #0f2447; text-align: left; }
  td { padding: 5px 7px; border: 1px solid #cbd5e1; vertical-align: top; }
  .r { text-align: right; white-space: nowrap; }
  .c { text-align: center; }
  .b { font-weight: 700; }
  .muted { color: #64748b; }
  .grp-row td { background: #f1f5f9; font-weight: 700; }
  .child-cell { padding-left: 22px !important; font-size: 10.5px; color: #334155; }
  tfoot td { background: #e2e8f0; font-weight: 800; border-top: 2px solid #0f2447; }
  .kpi-row { display: flex; gap: 8px; margin: 8px 0; }
  .kpi-box { flex: 1; border: 1px solid #cbd5e1; border-radius: 6px; padding: 6px 10px; background: #f8fafc; }
  .kpi-lbl { font-size: 9px; text-transform: uppercase; color: #64748b; font-weight: 700; }
  .kpi-val { font-size: 13px; font-weight: 800; color: #0f2447; margin-top: 2px; }
  .two-col { display: flex; gap: 10px; }
  .two-col > div { flex: 1; min-width: 0; }
  .meta-grid { display: flex; gap: 10px; margin-bottom: 8px; }
  .meta-box { flex: 1; border: 1px solid #cbd5e1; border-radius: 5px; padding: 7px 10px; background: #f8fafc; }
  .meta-box h6 { margin: 0 0 4px 0; font-size: 9.5px; text-transform: uppercase; color: #0f766e; letter-spacing: 0.4px; }
  .meta-line { font-size: 10.5px; margin: 1px 0; }
  .totals-wrap { display: flex; justify-content: space-between; gap: 14px; margin-top: 8px; }
  .words-box { flex: 1.3; border: 1px solid #cbd5e1; border-radius: 5px; padding: 8px 10px; background: #f8fafc; }
  .sum-box { flex: 1; }
  .sum-box td { padding: 4px 8px; }
  .grand-row td { background: #0f766e !important; color: #ffffff !important; font-weight: 800; font-size: 12px; }
  .sign-row { display: flex; justify-content: space-between; margin-top: 26px; font-size: 10px; }
  .sign-box { width: 200px; text-align: center; border-top: 1px solid #475569; padding-top: 4px; }
  .diff-row td { background: #fef2f2; color: #b91c1c; font-weight: 700; }
  .profit-row td { background: #f0fdf4; color: #15803d; font-weight: 700; }
  .no-print { text-align: right; margin-bottom: 8px; }
  @media print { .no-print { display: none; } }
</style>
</head>
<body>
  <div class="letterhead">
    <div>
      <div class="firm-name">${esc(firm.name)}</div>
      ${firm.address ? `<div class="firm-sub">${esc(firm.address)}</div>` : ''}
      ${contact ? `<div class="firm-sub">${contact}</div>` : ''}
    </div>
    <div class="doc-badge">
      <div class="doc-title">${esc(title)}</div>
      ${subtitle ? `<div class="doc-period">${esc(subtitle)}</div>` : ''}
    </div>
  </div>
  ${bodyHtml}
</body>
</html>`;
}

async function sendPdf(res, html, filename, { landscape = false, format = 'A4' } = {}) {
    const browser = await getBrowser();
    const page = await browser.newPage();
    try {
        await page.setContent(html, { waitUntil: 'load' });
        const pdf = await page.pdf({
            format,
            landscape,
            printBackground: true,
            displayHeaderFooter: true,
            headerTemplate: '<div></div>',
            footerTemplate: `
              <div style="width:100%;font-family:Arial,sans-serif;font-size:8px;color:#64748b;padding:0 10mm;display:flex;justify-content:space-between;">
                <span>BizNex ERP &middot; Generated ${new Date().toLocaleString('en-IN')}</span>
                <span>Page <span class="pageNumber"></span> of <span class="totalPages"></span></span>
              </div>
            `,
            margin: { top: '12mm', right: '10mm', bottom: '14mm', left: '10mm' }
        });
        res.setHeader('Content-Type', 'application/pdf');
        res.setHeader('Content-Disposition', `inline; filename="${filename}"`);
        res.send(Buffer.from(pdf));
    } finally {
        await page.close();
    }
}

module.exports = {
    getCompanyHeader,
    hasBrowserExecutable,
    esc,
    fmtAmt,
    fmtDate,
    amountInWordsINR,
    wrapPage,
    sendPdf
};
