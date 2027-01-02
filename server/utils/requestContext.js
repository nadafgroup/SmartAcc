const { AsyncLocalStorage } = require('async_hooks');
const fs = require('fs');
const path = require('path');

const storage = new AsyncLocalStorage();

function parsePositiveInt(val) {
    if (val === undefined || val === null || val === '') return null;
    const n = Number(val);
    return Number.isInteger(n) && n > 0 ? n : null;
}

/**
 * Express middleware that extracts active FirmID, BranchID, and FinancialYearID
 * from request headers (sent by Angular HTTP interceptor) or optional query params
 * (for direct links / PDF / Excel window.open tabs).
 */
function workspaceContextMiddleware(req, res, next) {
    const firmId = parsePositiveInt(req.headers['x-firm-id'] ?? req.query.firmId ?? req.query.FirmID);
    const branchId = parsePositiveInt(req.headers['x-branch-id'] ?? req.query.branchId ?? req.query.BranchID);
    const financialYearId = parsePositiveInt(
        req.headers['x-financial-year-id'] ?? req.query.financialYearId ?? req.query.FinancialYearID
    );
    const ctx = { firmId, branchId, financialYearId };
    req.workspace = ctx;
    storage.run(ctx, () => next());
}

function getWorkspaceContext() {
    return storage.getStore() || { firmId: null, branchId: null, financialYearId: null };
}

/**
 * Resolves final { FirmID, BranchID, FinancialYearID } for INSERT/UPDATE.
 * Priority: explicit payload value -> active HTTP request context -> null.
 */
function resolveScope(data = {}) {
    const ctx = getWorkspaceContext();
    return {
        FirmID: parsePositiveInt(data.FirmID) ?? ctx.firmId ?? null,
        BranchID: parsePositiveInt(data.BranchID) ?? ctx.branchId ?? null,
        FinancialYearID: parsePositiveInt(data.FinancialYearID) ?? ctx.financialYearId ?? null
    };
}

/**
 * Builds parameterized SQL WHERE conditions for filtering rows by active Firm / Branch / FY.
 * Only adds a filter for IDs that are actually set (backwards-compatible with direct API calls).
 * @param {string} alias - table alias (e.g. 'v', 'po', or '' for no alias)
 * @param {Array} params - mutable SQL params array
 * @param {object} [override] - optional explicit { firmId, branchId, financialYearId }
 * @returns {string[]} array of SQL predicate strings
 */
function buildScopeConditions(alias, params, override = null) {
    const reqCtx = getWorkspaceContext();
    const o = override || {};
    const prefix = alias ? `${alias}.` : '';
    const conds = [];

    const firmId = parsePositiveInt(o.firmId ?? o.FirmID) ?? reqCtx.firmId;
    const branchId = parsePositiveInt(o.branchId ?? o.BranchID) ?? reqCtx.branchId;
    const fyId = parsePositiveInt(o.financialYearId ?? o.FinancialYearID) ?? reqCtx.financialYearId;

    if (firmId) {
        params.push(firmId);
        conds.push(`${prefix}"FirmID" = $${params.length}`);
    }
    if (branchId) {
        params.push(branchId);
        conds.push(`${prefix}"BranchID" = $${params.length}`);
    }
    if (fyId) {
        params.push(fyId);
        conds.push(`${prefix}"FinancialYearID" = $${params.length}`);
    }
    return conds;
}

/**
 * Idempotently ensures FirmID / BranchID / FinancialYearID columns, indexes, and backfill exist.
 */
async function ensureScopeColumns(pool) {
    try {
        for (const file of ['add-notes-and-quotations.sql', 'add-firm-branch-year-scope.sql', 'add-free-qty.sql', 'add-branch-transfers.sql', 'add-branch-gstin.sql', 'add-product-catalog-hsn.sql', 'add-extra-masters.sql', 'add-dept-group-billing.sql']) {
            const sqlPath = path.join(__dirname, '../db', file);
            if (fs.existsSync(sqlPath)) {
                const sql = fs.readFileSync(sqlPath, 'utf8');
                await pool.query(sql);
            }
        }
        console.log('✅ Verified FirmID / BranchID / FinancialYearID scope columns, notes & quotations tables');
    } catch (err) {
        console.warn('⚠️  Could not auto-apply scope migration:', err.message);
    }
}

module.exports = {
    workspaceContextMiddleware,
    getWorkspaceContext,
    resolveScope,
    buildScopeConditions,
    ensureScopeColumns
};
