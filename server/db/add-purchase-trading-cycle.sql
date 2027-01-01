-- =====================================================================
-- BizNex ERP — Trading Purchase Cycle Schema (PostgreSQL)
-- Tables:
--   1. PurchaseOrders / PurchaseOrderItems
--   2. PurchaseInwards / PurchaseInwardItems (GRN)
--   3. Upgrade PurchaseInvoices / PurchaseInvoiceItems with PO/Inward refs
--   4. PurchaseReturns / PurchaseReturnItems (Debit Note)
--   5. OtherPurchases / OtherPurchaseItems (Service / Asset / Expense Bills)
-- Plus automatic Audit Trail triggers + RBAC Module seeds.
-- =====================================================================

-- 1. Purchase Orders (Trading Products)
CREATE TABLE IF NOT EXISTS "PurchaseOrders" (
    "POID"               SERIAL PRIMARY KEY,
    "PONo"               VARCHAR(40) NOT NULL UNIQUE,
    "PODate"             DATE NOT NULL DEFAULT CURRENT_DATE,
    "ExpectedDate"       DATE,
    "SupplierAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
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

CREATE TABLE IF NOT EXISTS "PurchaseOrderItems" (
    "POItemID"         SERIAL PRIMARY KEY,
    "POID"             INT NOT NULL REFERENCES "PurchaseOrders"("POID") ON DELETE CASCADE,
    "LineNo"           INT NOT NULL DEFAULT 1,
    "ProductID"        INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"           INT REFERENCES "Units"("UnitID"),
    "OrderedQty"       NUMERIC(18,3) NOT NULL DEFAULT 0,
    "ReceivedQty"      NUMERIC(18,3) NOT NULL DEFAULT 0,
    "BilledQty"        NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"             NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"  NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"       NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"        NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"        NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_PO_Supplier" ON "PurchaseOrders" ("SupplierAccountID");
CREATE INDEX IF NOT EXISTS "IX_PO_Status"   ON "PurchaseOrders" ("Status");
CREATE INDEX IF NOT EXISTS "IX_POI_POID"    ON "PurchaseOrderItems" ("POID");

-- 2. Purchase Inwards / GRN (Goods Receipt Note)
CREATE TABLE IF NOT EXISTS "PurchaseInwards" (
    "InwardID"           SERIAL PRIMARY KEY,
    "InwardNo"           VARCHAR(40) NOT NULL UNIQUE,
    "InwardDate"         DATE NOT NULL DEFAULT CURRENT_DATE,
    "SupplierAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "RefPOID"            INT REFERENCES "PurchaseOrders"("POID"),
    "RefPONo"            VARCHAR(40),
    "ChallanNo"          VARCHAR(50),
    "ChallanDate"        DATE,
    "VehicleNo"          VARCHAR(40),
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

CREATE TABLE IF NOT EXISTS "PurchaseInwardItems" (
    "InwardItemID"     SERIAL PRIMARY KEY,
    "InwardID"         INT NOT NULL REFERENCES "PurchaseInwards"("InwardID") ON DELETE CASCADE,
    "LineNo"           INT NOT NULL DEFAULT 1,
    "ProductID"        INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"           INT REFERENCES "Units"("UnitID"),
    "SourcePOID"       INT REFERENCES "PurchaseOrders"("POID"),
    "SourcePOItemID"   INT REFERENCES "PurchaseOrderItems"("POItemID"),
    "ReceivedQty"      NUMERIC(18,3) NOT NULL DEFAULT 0,
    "InvoicedQty"      NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"             NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"  NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"       NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"        NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"        NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_INW_Supplier" ON "PurchaseInwards" ("SupplierAccountID");
CREATE INDEX IF NOT EXISTS "IX_INW_Status"   ON "PurchaseInwards" ("Status");
CREATE INDEX IF NOT EXISTS "IX_INWI_InwID"   ON "PurchaseInwardItems" ("InwardID");

-- 3. Upgrade existing PurchaseInvoices / PurchaseInvoiceItems with references
ALTER TABLE "PurchaseInvoices"     ADD COLUMN IF NOT EXISTS "RefType"            VARCHAR(20) NOT NULL DEFAULT 'Direct';
ALTER TABLE "PurchaseInvoices"     ADD COLUMN IF NOT EXISTS "RefID"              INT;
ALTER TABLE "PurchaseInvoices"     ADD COLUMN IF NOT EXISTS "RefNo"              VARCHAR(50);

ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "SourcePOID"         INT;
ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "SourcePOItemID"     INT;
ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "SourceInwardID"     INT;
ALTER TABLE "PurchaseInvoiceItems" ADD COLUMN IF NOT EXISTS "SourceInwardItemID" INT;

-- 4. Purchase Returns (Debit Note — Trading Products)
CREATE TABLE IF NOT EXISTS "PurchaseReturns" (
    "ReturnID"           SERIAL PRIMARY KEY,
    "ReturnNo"           VARCHAR(40) NOT NULL UNIQUE,
    "ReturnDate"         DATE NOT NULL DEFAULT CURRENT_DATE,
    "SupplierAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "SourcePurchaseID"   INT REFERENCES "PurchaseInvoices"("PurchaseID"),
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

CREATE TABLE IF NOT EXISTS "PurchaseReturnItems" (
    "ReturnItemID"        SERIAL PRIMARY KEY,
    "ReturnID"            INT NOT NULL REFERENCES "PurchaseReturns"("ReturnID") ON DELETE CASCADE,
    "LineNo"              INT NOT NULL DEFAULT 1,
    "ProductID"           INT NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID"              INT REFERENCES "Units"("UnitID"),
    "SourceInvoiceItemID" INT,
    "ReturnQty"           NUMERIC(18,3) NOT NULL DEFAULT 0,
    "Rate"                NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"          NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"           NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"           NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_PR_Supplier" ON "PurchaseReturns" ("SupplierAccountID");
CREATE INDEX IF NOT EXISTS "IX_PRI_RetID"   ON "PurchaseReturnItems" ("ReturnID");

-- 5. Other Purchases (NON-Trading: Service, Fixed Asset, Expense, Utility Bills)
CREATE TABLE IF NOT EXISTS "OtherPurchases" (
    "OtherPurchaseID"    SERIAL PRIMARY KEY,
    "BillNo"             VARCHAR(40) NOT NULL UNIQUE,
    "BillDate"           DATE NOT NULL DEFAULT CURRENT_DATE,
    "SupplierAccountID"  INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID"             INT REFERENCES "Firms"("FirmID"),
    "BranchID"           INT REFERENCES "Branches"("BranchID"),
    "FinancialYearID"    INT REFERENCES "FinancialYears"("FinancialYearID"),
    "SupplierBillNo"     VARCHAR(50),
    "SupplierBillDate"   DATE,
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

CREATE TABLE IF NOT EXISTS "OtherPurchaseItems" (
    "OtherItemID"      SERIAL PRIMARY KEY,
    "OtherPurchaseID"  INT NOT NULL REFERENCES "OtherPurchases"("OtherPurchaseID") ON DELETE CASCADE,
    "LineNo"           INT NOT NULL DEFAULT 1,
    "ExpenseAccountID" INT NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "Description"      VARCHAR(250) NOT NULL,
    "HSNSAC"           VARCHAR(20),
    "Quantity"         NUMERIC(18,3) NOT NULL DEFAULT 1,
    "Rate"             NUMERIC(18,2) NOT NULL DEFAULT 0,
    "DiscountPercent"  NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxPercent"       NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "TaxAmount"        NUMERIC(18,2) NOT NULL DEFAULT 0,
    "LineTotal"        NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_OP_Supplier" ON "OtherPurchases" ("SupplierAccountID");
CREATE INDEX IF NOT EXISTS "IX_OPI_OPID"    ON "OtherPurchaseItems" ("OtherPurchaseID");

-- 6. Attach automatic Audit Trail trigger to all new tables
DO $$
DECLARE
    tbl RECORD;
BEGIN
    IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'fn_audit_trail') THEN
        FOR tbl IN
            SELECT unnest(ARRAY[
                'PurchaseOrders', 'PurchaseOrderItems',
                'PurchaseInwards', 'PurchaseInwardItems',
                'PurchaseReturns', 'PurchaseReturnItems',
                'OtherPurchases', 'OtherPurchaseItems'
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
    ('PUR_ORDER',  'Purchase Order',    'Purchase', '/purchase/order',  21, TRUE),
    ('PUR_INWARD', 'Inward / GRN',      'Purchase', '/purchase/inward', 22, TRUE),
    ('PUR_RETURN', 'Purchase Return',   'Purchase', '/purchase/return', 24, TRUE),
    ('PUR_OTHER',  'Other Purchase',    'Purchase', '/purchase/other',  25, TRUE)
ON CONFLICT ("ModuleCode") DO NOTHING;

INSERT INTO "RolePermissions" ("RoleID", "ModuleID", "CanView", "CanAdd", "CanEdit", "CanDelete", "CanPrint", "CanExport")
SELECT r."RoleID", m."ModuleID", TRUE, TRUE, TRUE, TRUE, TRUE, TRUE
FROM "Roles" r
CROSS JOIN "Modules" m
WHERE r."RoleCode" = 'ADMIN'
  AND m."ModuleCode" IN ('PUR_ORDER', 'PUR_INWARD', 'PUR_RETURN', 'PUR_OTHER')
ON CONFLICT ("RoleID", "ModuleID") DO NOTHING;
