const express = require('express');
const M = require('../models/ExtraMastersModel');

function crudRouter(listFn, saveFn, delFn, label) {
    const r = express.Router();
    r.get('/', async (_req, res) => {
        try { res.json({ success: true, data: await listFn() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    r.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await saveFn(null, req.body), message: `${label} created!` }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? `${label} already exists` : err.message }); }
    });
    r.put('/:id', async (req, res) => {
        try {
            const d = await saveFn(Number(req.params.id), req.body);
            if (!d) return res.status(404).json({ success: false, message: `${label} not found` });
            res.json({ success: true, data: d, message: `${label} updated!` });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? `${label} already exists` : err.message }); }
    });
    r.delete('/:id', async (req, res) => {
        try {
            const ok = await delFn(Number(req.params.id));
            if (!ok) return res.status(404).json({ success: false, message: `${label} not found` });
            res.json({ success: true, message: `${label} deleted` });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return r;
}

const productOpeningRoutes = express.Router();
productOpeningRoutes.get('/', async (req, res) => {
    try {
        const result = await M.getProductOpenings({
            groupId: req.query.groupId,
            departmentId: req.query.departmentId,
            godownId: req.query.godownId,
            search: req.query.search
        });
        res.json({ success: true, ...result, data: result.rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});
productOpeningRoutes.post('/', async (req, res) => {
    try { res.status(201).json({ success: true, data: await M.saveProductOpening(null, req.body), message: 'Product opening saved!' }); }
    catch (err) { res.status(400).json({ success: false, message: err.message }); }
});
productOpeningRoutes.put('/:id', async (req, res) => {
    try {
        const d = await M.saveProductOpening(Number(req.params.id), req.body);
        if (!d) return res.status(404).json({ success: false, message: 'Product opening not found' });
        res.json({ success: true, data: d, message: 'Product opening updated!' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});
productOpeningRoutes.delete('/:id', async (req, res) => {
    try {
        const ok = await M.deleteProductOpening(Number(req.params.id));
        if (!ok) return res.status(404).json({ success: false, message: 'Product opening not found' });
        res.json({ success: true, message: 'Product opening deleted' });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

const priceListRoutes = express.Router();
priceListRoutes.get('/', async (req, res) => {
    try { res.json({ success: true, data: await M.getPriceList(req.query.mfgId || null) }); }
    catch (err) { res.status(500).json({ success: false, message: err.message }); }
});
priceListRoutes.post('/bulk', async (req, res) => {
    try {
        const result = await M.bulkUpdatePriceList(req.body.rows || []);
        res.json({ success: true, data: result, message: `Updated prices for ${result.updated} product(s)!` });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

module.exports = {
    godownRoutes: crudRouter(() => M.getGodowns(), (id, b) => M.saveGodown(id, b), (id) => M.deleteGodown(id), 'Godown'),
    departmentRoutes: crudRouter(() => M.getDepartments(), (id, b) => M.saveDepartment(id, b), (id) => M.deleteDepartment(id), 'Department'),
    productOpeningRoutes,
    transportRoutes: crudRouter(() => M.getTransports(), (id, b) => M.saveTransport(id, b), (id) => M.deleteTransport(id), 'Transport'),
    narrationRoutes: crudRouter(() => M.getNarrations(), (id, b) => M.saveNarration(id, b), (id) => M.deleteNarration(id), 'Narration'),
    priceListRoutes
};
