const express = require('express');
const router = express.Router();
const VoucherModel = require('../models/VoucherModel');

router.get('/next-no/:type', async (req, res) => {
    try {
        const voucherNo = await VoucherModel.getNextVoucherNo(req.params.type);
        res.json({ success: true, data: { VoucherNo: voucherNo } });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/', async (req, res) => {
    try {
        const data = await VoucherModel.getAll({
            type: req.query.type,
            from: req.query.from,
            to: req.query.to
        });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/:id', async (req, res) => {
    try {
        const data = await VoucherModel.getById(req.params.id);
        if (!data) return res.status(404).json({ success: false, message: 'Voucher not found' });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/', async (req, res) => {
    try {
        const data = await VoucherModel.create(req.body);
        res.status(201).json({ success: true, data, message: 'Voucher posted successfully' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Voucher number already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.put('/:id', async (req, res) => {
    try {
        const data = await VoucherModel.update(req.params.id, req.body);
        res.json({ success: true, data, message: 'Voucher updated successfully' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Voucher number already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.delete('/:id', async (req, res) => {
    try {
        const ok = await VoucherModel.delete(req.params.id);
        if (!ok) return res.status(404).json({ success: false, message: 'Voucher not found' });
        res.json({ success: true, message: 'Voucher deleted successfully' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

module.exports = router;
