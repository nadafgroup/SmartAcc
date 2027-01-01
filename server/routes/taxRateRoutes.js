const express = require('express');
const router = express.Router();
const TaxRateModel = require('../models/TaxRateModel');

router.get('/', async (req, res) => {
    try {
        const data = await TaxRateModel.getAll();
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/:id', async (req, res) => {
    try {
        const data = await TaxRateModel.getById(req.params.id);
        if (!data) return res.status(404).json({ success: false, message: 'Tax rate not found' });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/', async (req, res) => {
    try {
        const data = await TaxRateModel.create(req.body);
        res.status(201).json({ success: true, data, message: 'Tax rate created successfully' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Tax code already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.put('/:id', async (req, res) => {
    try {
        const data = await TaxRateModel.update(req.params.id, req.body);
        res.json({ success: true, data, message: 'Tax rate updated successfully' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Tax code already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.delete('/:id', async (req, res) => {
    try {
        const ok = await TaxRateModel.delete(req.params.id);
        if (!ok) return res.status(404).json({ success: false, message: 'Tax rate not found' });
        res.json({ success: true, message: 'Tax rate deleted successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

module.exports = router;
