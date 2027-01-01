-- =====================================================================
-- BizNex ERP — Full 5-Tab Trading Voucher Schema Upgrade (PostgreSQL)
-- Matches dssAgri.NET style:
--   Header: CreditDays, DueDate, Transporter, Location, GSTNo, DeliveryAt,
--           TaxType, GSTRegType, PartyType (Local/Interstate), RCM, WithTOD, DCNo
--   Product Info: Cases, MRP, GodownName, BatchNo, MfgDate, ExpiryDate
--   Discount Info: DiscPer (UOM/Pct/Amt), DiscRate, DiscountAmount, SpecialDiscount
--   Taxable Info: SGST%, SGST, CGST%, CGST, IGST%, IGST, Rebate, Cess%, Cess
--   Other Taxable Charges: normalized TransactionCharges table (Bill Sundry)
--   Summary: OtherTaxable, PFCharges, FreightCharges, TCS, TDSApplicable, TDS%, TDS, RoundOff
-- =====================================================================

-- 1. Godowns / Warehouses Master
CREATE TABLE IF NOT EXISTS "Godowns" (
    "GodownID"     SERIAL PRIMARY KEY,
    "GodownCode"   VARCHAR(20) NOT NULL UNIQUE,
    "GodownName"   VARCHAR(100) NOT NULL,
    "Location"     VARCHAR(150),
    "IsDefault"    BOOLEAN NOT NULL DEFAULT FALSE,
    "IsActive"     BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO "Godowns" ("GodownCode", "GodownName", "Location", "IsDefault", "IsActive")
VALUES
    ('MAIN', 'Main Godown', 'Head Office', TRUE, TRUE),
    ('GDA',  'Godown A',    'Warehouse Block A', FALSE, TRUE),
    ('COLD', 'Cold Storage','Cold Chain Wing', FALSE, TRUE)
ON CONFLICT ("GodownCode") DO NOTHING;

-- 2. Other Taxable Charges (Bill Sundry) for ALL Purchase & Sales documents
CREATE TABLE IF NOT EXISTS "TransactionCharges" (
    "ChargeID"       SERIAL PRIMARY KEY,
    "DocType"        VARCHAR(30) NOT NULL, -- PurchaseOrder, PurchaseInward, PurchaseInvoice, PurchaseReturn, OtherPurchase, SalesOrder, DeliveryChallan, SalesInvoice, SalesReturn, OtherSale
    "DocID"          INT NOT NULL,
    "LineNo"         INT NOT NULL DEFAULT 1,
    "ChargeName"     VARCHAR(120) NOT NULL,
    "TaxableAmount"  NUMERIC(18,2) NOT NULL DEFAULT 0,
    "SGSTPercent"    NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "SGSTAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "CGSTPercent"    NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "CGSTAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "IGSTPercent"    NUMERIC(6,2)  NOT NULL DEFAULT 0,
    "IGSTAmount"     NUMERIC(18,2) NOT NULL DEFAULT 0,
    "TotalAmount"    NUMERIC(18,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "IX_TC_Doc" ON "TransactionCharges" ("DocType", "DocID");

-- 3. Add ERP Header Columns to all Purchase & Sales header tables
DO $$
DECLARE
    tbl TEXT;
BEGIN
    FOREACH tbl IN ARRAY ARRAY[
        'PurchaseOrders', 'PurchaseInwards', 'PurchaseInvoices', 'PurchaseReturns', 'OtherPurchases',
        'SalesOrders', 'DeliveryChallans', 'SalesInvoices', 'SalesReturns', 'OtherSales'
    ]
    LOOP
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CreditDays"         INT           NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "DueDate"            DATE', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "Transporter"        VARCHAR(120)', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "Location"           VARCHAR(120)', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "GSTNo"              VARCHAR(30)', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "DeliveryAt"         VARCHAR(150)', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "TaxType"            VARCHAR(20)   NOT NULL DEFAULT ''GST''', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "GSTRegType"         VARCHAR(30)   NOT NULL DEFAULT ''Regular''', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "PartyType"          VARCHAR(20)   NOT NULL DEFAULT ''Local''', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "RCM"                VARCHAR(5)    NOT NULL DEFAULT ''NO''', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "WithTOD"            BOOLEAN       NOT NULL DEFAULT FALSE', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "DCNo"               VARCHAR(50)', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "OtherTaxableAmount" NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "SGSTAmount"         NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CGSTAmount"         NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "IGSTAmount"         NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CessAmount"         NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "RebateAmount"       NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "PFCharges"          NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "FreightCharges"     NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "TCSAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "TDSApplicable"      NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "TDSPercent"         NUMERIC(6,2)  NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "TDSAmount"          NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "RoundOff"           NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
    END LOOP;
END $$;

-- 4. Add ERP Line Columns to all Trading Item tables
DO $$
DECLARE
    tbl TEXT;
BEGIN
    FOREACH tbl IN ARRAY ARRAY[
        'PurchaseOrderItems', 'PurchaseInwardItems', 'PurchaseInvoiceItems', 'PurchaseReturnItems',
        'SalesOrderItems', 'DeliveryChallanItems', 'SalesInvoiceItems', 'SalesReturnItems'
    ]
    LOOP
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "Cases"           NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "MRP"             NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "GodownName"      VARCHAR(100)  NOT NULL DEFAULT ''Main Godown''', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "DiscPer"         VARCHAR(15)   NOT NULL DEFAULT ''Pct''', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "DiscRate"        NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "DiscountAmount"  NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "SpecialDiscount" NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "SGSTPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "SGSTAmount"      NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CGSTPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CGSTAmount"      NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "IGSTPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "IGSTAmount"      NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "RebateAmount"    NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CessPercent"     NUMERIC(6,2)  NOT NULL DEFAULT 0', tbl);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS "CessAmount"      NUMERIC(18,2) NOT NULL DEFAULT 0', tbl);
    END LOOP;
END $$;

-- 5. Attach automatic Audit Trail triggers to Godowns & TransactionCharges
DO $$
DECLARE
    tbl TEXT;
BEGIN
    IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'fn_audit_trail') THEN
        FOREACH tbl IN ARRAY ARRAY['Godowns', 'TransactionCharges']
        LOOP
            EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'trg_audit_' || tbl, tbl);
            EXECUTE format(
                'CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I FOR EACH ROW EXECUTE FUNCTION fn_audit_trail()',
                'trg_audit_' || tbl, tbl
            );
        END LOOP;
    END IF;
END $$;
