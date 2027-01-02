const express = require('express');
const crypto = require('crypto');
const router = express.Router();
const { getPool } = require('../config/database');
const UserModel = require('../models/UserModel');
const SecurityModel = require('../models/SecurityModel');
const { decodeAuthToken, resolveUserRole } = require('../utils/permissionMiddleware');
const { hashPassword, verifyPassword } = require('../utils/password');

const clientIp = (req) => (req.headers['x-forwarded-for'] || req.socket?.remoteAddress || '').toString().split(',')[0].trim();
const hashToken = (token) => crypto.createHash('sha256').update(String(token)).digest('hex');
const maskEmail = (email) => {
    const [u, d] = String(email || '').split('@');
    if (!u || !d) return '***';
    return `${u.slice(0, Math.min(2, u.length))}${'*'.repeat(Math.max(2, u.length - 2))}@${d}`;
};

router.post('/login', async (req, res) => {
    try {
        const { username, password } = req.body;
        const ip = clientIp(req);

        if (!username || !password) {
            return res.status(400).json({ success: false, message: 'Username and password are required' });
        }

        const pool = getPool();
        const uRes = await pool.query(`
            SELECT u."UserID", u."Username", u."Password", u."PasswordHash", u."FullName", u."Email",
                   u."Role", u."RoleID", u."IsActive", u."IsLocked", u."FailedLoginAttempts",
                   r."RoleCode", r."RoleName"
            FROM "Users" u
            LEFT JOIN "Roles" r ON u."RoleID" = r."RoleID"
            WHERE LOWER(u."Username") = LOWER($1)
        `, [username.trim()]);

        const user = uRes.rows[0];
        if (!user) {
            await SecurityModel.logAudit({ username, action: 'LOGIN_FAILED', module: 'Auth', entityName: 'Users', details: 'Unknown username', ip });
            return res.status(401).json({ success: false, message: 'Invalid username or password' });
        }

        if (!user.IsActive) {
            await SecurityModel.logAudit({ userId: user.UserID, username: user.Username, action: 'LOGIN_BLOCKED', module: 'Auth', entityName: 'Users', entityId: user.UserID, details: 'Account is inactive', ip });
            return res.status(403).json({ success: false, message: 'Account is inactive. Contact administrator.' });
        }

        if (user.IsLocked) {
            await SecurityModel.logAudit({ userId: user.UserID, username: user.Username, action: 'LOGIN_BLOCKED', module: 'Auth', entityName: 'Users', entityId: user.UserID, details: 'Account is locked', ip });
            return res.status(403).json({ success: false, message: 'Account is locked. Contact administrator.' });
        }

        // Verify salted scrypt hash first, fallback to legacy plaintext password (and auto-upgrade to hash!)
        let valid = false;
        if (user.PasswordHash) {
            valid = verifyPassword(password, user.PasswordHash);
        } else {
            valid = user.Password === password;
            if (valid) {
                await pool.query(`UPDATE "Users" SET "PasswordHash" = $2 WHERE "UserID" = $1`, [user.UserID, hashPassword(password)]);
            }
        }

        if (!valid) {
            const attempts = Number(user.FailedLoginAttempts || 0) + 1;
            const shouldLock = attempts >= 5;
            await pool.query(
                `UPDATE "Users" SET "FailedLoginAttempts" = $2, "IsLocked" = $3 WHERE "UserID" = $1`,
                [user.UserID, attempts, shouldLock]
            );
            await SecurityModel.logAudit({
                userId: user.UserID, username: user.Username,
                action: shouldLock ? 'USER_LOCKED' : 'LOGIN_FAILED',
                module: 'Auth', entityName: 'Users', entityId: user.UserID,
                details: shouldLock ? `Locked after ${attempts} failed attempts` : `Wrong password (attempt ${attempts})`,
                ip
            });
            return res.status(401).json({
                success: false,
                message: shouldLock ? 'Account locked after 5 failed attempts.' : 'Invalid username or password'
            });
        }

        await pool.query(`UPDATE "Users" SET "LastLoginDate" = NOW(), "FailedLoginAttempts" = 0 WHERE "UserID" = $1`, [user.UserID]);

        const permissions = user.RoleID ? await SecurityModel.getPermissionsByRole(user.RoleID) : [];

        const userData = {
            id: user.UserID,
            username: user.Username,
            fullName: user.FullName,
            email: user.Email,
            role: user.RoleName || user.Role,
            roleCode: user.RoleCode || 'USER',
            roleId: user.RoleID,
            permissions
        };

        const token = Buffer.from(JSON.stringify({
            userId: user.UserID,
            username: user.Username,
            roleCode: userData.roleCode,
            timestamp: Date.now()
        })).toString('base64');

        await SecurityModel.logAudit({
            userId: user.UserID, username: user.Username,
            action: 'LOGIN_SUCCESS', module: 'Auth',
            entityName: 'Users', entityId: user.UserID,
            details: `Signed in as ${userData.role}`, ip
        });

        res.json({ success: true, data: userData, token, message: 'Login successful' });
    } catch (err) {
        console.error('Login error:', err);
        res.status(500).json({ success: false, message: 'Error during login', error: err.message });
    }
});

router.get('/my-permissions', async (req, res) => {
    try {
        const decoded = decodeAuthToken(req);
        if (!decoded) return res.status(401).json({ success: false, message: 'Not authenticated' });
        const user = await resolveUserRole(decoded.userId);
        if (!user) return res.status(401).json({ success: false, message: 'User not found' });
        const permissions = user.RoleID ? await SecurityModel.getPermissionsByRole(user.RoleID) : [];
        res.json({
            success: true,
            data: {
                userId: user.UserID,
                username: user.Username,
                roleId: user.RoleID,
                roleCode: user.RoleCode || 'USER',
                roleName: user.RoleName || '',
                permissions
            }
        });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/verify', async (req, res) => {
    try {
        const { token } = req.body;
        if (!token) return res.status(401).json({ success: false, message: 'No token provided' });
        const decoded = JSON.parse(Buffer.from(token, 'base64').toString());
        const user = await UserModel.getUserById(decoded.userId);
        if (!user) return res.status(401).json({ success: false, message: 'Invalid token' });
        res.json({ success: true, data: user, message: 'Token verified' });
    } catch (err) {
        return res.status(401).json({ success: false, message: 'Invalid token' });
    }
});

router.post('/logout', async (req, res) => {
    await SecurityModel.logAudit({
        username: req.body?.username || 'User',
        action: 'LOGOUT',
        module: 'Auth',
        entityName: 'Users',
        details: 'Signed out',
        ip: clientIp(req)
    });
    res.json({ success: true, message: 'Logged out successfully' });
});

// ---- Forgot Password (Email Reference -> 6-digit OTP + Reset Token) ----
router.post('/forgot-password', async (req, res) => {
    try {
        const email = String(req.body?.email || '').trim();
        const ip = clientIp(req);
        if (!email || !email.includes('@')) {
            return res.status(400).json({ success: false, message: 'Please enter a valid registered email address.' });
        }

        const pool = getPool();
        const uRes = await pool.query(`
            SELECT "UserID", "Username", "FullName", "Email", "IsActive"
            FROM "Users"
            WHERE LOWER("Email") = LOWER($1)
            LIMIT 1
        `, [email]);

        const user = uRes.rows[0];
        if (!user) {
            await SecurityModel.logAudit({
                username: email, action: 'PASSWORD_RESET_UNKNOWN_EMAIL',
                module: 'Auth', entityName: 'Users',
                details: `Password reset requested for unregistered email`, ip
            });
            return res.status(404).json({
                success: false,
                message: 'No active account was found with that email address.'
            });
        }

        if (!user.IsActive) {
            return res.status(403).json({ success: false, message: 'This account is inactive. Contact your administrator.' });
        }

        // Invalidate previous unused tokens for this user
        await pool.query(`UPDATE "PasswordResetTokens" SET "UsedAt" = NOW() WHERE "UserID" = $1 AND "UsedAt" IS NULL`, [user.UserID]);

        const rawToken = crypto.randomBytes(24).toString('hex');
        const tokenHash = hashToken(rawToken);
        const otpCode = String(crypto.randomInt(100000, 999999));
        const expiresAt = new Date(Date.now() + 15 * 60 * 1000);

        await pool.query(`
            INSERT INTO "PasswordResetTokens" ("UserID", "Email", "ResetCode", "TokenHash", "ExpiresAt", "IPAddress")
            VALUES ($1, $2, $3, $4, $5, $6)
        `, [user.UserID, user.Email, otpCode, tokenHash, expiresAt.toISOString(), ip]);

        const baseUrl = req.headers.origin || 'http://localhost:4200';
        const resetUrl = `${baseUrl}/forgot-password?token=${rawToken}&email=${encodeURIComponent(user.Email)}`;
        const emailMasked = maskEmail(user.Email);

        console.log(`\n📧 [BizNex ERP Password Reset Email Reference]`);
        console.log(`   To: ${user.Email} (${user.Username})`);
        console.log(`   6-Digit Code: ${otpCode}`);
        console.log(`   Reset Link: ${resetUrl}`);
        console.log(`   Expires in: 15 minutes\n`);

        await SecurityModel.logAudit({
            userId: user.UserID, username: user.Username,
            action: 'PASSWORD_RESET_REQUESTED', module: 'Auth',
            entityName: 'Users', entityId: user.UserID,
            details: `Reset reference sent to ${emailMasked} (expires in 15 min)`, ip
        });

        res.json({
            success: true,
            message: `A 6-digit reset code and link reference have been prepared for ${emailMasked}.`,
            data: {
                email: user.Email,
                emailMasked,
                expiresInMinutes: 15,
                // Dev preview since local SMTP server is not configured
                emailMode: process.env.SMTP_HOST ? 'smtp' : 'local-preview',
                previewCode: process.env.SMTP_HOST ? undefined : otpCode,
                previewLink: process.env.SMTP_HOST ? undefined : resetUrl
            }
        });
    } catch (err) {
        console.error('Forgot password error:', err);
        res.status(500).json({ success: false, message: 'Unable to process password reset request.' });
    }
});

// ---- Reset Password using Email + 6-digit Code OR URL Token ----
router.post('/reset-password', async (req, res) => {
    try {
        const email = String(req.body?.email || '').trim();
        const code = String(req.body?.code || '').trim();
        const token = String(req.body?.token || '').trim();
        const newPassword = String(req.body?.newPassword || '');
        const ip = clientIp(req);

        if (!newPassword || newPassword.length < 6) {
            return res.status(400).json({ success: false, message: 'New password must be at least 6 characters long.' });
        }
        if (!token && (!email || !code)) {
            return res.status(400).json({ success: false, message: 'Enter your registered email and 6-digit reset code.' });
        }

        const pool = getPool();
        let tRes;
        if (token) {
            tRes = await pool.query(`
                SELECT t.*, u."Username"
                FROM "PasswordResetTokens" t
                INNER JOIN "Users" u ON t."UserID" = u."UserID"
                WHERE t."TokenHash" = $1 AND t."UsedAt" IS NULL AND t."ExpiresAt" > NOW()
                ORDER BY t."TokenID" DESC LIMIT 1
            `, [hashToken(token)]);
        } else {
            tRes = await pool.query(`
                SELECT t.*, u."Username"
                FROM "PasswordResetTokens" t
                INNER JOIN "Users" u ON t."UserID" = u."UserID"
                WHERE LOWER(t."Email") = LOWER($1) AND t."ResetCode" = $2
                  AND t."UsedAt" IS NULL AND t."ExpiresAt" > NOW()
                ORDER BY t."TokenID" DESC LIMIT 1
            `, [email, code]);
        }

        const rec = tRes.rows[0];
        if (!rec) {
            return res.status(400).json({ success: false, message: 'Invalid or expired reset code / link. Please request a new one.' });
        }

        const hashed = hashPassword(newPassword);
        await pool.query(`
            UPDATE "Users"
            SET "Password" = $2,
                "PasswordHash" = $3,
                "FailedLoginAttempts" = 0,
                "IsLocked" = FALSE,
                "MustChangePassword" = FALSE,
                "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [rec.UserID, newPassword, hashed]);

        await pool.query(`UPDATE "PasswordResetTokens" SET "UsedAt" = NOW() WHERE "TokenID" = $1`, [rec.TokenID]);

        await SecurityModel.logAudit({
            userId: rec.UserID, username: rec.Username,
            action: 'PASSWORD_RESET_COMPLETED', module: 'Auth',
            entityName: 'Users', entityId: rec.UserID,
            details: `Password reset via email reference (${maskEmail(rec.Email)})`, ip
        });

        res.json({ success: true, message: 'Your password has been reset successfully. You can now sign in.' });
    } catch (err) {
        console.error('Reset password error:', err);
        res.status(500).json({ success: false, message: 'Unable to reset password.' });
    }
});

// ---- Change Password (Authenticated User) ----
router.post('/change-password', async (req, res) => {
    try {
        const userId = req.body?.userId ? Number(req.body.userId) : null;
        const username = String(req.body?.username || '').trim();
        const currentPassword = String(req.body?.currentPassword || '');
        const newPassword = String(req.body?.newPassword || '');
        const ip = clientIp(req);

        if ((!userId && !username) || !currentPassword || !newPassword) {
            return res.status(400).json({ success: false, message: 'Current password and new password are required.' });
        }
        if (newPassword.length < 6) {
            return res.status(400).json({ success: false, message: 'New password must be at least 6 characters long.' });
        }
        if (newPassword === currentPassword) {
            return res.status(400).json({ success: false, message: 'New password must be different from your current password.' });
        }

        const pool = getPool();
        const uRes = userId
            ? await pool.query(`SELECT "UserID", "Username", "Password", "PasswordHash" FROM "Users" WHERE "UserID" = $1`, [userId])
            : await pool.query(`SELECT "UserID", "Username", "Password", "PasswordHash" FROM "Users" WHERE LOWER("Username") = LOWER($1)`, [username]);
        const user = uRes.rows[0];
        if (!user) return res.status(404).json({ success: false, message: 'User account not found.' });

        const ok = user.PasswordHash
            ? verifyPassword(currentPassword, user.PasswordHash)
            : user.Password === currentPassword;
        if (!ok) {
            await SecurityModel.logAudit({
                userId: user.UserID, username: user.Username,
                action: 'PASSWORD_CHANGE_FAILED', module: 'Auth',
                entityName: 'Users', entityId: user.UserID,
                details: 'Incorrect current password supplied', ip
            });
            return res.status(401).json({ success: false, message: 'Current password is incorrect.' });
        }

        const hashed = hashPassword(newPassword);
        await pool.query(`
            UPDATE "Users"
            SET "Password" = $2,
                "PasswordHash" = $3,
                "MustChangePassword" = FALSE,
                "ModifiedDate" = NOW()
            WHERE "UserID" = $1
        `, [user.UserID, newPassword, hashed]);

        await SecurityModel.logAudit({
            userId: user.UserID, username: user.Username,
            action: 'PASSWORD_CHANGED', module: 'Auth',
            entityName: 'Users', entityId: user.UserID,
            details: `Password changed by user (salted scrypt hash updated)`, ip
        });

        res.json({ success: true, message: 'Password changed successfully!' });
    } catch (err) {
        console.error('Change password error:', err);
        res.status(500).json({ success: false, message: 'Unable to change password.' });
    }
});

module.exports = router;
