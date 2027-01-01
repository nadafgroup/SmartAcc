const express = require('express');
const router = express.Router();
const UnitModel = require('../models/UnitModel');

router.get('/', async (req, res) => {
    try {
        const data = await UnitModel.getAll();
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/:id', async (req, res) => {
    try {
        const data = await UnitModel.getById(req.params.id);
        if (!data) return res.status(404).json({ success: false, message: 'Unit not found' });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/', async (req, res) => {
    try {
        const data = await UnitModel.create(req.body);
        res.status(201).json({ success: true, data, message: 'Unit created successfully' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Unit code already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.put('/:id', async (req, res) => {
    try {
        const data = await UnitModel.update(req.params.id, req.body);
        res.json({ success: true, data, message: 'Unit updated successfully' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Unit code already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.delete('/:id', async (req, res) => {
    try {
        const ok = await UnitModel.delete(req.params.id);
        if (!ok) return res.status(404).json({ success: false, message: 'Unit not found' });
        res.json({ success: true, message: 'Unit deleted successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

module.exports = router;
