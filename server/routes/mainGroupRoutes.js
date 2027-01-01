const express = require('express');
const router = express.Router();
const { getPool, toBool } = require('../config/database');

router.get('/', async (req, res) => {
    try {
        const r = await getPool().query(`
            SELECT m.*,
                   pg."PrimaryGroupName",
                   pg."MgHead",
                   pg."NatureOfAccount",
                   (SELECT COUNT(*) FROM "AccountGroups" g WHERE g."MainGroupID" = m."MainGroupID") AS "SubGroupCount"
            FROM "MainGroups" m
            LEFT JOIN "PrimaryGroups" pg ON m."PrimaryGroupID" = pg."PrimaryGroupID"
            ORDER BY m."SrNo", m."LegacyGrpCode", m."MainGroupCode"
        `);
        res.json({ success: true, data: r.rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.post('/', async (req, res) => {
    try {
        const b = req.body || {};
        const r = await getPool().query(`
            INSERT INTO "MainGroups" ("MainGroupCode", "MainGroupName", "PrimaryGroupID", "SrNo", "IsActive")
            VALUES ($1, $2, $3, $4, $5) RETURNING *
        `, [b.MainGroupCode.trim(), b.MainGroupName.trim(), b.PrimaryGroupID ? Number(b.PrimaryGroupID) : null, Number(b.SrNo || 0), toBool(b.IsActive, true)]);
        res.status(201).json({ success: true, data: r.rows[0], message: 'Main group created!' });
    } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Group code already exists' : err.message }); }
});

router.put('/:id', async (req, res) => {
    try {
        const b = req.body || {};
        const r = await getPool().query(`
            UPDATE "MainGroups"
            SET "MainGroupCode" = $2, "MainGroupName" = $3, "PrimaryGroupID" = $4, "SrNo" = $5, "IsActive" = $6, "ModifiedDate" = NOW()
            WHERE "MainGroupID" = $1 RETURNING *
        `, [req.params.id, b.MainGroupCode.trim(), b.MainGroupName.trim(), b.PrimaryGroupID ? Number(b.PrimaryGroupID) : null, Number(b.SrNo || 0), toBool(b.IsActive, true)]);
        res.json({ success: true, data: r.rows[0], message: 'Main group updated!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

router.delete('/:id', async (req, res) => {
    try {
        await getPool().query(`DELETE FROM "MainGroups" WHERE "MainGroupID" = $1`, [req.params.id]);
        res.json({ success: true, message: 'Main group deleted!' });
    } catch (err) {
        const msg = err.code === '23503' ? 'Cannot delete because Account Groups (mst003) reference this Main Group.' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

module.exports = router;
