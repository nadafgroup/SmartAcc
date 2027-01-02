const express = require('express');
const router = express.Router();
const PurchaseInvoiceModel = require('../models/PurchaseInvoiceModel');

router.get('/next-no', async (req, res) => {
    try {
        const invoiceNo = await PurchaseInvoiceModel.getNextInvoiceNo();
        res.json({ success: true, data: { InvoiceNo: invoiceNo } });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/', async (req, res) => {
    try {
        const data = await PurchaseInvoiceModel.getAll();
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.get('/:id', async (req, res) => {
    try {
        const data = await PurchaseInvoiceModel.getById(req.params.id);
        if (!data) return res.status(404).json({ success: false, message: 'Purchase invoice not found' });
        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/', async (req, res) => {
    try {
        const data = await PurchaseInvoiceModel.create(req.body);
        res.status(201).json({ success: true, data, message: 'Purchase invoice saved, stock updated & voucher posted!' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Invoice number already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.put('/:id', async (req, res) => {
    try {
        const data = await PurchaseInvoiceModel.update(Number(req.params.id), req.body);
        if (!data) return res.status(404).json({ success: false, message: 'Purchase invoice not found' });
        res.json({ success: true, data, message: 'Purchase invoice updated successfully!' });
    } catch (err) {
        const msg = err.code === '23505' ? 'Invoice number already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.delete('/:id', async (req, res) => {
    try {
        const ok = await PurchaseInvoiceModel.delete(req.params.id);
        if (!ok) return res.status(404).json({ success: false, message: 'Purchase invoice not found' });
        res.json({ success: true, message: 'Purchase invoice deleted & stock reversed' });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

module.exports = router;
