const { getPool, toBool } = require('../config/database');
const { hashPassword } = require('../utils/password');

class SecurityModel {
    // ---- Audit Logging ----
    static async logAudit({ userId = null, username = 'System', action, module = 'Security', entityName = '', entityId = '', details = '', ip = '' }) {
        try {
            await getPool().query(`
                INSERT INTO "AuditLogs" ("UserID", "Username", "Action", "Module", "EntityName", "EntityID", "Details", "IPAddress")
                VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
            `, [userId, username, action, module, entityName, String(entityId || ''), details, ip]);
        } catch (err) {
            console.error('Audit log write failed:', err.message);
        }
    }

    static async getAuditLogs({ action, module, entity, search, limit = 200 } = {}) {
        const conds = [];
        const params = [];
        if (action) { params.push(action); conds.push(`"Action" = $${params.length}`); }
        if (module) { params.push(module); conds.push(`"Module" = $${params.length}`); }
        if (entity) { params.push(entity); conds.push(`"EntityName" = $${params.length}`); }
        if (search) {
            params.push(`%${search}%`);
            conds.push(`("Username" ILIKE $${params.length} OR "Details" ILIKE $${params.length} OR "EntityName" ILIKE $${params.length} OR COALESCE("ChangedFields", '') ILIKE $${params.length} OR COALESCE("EntityID", '') ILIKE $${params.length})`);
        }
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        params.push(Math.min(Number(limit) || 200, 1000));
        const res = await getPool().query(`
            SELECT * FROM "AuditLogs"
            ${where}
            ORDER BY "CreatedAt" DESC, "LogID" DESC
            LIMIT $${params.length}
        `, params);
        return res.rows;
    }

    static async getAuditEntities() {
        const res = await getPool().query(`
            SELECT DISTINCT table_name AS "EntityName"
            FROM information_schema.tables
            WHERE table_schema = 'public'
              AND table_type = 'BASE TABLE'
              AND table_name <> 'AuditLogs'
            ORDER BY table_name
        `);
        return res.rows.map(r => r.EntityName);
    }

    // ---- Roles ----
    static async getRoles() {
        const res = await getPool().query(`
            SELECT r.*,
                   (SELECT COUNT(*) FROM "UserRoles" ur WHERE ur."RoleID" = r."RoleID") AS "UserCount",
                   (SELECT COUNT(*) FROM "RolePermissions" rp WHERE rp."RoleID" = r."RoleID" AND rp."CanView" = TRUE) AS "AllowedModules"
            FROM "Roles" r
            ORDER BY r."IsSystem" DESC, r."RoleName"
        `);
        return res.rows;
    }

    static async createRole(data) {
        const pool = getPool();
        const client = await pool.connect();
        try {
            await client.query('BEGIN');
            const res = await client.query(`
                INSERT INTO "Roles" ("RoleCode", "RoleName", "Description", "IsSystem", "IsActive")
                VALUES (UPPER($1), $2, $3, FALSE, $4)
                RETURNING *
            `, [data.RoleCode.trim(), data.RoleName.trim(), data.Description || '', toBool(data.IsActive, true)]);
            const role = res.rows[0];

            // Auto-initialize blank permission rows for all modules
            await client.query(`
                INSERT INTO "RolePermissions" ("RoleID", "ModuleID", "CanView", "CanAdd", "CanEdit", "CanDelete", "CanPrint", "CanExport")
                SELECT $1, m."ModuleID", FALSE, FALSE, FALSE, FALSE, FALSE, FALSE
                FROM "Modules" m
                ON CONFLICT ("RoleID", "ModuleID") DO NOTHING
            `, [role.RoleID]);

            await client.query('COMMIT');
            return role;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async updateRole(id, data) {
        const res = await getPool().query(`
            UPDATE "Roles"
            SET "RoleCode" = UPPER($2),
                "RoleName" = $3,
                "Description" = $4,
                "IsActive" = $5,
                "ModifiedDate" = NOW()
            WHERE "RoleID" = $1
            RETURNING *
        `, [id, data.RoleCode.trim(), data.RoleName.trim(), data.Description || '', toBool(data.IsActive, true)]);
        return res.rows[0];
    }

    static async deleteRole(id) {
        const check = await getPool().query(`SELECT "IsSystem" FROM "Roles" WHERE "RoleID" = $1`, [id]);
        if (check.rows.length === 0) return false;
        if (check.rows[0].IsSystem) throw new Error('System roles cannot be deleted.');
        await getPool().query(`DELETE FROM "Roles" WHERE "RoleID" = $1`, [id]);
        return true;
    }

    // ---- Modules ----
    static async getModules() {
        const res = await getPool().query(`SELECT * FROM "Modules" ORDER BY "SortOrder", "ModuleName"`);
        return res.rows;
    }

    // ---- Role Permissions Matrix ----
    static async getPermissionsByRole(roleId) {
        const res = await getPool().query(`
            SELECT
                m."ModuleID",
                m."ModuleCode",
                m."ModuleName",
                m."Category",
                m."Route",
                COALESCE(rp."CanView", FALSE)   AS "CanView",
                COALESCE(rp."CanAdd", FALSE)    AS "CanAdd",
                COALESCE(rp."CanEdit", FALSE)   AS "CanEdit",
                COALESCE(rp."CanDelete", FALSE) AS "CanDelete",
                COALESCE(rp."CanPrint", FALSE)  AS "CanPrint",
                COALESCE(rp."CanExport", FALSE) AS "CanExport"
            FROM "Modules" m
            LEFT JOIN "RolePermissions" rp ON rp."ModuleID" = m."ModuleID" AND rp."RoleID" = $1
            WHERE m."IsActive" = TRUE
            ORDER BY m."SortOrder", m."ModuleName"
        `, [Number(roleId)]);
        return res.rows;
    }

    static async savePermissionsByRole(roleId, permissions) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            for (const p of permissions) {
                await client.query(`
                    INSERT INTO "RolePermissions" ("RoleID", "ModuleID", "CanView", "CanAdd", "CanEdit", "CanDelete", "CanPrint", "CanExport", "ModifiedDate")
                    VALUES ($1, $2, $3, $4, $5, $6, $7, $8, NOW())
                    ON CONFLICT ("RoleID", "ModuleID")
                    DO UPDATE SET
                        "CanView" = EXCLUDED."CanView",
                        "CanAdd" = EXCLUDED."CanAdd",
                        "CanEdit" = EXCLUDED."CanEdit",
                        "CanDelete" = EXCLUDED."CanDelete",
                        "CanPrint" = EXCLUDED."CanPrint",
                        "CanExport" = EXCLUDED."CanExport",
                        "ModifiedDate" = NOW()
                `, [
                    Number(roleId),
                    Number(p.ModuleID),
                    toBool(p.CanView, false),
                    toBool(p.CanAdd, false),
                    toBool(p.CanEdit, false),
                    toBool(p.CanDelete, false),
                    toBool(p.CanPrint, false),
                    toBool(p.CanExport, false)
                ]);
            }
            await client.query('COMMIT');
            return await this.getPermissionsByRole(roleId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    // ---- User <-> Role Assignments ----
    static async getUserRoles() {
        const res = await getPool().query(`
            SELECT
                u."UserID", u."UserCode", u."Username", u."FullName", u."Email", u."IsActive", u."IsLocked",
                u."LastLoginDate", u."FailedLoginAttempts", u."RoleID",
                r."RoleCode", r."RoleName"
            FROM "Users" u
            LEFT JOIN "Roles" r ON u."RoleID" = r."RoleID"
            ORDER BY u."UserID"
        `);
        return res.rows;
    }

    static async assignUserRole(userId, roleId, assignedBy = 'Admin') {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const roleRes = await client.query(`SELECT "RoleName" FROM "Roles" WHERE "RoleID" = $1`, [Number(roleId)]);
            if (roleRes.rows.length === 0) throw new Error('Role not found.');
            const roleName = roleRes.rows[0].RoleName;

            await client.query(`UPDATE "Users" SET "RoleID" = $2, "Role" = $3, "ModifiedDate" = NOW() WHERE "UserID" = $1`, [Number(userId), Number(roleId), roleName]);
            await client.query(`DELETE FROM "UserRoles" WHERE "UserID" = $1`, [Number(userId)]);
            await client.query(`
                INSERT INTO "UserRoles" ("UserID", "RoleID", "AssignedBy")
                VALUES ($1, $2, $3)
            `, [Number(userId), Number(roleId), assignedBy]);

            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async resetPassword(userId, newPassword, mustChange = false) {
        if (!newPassword || String(newPassword).length < 4) {
            throw new Error('Password must be at least 4 characters.');
        }
        const hashed = hashPassword(newPassword);
        await getPool().query(`
            UPDATE "Users"
            SET "Password" = $2,
                "PasswordHash" = $3,
                "MustChangePassword" = $4,
                "FailedLoginAttempts" = 0,
                "IsLocked" = FALSE,
                "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [Number(userId), String(newPassword), hashed, toBool(mustChange, false)]);
        return true;
    }

    static async toggleLock(userId, isLocked) {
        const res = await getPool().query(`
            UPDATE "Users"
            SET "IsLocked" = $2,
                "FailedLoginAttempts" = CASE WHEN $2 = FALSE THEN 0 ELSE "FailedLoginAttempts" END,
                "ModifiedDate" = NOW()
            WHERE "UserID" = $1
            RETURNING "UserID", "Username", "IsLocked"
        `, [Number(userId), toBool(isLocked, false)]);
        return res.rows[0];
    }

    // ---- Top-Level Module Access Control (Admin, Finance, Masters, Purchase, Sales) ----
    static TOP_MODULES = [
        { ModuleKey: 'admin', ModuleName: 'Admin' },
        { ModuleKey: 'finance', ModuleName: 'Finance' },
        { ModuleKey: 'master', ModuleName: 'Masters' },
        { ModuleKey: 'purchase', ModuleName: 'Purchase' },
        { ModuleKey: 'sales', ModuleName: 'Sales' }
    ];

    static async ensureModuleAccessTable() {
        await getPool().query(`
            CREATE TABLE IF NOT EXISTS "UserModuleAccess" (
                "AccessID"     SERIAL PRIMARY KEY,
                "RoleID"       INTEGER REFERENCES "Roles"("RoleID") ON DELETE SET NULL,
                "UserID"       INTEGER NOT NULL REFERENCES "Users"("UserID") ON DELETE CASCADE,
                "ModuleKey"    VARCHAR(30) NOT NULL,
                "HasAccess"    BOOLEAN NOT NULL DEFAULT TRUE,
                "ModifiedDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
                CONSTRAINT "UQ_UserModuleAccess_User_Module" UNIQUE ("UserID", "ModuleKey")
            )
        `);
    }

    static async getModuleAccess(userId, roleId = null) {
        await this.ensureModuleAccessTable();
        const saved = new Map();
        if (userId) {
            const res = await getPool().query(
                `SELECT "ModuleKey", "HasAccess" FROM "UserModuleAccess" WHERE "UserID" = $1`,
                [Number(userId)]
            );
            for (const r of res.rows) saved.set(r.ModuleKey, Boolean(r.HasAccess));
        }

        // Default: Administrators get all 5 modules; other users default to all except Admin unless explicitly saved
        let isAdminRole = false;
        if (roleId) {
            const rr = await getPool().query(`SELECT "RoleCode", "RoleName" FROM "Roles" WHERE "RoleID" = $1`, [Number(roleId)]);
            const code = String(rr.rows[0]?.RoleCode || rr.rows[0]?.RoleName || '').toUpperCase();
            isAdminRole = code.includes('ADMIN');
        } else if (userId) {
            const ur = await getPool().query(`
                SELECT r."RoleCode", u."Role"
                FROM "Users" u LEFT JOIN "Roles" r ON r."RoleID" = u."RoleID"
                WHERE u."UserID" = $1
            `, [Number(userId)]);
            const code = String(ur.rows[0]?.RoleCode || ur.rows[0]?.Role || '').toUpperCase();
            isAdminRole = code.includes('ADMIN');
        }

        return this.TOP_MODULES.map(m => ({
            ModuleKey: m.ModuleKey,
            ModuleName: m.ModuleName,
            HasAccess: saved.has(m.ModuleKey)
                ? saved.get(m.ModuleKey)
                : (isAdminRole ? true : m.ModuleKey !== 'admin')
        }));
    }

    static async saveModuleAccess({ userId, roleId = null, modules = [] }) {
        if (!userId) throw new Error('Please select a User.');
        await this.ensureModuleAccessTable();
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            for (const m of modules) {
                if (!m?.ModuleKey) continue;
                await client.query(`
                    INSERT INTO "UserModuleAccess" ("RoleID", "UserID", "ModuleKey", "HasAccess", "ModifiedDate")
                    VALUES ($1, $2, $3, $4, NOW())
                    ON CONFLICT ("UserID", "ModuleKey")
                    DO UPDATE SET
                        "RoleID" = EXCLUDED."RoleID",
                        "HasAccess" = EXCLUDED."HasAccess",
                        "ModifiedDate" = NOW()
                `, [roleId ? Number(roleId) : null, Number(userId), String(m.ModuleKey), toBool(m.HasAccess, false)]);
            }
            await client.query('COMMIT');
            return await this.getModuleAccess(userId, roleId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async getAllowedModuleKeys(userId, roleId = null) {
        const list = await this.getModuleAccess(userId, roleId);
        const allowed = list.filter(m => m.HasAccess).map(m => m.ModuleKey);
        return allowed.length ? allowed : ['master'];
    }
}

module.exports = SecurityModel;
