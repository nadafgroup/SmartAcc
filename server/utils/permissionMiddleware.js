const { getPool } = require('../config/database');
const SecurityModel = require('../models/SecurityModel');

const ROUTE_MODULE_MAP = [
    ['/api/purchase-orders', 'PUR_ORDER'],
    ['/api/purchase-inwards', 'PUR_INWARD'],
    ['/api/purchase-invoices', 'PURCHASE_INVOICE'],
    ['/api/purchase-returns', 'PUR_RETURN'],
    ['/api/other-purchases', 'PUR_OTHER'],
    ['/api/branch-purchases', 'PURCHASE_INVOICE'],
    ['/api/sales-quotations', 'SALE_ORDER'],
    ['/api/sales-orders', 'SALE_ORDER'],
    ['/api/delivery-challans', 'SALE_CHALLAN'],
    ['/api/sales-invoices', 'SALE_INVOICE'],
    ['/api/sales-returns', 'SALE_RETURN'],
    ['/api/other-sales', 'SALE_OTHER'],
    ['/api/branch-sales', 'SALE_INVOICE'],
    ['/api/vouchers', 'VOUCHERS'],
    ['/api/finance-notes', 'VOUCHERS'],
    ['/api/accounts', 'ACCOUNTS'],
    ['/api/groups', 'ACCOUNT_GROUPS'],
    ['/api/primary-groups', 'PRIMARY_GROUPS'],
    ['/api/opening-balance', 'OPENING_BALANCE'],
    ['/api/products', 'PRODUCTS'],
    ['/api/hsn-master', 'TAX_RATES'],
    ['/api/manufacturers', 'PRODUCTS'],
    ['/api/product-technicals', 'PRODUCTS'],
    ['/api/product-groups', 'PRODUCTS'],
    ['/api/product-titles', 'PRODUCTS'],
    ['/api/product-gst-rates', 'TAX_RATES'],
    ['/api/godowns', 'PRODUCTS'],
    ['/api/departments', 'PRODUCTS'],
    ['/api/product-openings', 'OPENING_BALANCE'],
    ['/api/transports', 'PRODUCTS'],
    ['/api/narrations', 'VOUCHERS'],
    ['/api/price-list', 'PRODUCTS'],
    ['/api/units', 'UNITS'],
    ['/api/tax-rates', 'TAX_RATES'],
    ['/api/states', 'STATES'],
    ['/api/districts', 'DISTRICTS'],
    ['/api/talukas', 'TALUKAS'],
    ['/api/places', 'PLACES'],
    ['/api/firms', 'FIRMS'],
    ['/api/branches', 'BRANCHES'],
    ['/api/financial-years', 'FIN_YEARS'],
    ['/api/users', 'USERS'],
    ['/api/config/system', 'SYS_CONFIG'],
    ['/api/config/app-settings', 'APP_SETTINGS'],
    ['/api/config/print-settings', 'PRINT_CONFIG'],
    ['/api/gst', 'GST_EINVOICE'],
    ['/api/security/roles', 'ROLES'],
    ['/api/security/permissions', 'PERMISSIONS'],
    ['/api/security/module-access', 'PERMISSIONS'],
    ['/api/security/user-roles', 'USERS'],
    ['/api/security/users', 'USERS']
];

const METHOD_PERM = {
    POST: { col: 'CanAdd', label: 'Add' },
    PUT: { col: 'CanEdit', label: 'Edit' },
    PATCH: { col: 'CanEdit', label: 'Edit' },
    DELETE: { col: 'CanDelete', label: 'Delete' }
};

function decodeAuthToken(req) {
    const raw = req.headers['authorization'] || '';
    if (!raw.toLowerCase().startsWith('bearer ')) return null;
    const token = raw.slice(7).trim();
    if (!token) return null;
    try {
        const parsed = JSON.parse(Buffer.from(token, 'base64').toString('utf8'));
        if (!parsed || !parsed.userId) return null;
        return parsed;
    } catch {
        return null;
    }
}

function matchModuleCode(urlPath) {
    const clean = (urlPath || '').split('?')[0];
    for (const [prefix, code] of ROUTE_MODULE_MAP) {
        if (clean === prefix || clean.startsWith(prefix + '/')) {
            return code;
        }
    }
    return null;
}

async function resolveUserRole(userId) {
    const res = await getPool().query(`
        SELECT u."UserID", u."Username", u."IsActive", u."IsLocked",
               r."RoleID", r."RoleCode", r."RoleName"
        FROM "Users" u
        LEFT JOIN "UserRoles" ur ON u."UserID" = ur."UserID"
        LEFT JOIN "Roles" r ON ur."RoleID" = r."RoleID"
        WHERE u."UserID" = $1
        LIMIT 1
    `, [Number(userId)]);
    return res.rows[0] || null;
}

async function permissionMiddleware(req, res, next) {
    try {
        const action = METHOD_PERM[req.method];
        if (!action) return next();

        const moduleCode = matchModuleCode(req.originalUrl || req.url);
        if (!moduleCode) return next();

        const decoded = decodeAuthToken(req);
        if (!decoded) return next();

        const user = await resolveUserRole(decoded.userId);
        if (!user) return res.status(401).json({ success: false, message: 'Session expired. Please sign in again.' });
        if (!user.IsActive || user.IsLocked) {
            return res.status(403).json({ success: false, message: 'Your user account is inactive or locked.' });
        }

        // Attach verified actor for downstream audit/logging
        req.authUser = user;

        // ADMIN always has full access
        if (String(user.RoleCode || '').toUpperCase() === 'ADMIN') {
            return next();
        }

        if (!user.RoleID) {
            return res.status(403).json({
                success: false,
                message: `Access denied: no role assigned. Cannot ${action.label.toLowerCase()} record.`
            });
        }

        const permRes = await getPool().query(`
            SELECT m."ModuleName", rp."CanView", rp."CanAdd", rp."CanEdit", rp."CanDelete"
            FROM "Modules" m
            LEFT JOIN "RolePermissions" rp ON rp."ModuleID" = m."ModuleID" AND rp."RoleID" = $1
            WHERE m."ModuleCode" = $2
            LIMIT 1
        `, [user.RoleID, moduleCode]);

        const row = permRes.rows[0];
        const allowed = Boolean(row && row[action.col] === true);
        if (!allowed) {
            const modName = row?.ModuleName || moduleCode;
            const ip = (req.headers['x-forwarded-for'] || req.socket?.remoteAddress || '').toString().split(',')[0].trim();
            SecurityModel.logAudit({
                userId: user.UserID,
                username: user.Username,
                action: 'PERMISSION_DENIED',
                module: modName,
                entityName: moduleCode,
                entityId: req.params?.id || null,
                details: `Blocked ${action.label} (${req.method} ${req.originalUrl}) for role ${user.RoleCode}`,
                ip
            }).catch(() => {});
            return res.status(403).json({
                success: false,
                message: `Access denied: you do not have ${action.label} permission for ${modName}.`
            });
        }

        return next();
    } catch (err) {
        console.error('Permission check error:', err.message);
        return res.status(500).json({ success: false, message: 'Permission verification failed' });
    }
}

module.exports = { permissionMiddleware, decodeAuthToken, resolveUserRole, ROUTE_MODULE_MAP };
