const express = require('express');
const router = express.Router();
const FinanceNoteModel = require('../models/FinanceNoteModel');

router.get('/next-no/:type', async (req, res) => {
    try {
        const type = req.params.type === 'DebitNote' ? 'DebitNote' : 'CreditNote';
        const noteNo = await FinanceNoteModel.getNextNoteNo(type);
        res.json({ success: true, data: { NoteNo: noteNo } });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/', async (req, res) => {
    try {
        const data = await FinanceNoteModel.getAll(req.query.type || null);
        res.json({ success: true, data });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/:id', async (req, res) => {
    try {
        const data = await FinanceNoteModel.getById(Number(req.params.id));
        if (!data) return res.status(404).json({ success: false, message: 'Note not found' });
        res.json({ success: true, data });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.post('/', async (req, res) => {
    try {
        const data = await FinanceNoteModel.create(req.body);
        const label = data.NoteType === 'DebitNote' ? 'Debit Note' : 'Credit Note';
        res.status(201).json({ success: true, data, message: `${label} saved & balanced voucher posted!` });
    } catch (err) {
        const msg = err.code === '23505' ? 'Note number already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.put('/:id', async (req, res) => {
    try {
        const data = await FinanceNoteModel.update(Number(req.params.id), req.body);
        if (!data) return res.status(404).json({ success: false, message: 'Note not found' });
        const label = data.NoteType === 'DebitNote' ? 'Debit Note' : 'Credit Note';
        res.json({ success: true, data, message: `${label} updated & balanced voucher re-posted!` });
    } catch (err) {
        const msg = err.code === '23505' ? 'Note number already exists' : err.message;
        res.status(400).json({ success: false, message: msg });
    }
});

router.delete('/:id', async (req, res) => {
    try {
        const ok = await FinanceNoteModel.delete(Number(req.params.id));
        if (!ok) return res.status(404).json({ success: false, message: 'Note not found' });
        res.json({ success: true, message: 'Note deleted & linked voucher reversed' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

module.exports = router;
