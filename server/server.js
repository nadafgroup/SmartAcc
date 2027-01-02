const path = require('path');
const fs = require('fs');
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { connectDB, getPool } = require('./config/database');
const { workspaceContextMiddleware, ensureScopeColumns } = require('./utils/requestContext');
const { permissionMiddleware } = require('./utils/permissionMiddleware');

const app = express();
const PORT = parseInt(process.env.PORT || '3000', 10);

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));
app.use(workspaceContextMiddleware);

// Routes
const groupRoutes = require('./routes/accountGroupRoutes');
const accountRoutes = require('./routes/accountInfoRoutes');
const authRoutes = require('./routes/authRoutes');
const firmRoutes = require('./routes/firmRoutes');
const userRoutes = require('./routes/userRoutes');
const productRoutes = require('./routes/productRoutes');
const openingBalanceRoutes = require('./routes/openingBalanceRoutes');
const branchRoutes = require('./routes/branchRoutes');
const financialYearRoutes = require('./routes/financialYearRoutes');
const primaryGroupRoutes = require('./routes/primaryGroupRoutes');
const mainGroupRoutes = require('./routes/mainGroupRoutes');
const districtRoutes = require('./routes/districtRoutes');
const talukaRoutes = require('./routes/talukaRoutes');
const placeRoutes = require('./routes/placeRoutes');
const stateRoutes = require('./routes/stateRoutes');
const unitRoutes = require('./routes/unitRoutes');
const taxRateRoutes = require('./routes/taxRateRoutes');
const voucherRoutes = require('./routes/voucherRoutes');
const purchaseInvoiceRoutes = require('./routes/purchaseInvoiceRoutes');
const {
    purchaseOrderRoutes,
    purchaseInwardRoutes,
    purchaseReturnRoutes,
    otherPurchaseRoutes
} = require('./routes/purchaseCycleRoutes');
const {
    batchRoutes,
    salesOrderRoutes,
    deliveryChallanRoutes,
    salesInvoiceRoutes,
    salesReturnRoutes,
    otherSaleRoutes
} = require('./routes/salesCycleRoutes');
const reportRoutes = require('./routes/reportRoutes');
const printRoutes = require('./routes/printRoutes');
const securityRoutes = require('./routes/securityRoutes');
const { configRouter, gstRouter } = require('./routes/gstComplianceRoutes');
const financeNoteRoutes = require('./routes/financeNoteRoutes');
const salesQuotationRoutes = require('./routes/salesQuotationRoutes');
const { branchSalesRoutes, branchPurchaseRoutes } = require('./routes/branchTradeRoutes');
const {
    hsnMasterRoutes, manufacturerRoutes, productTechnicalRoutes,
    productGroupRoutes, productTitleRoutes, productGstRateRoutes
} = require('./routes/productCatalogRoutes');
const {
    godownRoutes, departmentRoutes, productOpeningRoutes,
    transportRoutes, narrationRoutes, priceListRoutes
} = require('./routes/extraMasterRoutes');
const { getNextBillingDocNo } = require('./models/docNumberHelper');

console.log('✅ State routes loaded');
console.log('✅ District routes loaded');
console.log('✅ Taluka routes loaded');
console.log('✅ Place routes loaded');

app.use('/api/auth', authRoutes);
app.use(permissionMiddleware);
app.use('/api/groups', groupRoutes);
app.use('/api/accounts', accountRoutes);
app.use('/api/firms', firmRoutes);
app.use('/api/users', userRoutes);
app.use('/api/products', productRoutes);
app.use('/api/opening-balance', openingBalanceRoutes);
app.use('/api/branches', branchRoutes);
app.use('/api/financial-years', financialYearRoutes);
app.use('/api/primary-groups', primaryGroupRoutes);
app.use('/api/main-groups', mainGroupRoutes);
app.use('/api/states', stateRoutes);
app.use('/api/districts', districtRoutes);
app.use('/api/talukas', talukaRoutes);
app.use('/api/places', placeRoutes);
app.use('/api/units', unitRoutes);
app.use('/api/tax-rates', taxRateRoutes);
app.use('/api/vouchers', voucherRoutes);
app.use('/api/purchase-invoices', purchaseInvoiceRoutes);
app.use('/api/purchase-orders', purchaseOrderRoutes);
app.use('/api/purchase-inwards', purchaseInwardRoutes);
app.use('/api/purchase-returns', purchaseReturnRoutes);
app.use('/api/other-purchases', otherPurchaseRoutes);
app.use('/api/product-batches', batchRoutes);
app.use('/api/sales-orders', salesOrderRoutes);
app.use('/api/delivery-challans', deliveryChallanRoutes);
app.use('/api/sales-invoices', salesInvoiceRoutes);
app.use('/api/sales-returns', salesReturnRoutes);
app.use('/api/other-sales', otherSaleRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/print', printRoutes);
app.use('/api/security', securityRoutes);
app.use('/api/config', configRouter);
app.use('/api/gst', gstRouter);
app.use('/api/finance-notes', financeNoteRoutes);
app.use('/api/sales-quotations', salesQuotationRoutes);
app.use('/api/branch-sales', branchSalesRoutes);
app.use('/api/branch-purchases', branchPurchaseRoutes);
app.use('/api/hsn-master', hsnMasterRoutes);
app.use('/api/manufacturers', manufacturerRoutes);
app.use('/api/product-technicals', productTechnicalRoutes);
app.use('/api/product-groups', productGroupRoutes);
app.use('/api/product-titles', productTitleRoutes);
app.use('/api/product-gst-rates', productGstRateRoutes);
app.use('/api/godowns', godownRoutes);
app.use('/api/departments', departmentRoutes);
app.use('/api/product-openings', productOpeningRoutes);
app.use('/api/transports', transportRoutes);
app.use('/api/narrations', narrationRoutes);
app.use('/api/price-list', priceListRoutes);

app.get('/api/billing-next-no', async (req, res) => {
    try {
        const side = String(req.query.side || '').toLowerCase();
        const docKind = String(req.query.docKind || '').toLowerCase();
        const departmentId = req.query.departmentId ? Number(req.query.departmentId) : null;
        const productGroupId = req.query.productGroupId ? Number(req.query.productGroupId) : null;
        const data = await getNextBillingDocNo({ side, docKind, departmentId, productGroupId });
        res.json({ success: true, data });
    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
});

// Health check
app.get('/api/health', (req, res) => {
    res.json({ 
        status: 'OK', 
        message: 'BizNex ERP API is running',
        server: 'PostgreSQL',
        timestamp: new Date().toISOString()
    });
});

// Serve built Angular frontend (production / single-server deploy on Render, Railway, etc.)
const distDir = path.resolve(__dirname, '../dist/accsmart/browser');
if (fs.existsSync(distDir)) {
    app.use(express.static(distDir));
    app.get(/^(?!\/api(?:\/|$)).*/, (req, res) => {
        res.sendFile(path.join(distDir, 'index.html'));
    });
    console.log(`✅ Serving Angular build from ${distDir}`);
}

// Error handling middleware
app.use((err, req, res, next) => {
    console.error('Error:', err.stack);
    res.status(500).json({
        success: false,
        message: 'Something went wrong!',
        error: err.message
    });
});

// Start server
async function startServer() {
    try {
        await connectDB();
        await ensureScopeColumns(getPool());
        app.listen(PORT, '0.0.0.0', () => {
            console.log(`\n🚀 BizNex ERP Server running on http://0.0.0.0:${PORT}`);
            console.log(`📊 API URL: http://localhost:${PORT}/api`);
            console.log(`🔐 Auth URL: http://localhost:${PORT}/api/auth`);
            console.log(`👤 Users URL: http://localhost:${PORT}/api/users`);
            console.log(`\n✨ Ready to accept requests!\n`);
        });
    } catch (err) {
        console.error('❌ Failed to start server:', err.message);
        process.exit(1);
    }
}

startServer();

process.on('unhandledRejection', (err) => {
    console.error('Unhandled Rejection:', err);
});

// Graceful shutdown
process.on('SIGINT', () => {
    console.log('\n👋 Shutting down server...');
    process.exit(0);
});