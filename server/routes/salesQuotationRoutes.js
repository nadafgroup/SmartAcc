const express = require('express');
const router = express.Router();
const SalesQuotationModel = require('../models/SalesQuotationModel');

router.get('/next-no', async (req, res) => {
    try { res.json({ success: true, data: { QuotationNo: await SalesQuotationModel.getNextQuotationNo() } }); }
    catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/pending-items', async (req, res) => {
    try { res.json({ success: true, data: await SalesQuotationModel.getPendingItems(req.query.customerId) }); }
    catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/', async (req, res) => {
    try { res.json({ success: true, data: await SalesQuotationModel.getAll() }); }
    catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/:id', async (req, res) => {
    try {
        const data = await SalesQuotationModel.getById(Number(req.params.id));
        if (!data) return res.status(404).json({ success: false, message: 'Sales quotation not found' });
        res.json({ success: true, data });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.post('/', async (req, res) => {
    try { res.status(201).json({ success: true, data: await SalesQuotationModel.create(req.body), message: 'Sales quotation created successfully!' }); }
    catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Quotation number already exists' : err.message }); }
});

router.put('/:id', async (req, res) => {
    try {
        const data = await SalesQuotationModel.update(Number(req.params.id), req.body);
        if (!data) return res.status(404).json({ success: false, message: 'Sales quotation not found' });
        res.json({ success: true, data, message: 'Sales quotation updated successfully!' });
    } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Quotation number already exists' : err.message }); }
});

router.delete('/:id', async (req, res) => {
    try {
        const ok = await SalesQuotationModel.delete(Number(req.params.id));
        if (!ok) return res.status(404).json({ success: false, message: 'Sales quotation not found' });
        res.json({ success: true, message: 'Sales quotation deleted successfully' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

module.exports = router;
