const { getPool } = require('../config/database');
const { getWorkspaceContext } = require('../utils/requestContext');

const DOC_CONFIG = {
    'purchase:order':   { table: 'PurchaseOrders',   noCol: 'PONo',      base: 'PO',   allowDept: false, allowGroup: false },
    'purchase:receipt': { table: 'PurchaseInwards',  noCol: 'InwardNo',  base: 'GRN',  allowDept: true,  allowGroup: false },
    'purchase:invoice': { table: 'PurchaseInvoices', noCol: 'InvoiceNo', base: 'PINV', allowDept: true,  allowGroup: false },
    'purchase:return':  { table: 'PurchaseReturns',  noCol: 'ReturnNo',  base: 'PRET', allowDept: true,  allowGroup: false },
    'purchase:other':   { table: 'OtherPurchases',   noCol: 'BillNo',    base: 'OPUR', allowDept: true,  allowGroup: false },
    'sales:order':      { table: 'SalesOrders',      noCol: 'SONo',      base: 'SO',   allowDept: false, allowGroup: false },
    'sales:receipt':    { table: 'DeliveryChallans', noCol: 'ChallanNo', base: 'DC',   allowDept: true,  allowGroup: false },
    'sales:invoice':    { table: 'SalesInvoices',    noCol: 'InvoiceNo', base: 'SINV', allowDept: true,  allowGroup: true  },
    'sales:return':     { table: 'SalesReturns',     noCol: 'ReturnNo',  base: 'SRET', allowDept: true,  allowGroup: true  },
    'sales:other':      { table: 'OtherSales',       noCol: 'BillNo',    base: 'OSAL', allowDept: true,  allowGroup: false }
};

async function getBillingFlags() {
    const ctx = getWorkspaceContext();
    const pool = getPool();
    let res = await pool.query(`
        SELECT "BillDeptWise", "BillGroupWise" FROM "SystemConfig"
        WHERE ($1::int IS NULL OR "FirmID" = $1)
          AND ($2::int IS NULL OR "BranchID" = $2)
          AND ($3::int IS NULL OR "FinancialYearID" = $3)
        ORDER BY "ConfigID" LIMIT 1
    `, [ctx.firmId || null, ctx.branchId || null, ctx.financialYearId || null]);
    if (res.rows.length === 0) {
        res = await pool.query(`SELECT "BillDeptWise", "BillGroupWise" FROM "SystemConfig" ORDER BY "ConfigID" LIMIT 1`);
    }
    return {
        BillDeptWise: Boolean(res.rows[0]?.BillDeptWise),
        BillGroupWise: Boolean(res.rows[0]?.BillGroupWise)
    };
}

async function getNextBillingDocNo({ side, docKind, departmentId = null, productGroupId = null }) {
    const key = `${side}:${docKind}`;
    const meta = DOC_CONFIG[key];
    if (!meta) throw new Error(`Unsupported document type: ${key}`);

    const ctx = getWorkspaceContext();
    const pool = getPool();
    const flags = await getBillingFlags();

    const useDept = flags.BillDeptWise && meta.allowDept !== false;
    const useGroup = flags.BillGroupWise && meta.allowGroup;

    let deptAlias = '';
    if (useDept && departmentId) {
        const dRes = await pool.query(`SELECT "BillAlias", "BillType" FROM "Departments" WHERE "DepartmentID" = $1`, [Number(departmentId)]);
        const dRow = dRes.rows[0];
        if (dRow) deptAlias = (dRow.BillAlias || dRow.BillType.slice(0, 1)).toString().trim().toUpperCase();
    }

    let grpAlias = '';
    if (useGroup && productGroupId) {
        const gRes = await pool.query(`SELECT "Alias", "GroupName" FROM "ProductGroups" WHERE "GroupID" = $1`, [Number(productGroupId)]);
        const gRow = gRes.rows[0];
        if (gRow) grpAlias = (gRow.Alias || gRow.GroupName.slice(0, 1)).toString().trim().toUpperCase();
    }

    // Build prefix:
    //   Dept + Group: e.g. R-F-SINV-
    //   Dept only:    e.g. R-PINV-
    //   Group only:   e.g. F-SINV-
    //   Neither:      e.g. PINV-2027-
    const year = new Date().getFullYear();
    const parts = [];
    if (deptAlias) parts.push(deptAlias);
    if (grpAlias) parts.push(grpAlias);
    parts.push(meta.base);
    if (!deptAlias && !grpAlias) parts.push(String(year));
    const prefix = `${parts.join('-')}-`;

    const params = [`${prefix}%`];
    let fyFilter = '';
    if (ctx.financialYearId) {
        params.push(ctx.financialYearId);
        fyFilter = ` AND "FinancialYearID" = $${params.length}`;
    }

    const qRes = await pool.query(`
        SELECT "${meta.noCol}" AS no_val
        FROM "${meta.table}"
        WHERE "${meta.noCol}" LIKE $1 ${fyFilter}
    `, params);

    let maxSeq = 0;
    for (const r of qRes.rows) {
        const val = String(r.no_val || '');
        const suffix = val.slice(prefix.length);
        const m = suffix.match(/^(\d+)/);
        if (m) {
            const num = parseInt(m[1], 10);
            if (num > maxSeq) maxSeq = num;
        }
    }

    return {
        DocNo: `${prefix}${String(maxSeq + 1).padStart(4, '0')}`,
        prefix,
        BillDeptWise: useDept,
        BillGroupWise: useGroup,
        deptAlias,
        grpAlias
    };
}

module.exports = { getNextBillingDocNo, getBillingFlags, DOC_CONFIG };
