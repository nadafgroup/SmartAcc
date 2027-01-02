const express = require('express');
const BranchTradeModel = require('../models/BranchTradeModel');

function createBranchSalesRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { SaleNo: await BranchTradeModel.getNextSaleNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/pending-items', async (req, res) => {
        try { res.json({ success: true, data: await BranchTradeModel.getPendingSaleItems(req.query.fromBranchId) }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await BranchTradeModel.getSales() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await BranchTradeModel.getSaleById(Number(req.params.id));
            if (!data) return res.status(404).json({ success: false, message: 'Branch sale not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await BranchTradeModel.createSale(req.body), message: 'Branch sale dispatched & stock updated!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Sale number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await BranchTradeModel.updateSale(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Branch sale not found' });
            res.json({ success: true, data, message: 'Branch sale updated & stock adjusted!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Sale number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await BranchTradeModel.deleteSale(Number(req.params.id));
            if (!ok) return res.status(404).json({ success: false, message: 'Branch sale not found' });
            res.json({ success: true, message: 'Branch sale deleted & stock restored' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createBranchPurchasesRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { PurchaseNo: await BranchTradeModel.getNextPurchaseNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await BranchTradeModel.getPurchases() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await BranchTradeModel.getPurchaseById(Number(req.params.id));
            if (!data) return res.status(404).json({ success: false, message: 'Branch purchase not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await BranchTradeModel.createPurchase(req.body), message: 'Branch purchase received & stock updated!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Purchase number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await BranchTradeModel.updatePurchase(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Branch purchase not found' });
            res.json({ success: true, data, message: 'Branch purchase updated & stock adjusted!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Purchase number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await BranchTradeModel.deletePurchase(Number(req.params.id));
            if (!ok) return res.status(404).json({ success: false, message: 'Branch purchase not found' });
            res.json({ success: true, message: 'Branch purchase deleted & references reversed' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

module.exports = {
    branchSalesRoutes: createBranchSalesRouter(),
    branchPurchaseRoutes: createBranchPurchasesRouter()
};
