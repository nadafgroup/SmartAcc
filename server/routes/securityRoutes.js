const express = require('express');
const router = express.Router();
const SecurityModel = require('../models/SecurityModel');

const clientIp = (req) => (req.headers['x-forwarded-for'] || req.socket?.remoteAddress || '').toString().split(',')[0].trim();

// ---- Roles ----
router.get('/roles', async (req, res) => {
    try {
        res.json({ success: true, data: await SecurityModel.getRoles() });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/roles', async (req, res) => {
    try {
        const data = await SecurityModel.createRole(req.body);
        await SecurityModel.logAudit({
            username: req.body.CreatedBy || 'Admin',
            action: 'ROLE_CREATED',
            module: 'Security',
            entityName: 'Roles',
            entityId: data.RoleID,
            details: `Created role ${data.RoleCode} (${data.RoleName})`,
            ip: clientIp(req)
        });
        res.status(201).json({ success: true, data, message: 'Role created successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.code === '23505' ? 'Role code already exists' : err.message });
    }
});

router.put('/roles/:id', async (req, res) => {
    try {
        const data = await SecurityModel.updateRole(req.params.id, req.body);
        await SecurityModel.logAudit({
            username: 'Admin',
            action: 'ROLE_UPDATED',
            module: 'Security',
            entityName: 'Roles',
            entityId: req.params.id,
            details: `Updated role ${data?.RoleCode} (${data?.RoleName})`,
            ip: clientIp(req)
        });
        res.json({ success: true, data, message: 'Role updated successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.code === '23505' ? 'Role code already exists' : err.message });
    }
});

router.delete('/roles/:id', async (req, res) => {
    try {
        const ok = await SecurityModel.deleteRole(req.params.id);
        if (!ok) return res.status(404).json({ success: false, message: 'Role not found' });
        await SecurityModel.logAudit({
            username: 'Admin',
            action: 'ROLE_DELETED',
            module: 'Security',
            entityName: 'Roles',
            entityId: req.params.id,
            details: `Deleted role ID ${req.params.id}`,
            ip: clientIp(req)
        });
        res.json({ success: true, message: 'Role deleted successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

// ---- Modules ----
router.get('/modules', async (req, res) => {
    try {
        res.json({ success: true, data: await SecurityModel.getModules() });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// ---- Role Permissions Matrix ----
router.get('/permissions/:roleId', async (req, res) => {
    try {
        res.json({ success: true, data: await SecurityModel.getPermissionsByRole(req.params.roleId) });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.put('/permissions/:roleId', async (req, res) => {
    try {
        const permissions = req.body.permissions || [];
        const data = await SecurityModel.savePermissionsByRole(req.params.roleId, permissions);
        await SecurityModel.logAudit({
            username: 'Admin',
            action: 'PERMISSIONS_UPDATED',
            module: 'Security',
            entityName: 'RolePermissions',
            entityId: req.params.roleId,
            details: `Updated ${permissions.length} module permissions for RoleID ${req.params.roleId}`,
            ip: clientIp(req)
        });
        res.json({ success: true, data, message: 'Role permissions saved successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

// ---- User Role Assignments & Password/Lock ----
router.get('/user-roles', async (req, res) => {
    try {
        res.json({ success: true, data: await SecurityModel.getUserRoles() });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/user-roles', async (req, res) => {
    try {
        const { userId, roleId } = req.body;
        await SecurityModel.assignUserRole(userId, roleId, 'Admin');
        await SecurityModel.logAudit({
            username: 'Admin',
            action: 'ROLE_ASSIGNED',
            module: 'Security',
            entityName: 'UserRoles',
            entityId: userId,
            details: `Assigned RoleID ${roleId} to UserID ${userId}`,
            ip: clientIp(req)
        });
        res.json({ success: true, message: 'Role assigned successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

router.post('/users/:id/reset-password', async (req, res) => {
    try {
        await SecurityModel.resetPassword(req.params.id, req.body.newPassword, req.body.mustChangePassword);
        await SecurityModel.logAudit({
            username: 'Admin',
            action: 'PASSWORD_RESET',
            module: 'Security',
            entityName: 'Users',
            entityId: req.params.id,
            details: `Password reset (salted scrypt hash updated) for UserID ${req.params.id}`,
            ip: clientIp(req)
        });
        res.json({ success: true, message: 'Password reset securely' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

router.post('/users/:id/toggle-lock', async (req, res) => {
    try {
        const updated = await SecurityModel.toggleLock(req.params.id, req.body.isLocked);
        await SecurityModel.logAudit({
            username: 'Admin',
            action: updated?.IsLocked ? 'USER_LOCKED' : 'USER_UNLOCKED',
            module: 'Security',
            entityName: 'Users',
            entityId: req.params.id,
            details: `User ${updated?.Username || req.params.id} ${updated?.IsLocked ? 'locked' : 'unlocked'}`,
            ip: clientIp(req)
        });
        res.json({ success: true, data: updated, message: updated?.IsLocked ? 'User locked' : 'User unlocked' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

// ---- Audit Logs ----
router.get('/audit-logs', async (req, res) => {
    try {
        const data = await SecurityModel.getAuditLogs({
            action: req.query.action,
            module: req.query.module,
            entity: req.query.entity,
            search: req.query.search,
            limit: req.query.limit
        });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/audit-entities', async (req, res) => {
    try {
        res.json({ success: true, data: await SecurityModel.getAuditEntities() });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// ---- Top-Level Module Access Control ----
router.get('/module-access', async (req, res) => {
    try {
        const data = await SecurityModel.getModuleAccess(req.query.userId, req.query.roleId);
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.put('/module-access', async (req, res) => {
    try {
        const { userId, roleId, modules } = req.body || {};
        const data = await SecurityModel.saveModuleAccess({ userId, roleId, modules });
        await SecurityModel.logAudit({
            username: 'Admin',
            action: 'MODULE_ACCESS_UPDATED',
            module: 'Security',
            entityName: 'UserModuleAccess',
            entityId: userId,
            details: `Updated module access for UserID ${userId} (RoleID ${roleId || '-'})`,
            ip: clientIp(req)
        });
        res.json({ success: true, data, message: 'Module access saved successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

router.get('/my-modules', async (req, res) => {
    try {
        const data = await SecurityModel.getAllowedModuleKeys(req.query.userId, req.query.roleId);
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

module.exports = router;
