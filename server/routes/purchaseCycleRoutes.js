const express = require('express');
const { PurchaseCycleModel } = require('../models/PurchaseCycleModel');

function createPurchaseOrderRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { PONo: await PurchaseCycleModel.getNextPONo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/pending-items', async (req, res) => {
        try { res.json({ success: true, data: await PurchaseCycleModel.getPendingPOItems(req.query.supplierId) }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await PurchaseCycleModel.getPOs() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.getPOById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Purchase order not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.createPO(req.body);
            res.status(201).json({ success: true, data, message: 'Purchase order created successfully!' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.code === '23505' ? 'PO number already exists' : err.message });
        }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.updatePO(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Purchase order not found' });
            res.json({ success: true, data, message: 'Purchase order updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'PO number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await PurchaseCycleModel.deletePO(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Purchase order not found' });
            res.json({ success: true, message: 'Purchase order deleted successfully' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createPurchaseInwardRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { InwardNo: await PurchaseCycleModel.getNextInwardNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/pending-items', async (req, res) => {
        try { res.json({ success: true, data: await PurchaseCycleModel.getPendingInwardItems(req.query.supplierId) }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await PurchaseCycleModel.getInwards() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.getInwardById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Inward GRN not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.createInward(req.body);
            res.status(201).json({ success: true, data, message: 'Inward GRN saved, stock updated & PO pending qty adjusted!' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.code === '23505' ? 'Inward number already exists' : err.message });
        }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.updateInward(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Inward GRN not found' });
            res.json({ success: true, data, message: 'Inward GRN updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Inward number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await PurchaseCycleModel.deleteInward(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Inward GRN not found' });
            res.json({ success: true, message: 'Inward deleted, stock & PO status reversed' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createPurchaseReturnRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { ReturnNo: await PurchaseCycleModel.getNextReturnNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await PurchaseCycleModel.getReturns() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.getReturnById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Purchase return not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.createReturn(req.body);
            res.status(201).json({ success: true, data, message: 'Purchase return saved, stock reduced & debit note posted!' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.code === '23505' ? 'Return number already exists' : err.message });
        }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.updateReturn(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Purchase return not found' });
            res.json({ success: true, data, message: 'Purchase return updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Return number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await PurchaseCycleModel.deleteReturn(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Purchase return not found' });
            res.json({ success: true, message: 'Purchase return deleted & stock restored' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createOtherPurchaseRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { BillNo: await PurchaseCycleModel.getNextOtherBillNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await PurchaseCycleModel.getOtherPurchases() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.getOtherPurchaseById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Other purchase bill not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.createOtherPurchase(req.body);
            res.status(201).json({ success: true, data, message: 'Service / Asset / Expense bill saved & voucher posted!' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.code === '23505' ? 'Bill number already exists' : err.message });
        }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await PurchaseCycleModel.updateOtherPurchase(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Other purchase bill not found' });
            res.json({ success: true, data, message: 'Other purchase bill updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Bill number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await PurchaseCycleModel.deleteOtherPurchase(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Other purchase bill not found' });
            res.json({ success: true, message: 'Other purchase bill deleted & voucher removed' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

module.exports = {
    purchaseOrderRoutes: createPurchaseOrderRouter(),
    purchaseInwardRoutes: createPurchaseInwardRouter(),
    purchaseReturnRoutes: createPurchaseReturnRouter(),
    otherPurchaseRoutes: createOtherPurchaseRouter()
};
