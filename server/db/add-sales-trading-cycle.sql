-- =====================================================================
-- BizNex ERP — Trading Sales Cycle + Batch / Lot & Expiry Schema
-- Tables:
--   0. ProductBatches (Live FEFO batch/lot stock per product)
--      + BatchNo/MfgDate/ExpiryDate added to PurchaseInwardItems,
--        PurchaseInvoiceItems, PurchaseReturnItems
--   1. SalesOrders / SalesOrderItems
--   2. DeliveryChallans / DeliveryChallanItems (with Batch/Mfg/Expiry)
--   3. SalesInvoices / SalesInvoiceItems (with SO/DC refs + Batch/Mfg/Expiry)
--   4. SalesReturns / SalesReturnItems (Credit Note + Batch/Mfg/Expiry)
--   5. OtherSales / OtherSaleItems (Service / Asset Sale / Income Bills)
-- Plus automatic Audit Trail triggers + RBAC Module seeds.
-- =====================================================================

-- 0. Live Batch / Lot Inventory Table (FEFO-ready)
CREATE TABLE IF NOT EXISTS "ProductBatches" (
    "BatchID"        SERIAL PRIMARY KEY,
    "ProductID"      INT NOT NULL REFERENCES "Products"("ProductID") ON DELETE CASCADE,
    "BatchNo"        VARCHAR(60) NOT NULL,
    "MfgDate"        DATE,
    "ExpiryDate"     DATE,
    "AvailableQty"   NUMERIC(18,3) NOT NULL DEFAULT 0,
    "UnitID"         INT REFERENCES "Units"("UnitID"),
    "PurchaseRate"   NUMERIC(18,2) NOT NULL DEFAULT 0,
    "CreatedDate"    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE ("ProductID", "BatchNo")
);

CREATE INDEX IF NOT EXISTS "IX_Batches_Product" ON "ProductBatches" ("ProductID");
CREATE INDEX IF NOT EXISTS "IX_Batches_Expiry"  ON "ProductBatches" ("ExpiryDate");

-- Add Batch / Lot & Expiry columns to existing Purchase line tables
ALTER TABLE "PurchaseInwardItems"  ADD COLUMN IF NOT EXISTS "BatchNo"    VARCHAR(60);
ALTER TABLE "PurchaseInwardItems"  ADD COLUMN IF NOT EXISTS "MfgDate"    DATE;
ALTER TABLE "PurchaseInwardItems"  ADD COLUMN IF NOT EXISTS "ExpiryDate" DATE;

ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "BatchNo"    VARCHAR(60);
ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "MfgDate"    DATE;
ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "ExpiryDate" DATE;

ALTER TABLE "PurchaseReturnItems"  ADD COLUMN IF NOT EXISTS "BatchNo"    VARCHAR(60);
ALTER TABLE "PurchaseReturnItems"  ADD COLUMN IF NOT EXISTS "MfgDate"    DATE;
ALTER TABLE "PurchaseReturnItems"  ADD COLUMN IF NOT EXISTS "ExpiryDate" DATE;

-- 1. Sales Orders (Trading Products)
CREATE TABLE IF NOT EXISTS "SalesOrders" (
    "SOID"               SERIAL PRIMARY KEY,
    "SONo"               VARCHAR(40) NOT NULL UNIQUE,
    "SODate"             DATE NOT NULL DEFAULT CURRENT_DATE,
    "ExpectedDate"       DATE,
    "CustomerAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "SubTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "TaxAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "NetAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "Status"             VARCHAR(20) NOT NULL DEFAULT 'Pending',
    "Remarks"            TEXT,
    "CreatedBy"          VARCHAR(100),
    "CreatedDate"        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "SalesOrderItems" (
    "SOItemID"         SERIAL PRIMARY KEY,
    "SOID"             INT NOT NULL REFERENCES "SalesOrders"("SOID") ON DELETE CASCADE,
    "LineNo"           INT NOT NULL DEFAULT 1,
    "ProductID"        INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"           INT REFERENCES "Units"("UnitID"),
    "OrderedQty"       NUMERIC(18,3) NOT NULL DEFAULT 0,
    "DeliveredQty"     NUMERIC(18,3) NOT NULL DEFAULT 0,
    "BilledQty"        NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"             NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"  NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"       NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"        NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"        NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_SO_Customer" ON "SalesOrders" ("CustomerAccountID");
CREATE INDEX IF NOT EXISTS "IX_SO_Status"   ON "SalesOrders" ("Status");
CREATE INDEX IF NOT EXISTS "IX_SOI_SOID"    ON "SalesOrderItems" ("SOID");

-- 2. Delivery Challans / DC (Goods Dispatch with Batch & Expiry)
CREATE TABLE IF NOT EXISTS "DeliveryChallans" (
    "ChallanID"          SERIAL PRIMARY KEY,
    "ChallanNo"          VARCHAR(40) NOT NULL UNIQUE,
    "ChallanDate"        DATE NOT NULL DEFAULT CURRENT_DATE,
    "CustomerAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "RefSOID"            INT REFERENCES "SalesOrders"("SOID"),
    "RefSONo"            VARCHAR(40),
    "VehicleNo"          VARCHAR(40),
    "TransporterName"    VARCHAR(100),
    "LRNo"               VARCHAR(50),
    "SubTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "TaxAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "NetAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "Status"             VARCHAR(20) NOT NULL DEFAULT 'Pending',
    "Remarks"            TEXT,
    "CreatedBy"          VARCHAR(100),
    "CreatedDate"        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "DeliveryChallanItems" (
    "ChallanItemID"    SERIAL PRIMARY KEY,
    "ChallanID"        INT NOT NULL REFERENCES "DeliveryChallans"("ChallanID") ON DELETE CASCADE,
    "LineNo"           INT NOT NULL DEFAULT 1,
    "ProductID"        INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"           INT REFERENCES "Units"("UnitID"),
    "SourceSOID"       INT REFERENCES "SalesOrders"("SOID"),
    "SourceSOItemID"   INT REFERENCES "SalesOrderItems"("SOItemID"),
    "BatchNo"          VARCHAR(60),
    "MfgDate"          DATE,
    "ExpiryDate"       DATE,
    "DeliveredQty"     NUMERIC(18,3) NOT NULL DEFAULT 0,
    "InvoicedQty"      NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"             NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"  NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"       NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"        NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"        NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_DC_Customer" ON "DeliveryChallans" ("CustomerAccountID");
CREATE INDEX IF NOT EXISTS "IX_DC_Status"   ON "DeliveryChallans" ("Status");
CREATE INDEX IF NOT EXISTS "IX_DCI_DCID"    ON "DeliveryChallanItems" ("ChallanID");

-- 3. Sales Invoices (Trading Products — Direct / SO / DC refs + Batch & Expiry)
CREATE TABLE IF NOT EXISTS "SalesInvoices" (
    "SaleID"             SERIAL PRIMARY KEY,
    "InvoiceNo"          VARCHAR(40) NOT NULL UNIQUE,
    "InvoiceDate"        DATE NOT NULL DEFAULT CURRENT_DATE,
    "CustomerAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "RefType"            VARCHAR(20) NOT NULL DEFAULT 'Direct',
    "RefID"              INT,
    "RefNo"              VARCHAR(50),
    "SubTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "TaxAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "RoundOff"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "NetAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "PaymentMode"        VARCHAR(20) NOT NULL DEFAULT 'Credit',
    "VoucherID"          INT REFERENCES "Vouchers"("VoucherID"),
    "Status"             VARCHAR(20) NOT NULL DEFAULT 'Posted',
    "Remarks"            TEXT,
    "CreatedBy"          VARCHAR(100),
    "CreatedDate"        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "SalesInvoiceItems" (
    "SaleItemID"          SERIAL PRIMARY KEY,
    "SaleID"              INT NOT NULL REFERENCES "SalesInvoices"("SaleID") ON DELETE CASCADE,
    "LineNo"              INT NOT NULL DEFAULT 1,
    "ProductID"           INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"              INT REFERENCES "Units"("UnitID"),
    "SourceSOID"          INT,
    "SourceSOItemID"      INT,
    "SourceChallanID"     INT,
    "SourceChallanItemID" INT,
    "BatchNo"             VARCHAR(60),
    "MfgDate"             DATE,
    "ExpiryDate"          DATE,
    "Quantity"            NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"                NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"          NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_SINV_Customer" ON "SalesInvoices" ("CustomerAccountID");
CREATE INDEX IF NOT EXISTS "IX_SINVI_SaleID"  ON "SalesInvoiceItems" ("SaleID");

-- 4. Sales Returns (Credit Note — Trading Products + Batch & Expiry)
CREATE TABLE IF NOT EXISTS "SalesReturns" (
    "ReturnID"           SERIAL PRIMARY KEY,
    "ReturnNo"           VARCHAR(40) NOT NULL UNIQUE,
    "ReturnDate"         DATE NOT NULL DEFAULT CURRENT_DATE,
    "CustomerAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "SourceSaleID"       INT REFERENCES "SalesInvoices"("SaleID"),
    "SourceInvoiceNo"    VARCHAR(50),
    "Reason"             VARCHAR(120),
    "SubTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "TaxAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "NetAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "VoucherID"          INT REFERENCES "Vouchers"("VoucherID"),
    "Status"             VARCHAR(20) NOT NULL DEFAULT 'Posted',
    "Remarks"            TEXT,
    "CreatedBy"          VARCHAR(100),
    "CreatedDate"        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "SalesReturnItems" (
    "ReturnItemID"        SERIAL PRIMARY KEY,
    "ReturnID"            INT NOT NULL REFERENCES "SalesReturns"("ReturnID") ON DELETE CASCADE,
    "LineNo"              INT NOT NULL DEFAULT 1,
    "ProductID"           INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"              INT REFERENCES "Units"("UnitID"),
    "SourceSaleItemID"    INT,
    "BatchNo"             VARCHAR(60),
    "MfgDate"             DATE,
    "ExpiryDate"          DATE,
    "ReturnQty"           NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"                NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"          NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_SR_Customer" ON "SalesReturns" ("CustomerAccountID");
CREATE INDEX IF NOT EXISTS "IX_SRI_RetID"   ON "SalesReturnItems" ("ReturnID");

-- 5. Other Sales (NON-Trading: Service, Asset Sale, Scrap, Commission, Misc Income)
CREATE TABLE IF NOT EXISTS "OtherSales" (
    "OtherSaleID"        SERIAL PRIMARY KEY,
    "BillNo"             VARCHAR(40) NOT NULL UNIQUE,
    "BillDate"           DATE NOT NULL DEFAULT CURRENT_DATE,
    "CustomerAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "Category"           VARCHAR(40) NOT NULL DEFAULT 'Service',
    "SubTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "TaxAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "RoundOff"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "NetAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0,
    "PaymentMode"        VARCHAR(20) NOT NULL DEFAULT 'Credit',
    "VoucherID"          INT REFERENCES "Vouchers"("VoucherID"),
    "Status"             VARCHAR(20) NOT NULL DEFAULT 'Posted',
    "Remarks"            TEXT,
    "CreatedBy"          VARCHAR(100),
    "CreatedDate"        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "OtherSaleItems" (
    "OtherItemID"      SERIAL PRIMARY KEY,
    "OtherSaleID"      INT NOT NULL REFERENCES "OtherSales"("OtherSaleID") ON DELETE CASCADE,
    "LineNo"           INT NOT NULL DEFAULT 1,
    "IncomeAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "Description"      VARCHAR(250) NOT NULL,
    "HSNSAC"           VARCHAR(20),
    "Quantity"         NUMERIC(18,3) NOT NULL DEFAULT 1,
    "Rate"             NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"  NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"       NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"        NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"        NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_OS_Customer" ON "OtherSales" ("CustomerAccountID");
CREATE INDEX IF NOT EXISTS "IX_OSI_OSID"    ON "OtherSaleItems" ("OtherSaleID");

-- 6. Attach automatic Audit Trail trigger to ProductBatches + all 10 new sales tables
DO $$
DECLARE
    tbl RECORD;
BEGIN
    IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'fn_audit_trail') THEN
        FOR tbl IN
            SELECT unnest(ARRAY[
                'ProductBatches',
                'SalesOrders', 'SalesOrderItems',
                'DeliveryChallans', 'DeliveryChallanItems',
                'SalesInvoices', 'SalesInvoiceItems',
                'SalesReturns', 'SalesReturnItems',
                'OtherSales', 'OtherSaleItems'
            ]) AS table_name
        LOOP
            EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'trg_audit_' || tbl.table_name, tbl.table_name);
            EXECUTE format(
                'CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I FOR EACH ROW EXECUTE FUNCTION fn_audit_trail()',
                'trg_audit_' || tbl.table_name,
                tbl.table_name
            );
        END LOOP;
    END IF;
END $$;

-- 7. Seed new RBAC Modules and grant ADMIN role full access
INSERT INTO "Modules" ("ModuleCode", "ModuleName", "Category", "Route", "SortOrder", "IsActive")
VALUES
    ('SALE_ORDER',   'Sales Order',       'Sales', '/sales/order',   31, TRUE),
    ('SALE_CHALLAN', 'Delivery Challan',  'Sales', '/sales/challan', 32, TRUE),
    ('SALE_INVOICE', 'Sales Invoice',     'Sales', '/sales/invoice', 33, TRUE),
    ('SALE_RETURN',  'Sales Return',      'Sales', '/sales/return',  34, TRUE),
    ('SALE_OTHER',   'Other Sales',       'Sales', '/sales/other',   35, TRUE)
ON CONFLICT ("ModuleCode") DO NOTHING;

INSERT INTO "RolePermissions" ("RoleID", "ModuleID", "CanView", "CanAdd", "CanEdit", "CanDelete", "CanPrint", "CanExport")
SELECT r."RoleID", m."ModuleID", TRUE, TRUE, TRUE, TRUE, TRUE, TRUE
FROM "Roles" r
CROSS JOIN "Modules" m
WHERE r."RoleCode" = 'ADMIN'
  AND m."ModuleCode" IN ('SALE_ORDER', 'SALE_CHALLAN', 'SALE_INVOICE', 'SALE_RETURN', 'SALE_OTHER')
ON CONFLICT ("RoleID", "ModuleID") DO NOTHING;
