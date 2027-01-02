const express = require('express');
const M = require('../models/ProductCatalogModel');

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

const productTitleRoutes = crudRouter(() => M.getTitlesAll(), (id, b) => M.saveTitle(id, b), (id) => M.deleteTitle(id), 'Product Title');
productTitleRoutes.post('/bulk-hsn', async (req, res) => {
    try {
        const result = await M.bulkUpdateTitleHsn(req.body.updates || []);
        res.json({ success: true, data: result, message: `Updated HSN codes for ${result.updated} product title(s)!` });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

const productGstRateRoutes = express.Router();
productGstRateRoutes.get('/', async (req, res) => {
    try {
        const data = await M.getGstRates(req.query.from || null, req.query.gstUnderReg || 'Regular', req.query.groupId || null);
        res.json({ success: true, data });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});
productGstRateRoutes.post('/bulk', async (req, res) => {
    try {
        const { effectiveDate, gstUnderReg, rows } = req.body || {};
        const result = await M.bulkUpdateGstRates(effectiveDate, gstUnderReg, rows || []);
        res.json({ success: true, data: result, message: `Updated GST rates for ${result.updated} product title(s)!` });
    } catch (err) { res.status(400).json({ success: false, message: err.message }); }
});

module.exports = {
    hsnMasterRoutes: crudRouter(() => M.getHsnAll(), (id, b) => M.saveHsn(id, b), (id) => M.deleteHsn(id), 'HSN / SAC'),
    manufacturerRoutes: crudRouter(() => M.getMfgAll(), (id, b) => M.saveMfg(id, b), (id) => M.deleteMfg(id), 'Manufacturer'),
    productTechnicalRoutes: crudRouter(() => M.getTechAll(), (id, b) => M.saveTech(id, b), (id) => M.deleteTech(id), 'Technical Content'),
    productGroupRoutes: crudRouter(() => M.getGroupsAll(), (id, b) => M.saveGroup(id, b), (id) => M.deleteGroup(id), 'Product Group'),
    productTitleRoutes,
    productGstRateRoutes
};
