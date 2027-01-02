const express = require('express');
const { SalesCycleModel } = require('../models/SalesCycleModel');
const { getBatches } = require('../models/BatchStockHelper');

function createBatchRouter() {
    const router = express.Router();
    router.get('/', async (req, res) => {
        try {
            const data = await getBatches({
                productId: req.query.productId || null,
                includeZero: req.query.includeZero === 'true'
            });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    return router;
}

function createSalesOrderRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { SONo: await SalesCycleModel.getNextSONo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/pending-items', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getPendingSOItems(req.query.customerId) }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getSOs() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.getSOById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Sales order not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await SalesCycleModel.createSO(req.body), message: 'Sales order created successfully!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'SO number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.updateSO(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Sales order not found' });
            res.json({ success: true, data, message: 'Sales order updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'SO number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await SalesCycleModel.deleteSO(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Sales order not found' });
            res.json({ success: true, message: 'Sales order deleted successfully' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createDeliveryChallanRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { ChallanNo: await SalesCycleModel.getNextChallanNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/pending-items', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getPendingChallanItems(req.query.customerId) }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getChallans() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.getChallanById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Delivery challan not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await SalesCycleModel.createChallan(req.body), message: 'Delivery challan saved, stock & batch updated!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Challan number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.updateChallan(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Delivery challan not found' });
            res.json({ success: true, data, message: 'Delivery challan updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Challan number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await SalesCycleModel.deleteChallan(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Delivery challan not found' });
            res.json({ success: true, message: 'Delivery challan deleted & stock restored' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createSalesInvoiceRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { InvoiceNo: await SalesCycleModel.getNextInvoiceNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getInvoices() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.getInvoiceById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Sales invoice not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await SalesCycleModel.createInvoice(req.body), message: 'Sales invoice saved, stock updated & voucher posted!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Invoice number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.updateInvoice(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Sales invoice not found' });
            res.json({ success: true, data, message: 'Sales invoice updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Invoice number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await SalesCycleModel.deleteInvoice(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Sales invoice not found' });
            res.json({ success: true, message: 'Sales invoice deleted & references reversed' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createSalesReturnRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { ReturnNo: await SalesCycleModel.getNextReturnNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getReturns() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.getReturnById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Sales return not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await SalesCycleModel.createReturn(req.body), message: 'Sales return saved, stock restored & credit note posted!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Return number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.updateReturn(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Sales return not found' });
            res.json({ success: true, data, message: 'Sales return updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Return number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await SalesCycleModel.deleteReturn(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Sales return not found' });
            res.json({ success: true, message: 'Sales return deleted & stock reversed' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

function createOtherSaleRouter() {
    const router = express.Router();
    router.get('/next-no', async (req, res) => {
        try { res.json({ success: true, data: { BillNo: await SalesCycleModel.getNextOtherBillNo() } }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/', async (req, res) => {
        try { res.json({ success: true, data: await SalesCycleModel.getOtherSales() }); }
        catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.get('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.getOtherSaleById(req.params.id);
            if (!data) return res.status(404).json({ success: false, message: 'Other sale bill not found' });
            res.json({ success: true, data });
        } catch (err) { res.status(500).json({ success: false, message: err.message }); }
    });
    router.post('/', async (req, res) => {
        try { res.status(201).json({ success: true, data: await SalesCycleModel.createOtherSale(req.body), message: 'Other sale bill saved & voucher posted!' }); }
        catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Bill number already exists' : err.message }); }
    });
    router.put('/:id', async (req, res) => {
        try {
            const data = await SalesCycleModel.updateOtherSale(Number(req.params.id), req.body);
            if (!data) return res.status(404).json({ success: false, message: 'Other sale bill not found' });
            res.json({ success: true, data, message: 'Other sale bill updated successfully!' });
        } catch (err) { res.status(400).json({ success: false, message: err.code === '23505' ? 'Bill number already exists' : err.message }); }
    });
    router.delete('/:id', async (req, res) => {
        try {
            const ok = await SalesCycleModel.deleteOtherSale(req.params.id);
            if (!ok) return res.status(404).json({ success: false, message: 'Other sale bill not found' });
            res.json({ success: true, message: 'Other sale bill deleted & voucher removed' });
        } catch (err) { res.status(400).json({ success: false, message: err.message }); }
    });
    return router;
}

module.exports = {
    batchRoutes: createBatchRouter(),
    salesOrderRoutes: createSalesOrderRouter(),
    deliveryChallanRoutes: createDeliveryChallanRouter(),
    salesInvoiceRoutes: createSalesInvoiceRouter(),
    salesReturnRoutes: createSalesReturnRouter(),
    otherSaleRoutes: createOtherSaleRouter()
};
