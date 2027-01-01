const { getPool, toBool } = require('../config/database');

class UserModel {
    static async getUserByUsername(username) {
        const pool = getPool();
        console.log('🔍 Looking for user:', username);
        const result = await pool.query(`
            SELECT "UserID", "Username", "Password", "FullName", "Email", "Role", "IsActive"
            FROM "Users"
            WHERE "Username" = $1
        `, [username]);
        console.log('📊 Query result:', result.rows);
        return result.rows[0];
    }

    static async getUserById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT "UserID", "Username", "FullName", "Email", "Role", "IsActive"
            FROM "Users"
            WHERE "UserID" = $1
        `, [id]);
        return result.rows[0];
    }

    static async updateLastLogin(id) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Users"
            SET "LastLoginDate" = NOW()
            WHERE "UserID" = $1
        `, [id]);
        return true;
    }

    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "Users"
            WHERE "IsActive" = TRUE
            ORDER BY "UserCode"
        `);
        return result.rows;
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "Users" (
                "UserCode", "Username", "Password", "FullName", "Email", "Phone", "Mobile",
                "Role", "Department", "Designation", "Address", "City", "State", "Pincode",
                "IsActive", "IsLocked", "IsConfirmed", "CreatedBy", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19)
            RETURNING "UserID"
        `, [
            data.UserCode,
            data.Username,
            data.Password,
            data.FullName,
            data.Email || '',
            data.Phone || '',
            data.Mobile || '',
            data.Role || 'User',
            data.Department || '',
            data.Designation || '',
            data.Address || '',
            data.City || '',
            data.State || '',
            data.Pincode || '',
            toBool(data.IsActive, true),
            toBool(data.IsLocked, false),
            toBool(data.IsConfirmed, false),
            data.CreatedBy || 'System',
            data.Remarks || ''
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Users"
            SET "UserCode" = $2,
                "Username" = $3,
                "Password" = $4,
                "FullName" = $5,
                "Email" = $6,
                "Phone" = $7,
                "Mobile" = $8,
                "Role" = $9,
                "Department" = $10,
                "Designation" = $11,
                "Address" = $12,
                "City" = $13,
                "State" = $14,
                "Pincode" = $15,
                "IsActive" = $16,
                "IsLocked" = $17,
                "IsConfirmed" = $18,
                "Remarks" = $19,
                "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [
            id,
            data.UserCode,
            data.Username,
            data.Password,
            data.FullName,
            data.Email || '',
            data.Phone || '',
            data.Mobile || '',
            data.Role || 'User',
            data.Department || '',
            data.Designation || '',
            data.Address || '',
            data.City || '',
            data.State || '',
            data.Pincode || '',
            toBool(data.IsActive, true),
            toBool(data.IsLocked, false),
            toBool(data.IsConfirmed, false),
            data.Remarks || ''
        ]);
        return this.getUserById(id);
    }

    static async delete(id) {
        const pool = getPool();
        const result = await pool.query(`
            UPDATE "Users"
            SET "IsActive" = FALSE, "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [id]);
        return result.rowCount > 0;
    }

    static async confirm(id) {
        const pool = getPool();
        const result = await pool.query(`
            UPDATE "Users"
            SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [id]);
        return result.rowCount > 0;
    }

    static async toggleLock(id, isLocked) {
        const pool = getPool();
        const result = await pool.query(`
            UPDATE "Users"
            SET "IsLocked" = $2, "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [id, toBool(isLocked, false)]);
        return result.rowCount > 0;
    }
}

module.exports = UserModel;
