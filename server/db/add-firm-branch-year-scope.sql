-- BizNex ERP: Add FirmID, BranchID, FinancialYearID scoping columns to remaining data-entry & config tables
-- Safe & idempotent: can be run multiple times on AccSmartDB, AccSmartDB_Clean, or Render PostgreSQL.

ALTER TABLE "opening_balance"      ADD COLUMN IF NOT EXISTS "FirmID" INTEGER;
ALTER TABLE "opening_balance"      ADD COLUMN IF NOT EXISTS "BranchID" INTEGER;
ALTER TABLE "opening_balance"      ADD COLUMN IF NOT EXISTS "FinancialYearID" INTEGER;

ALTER TABLE "EWayBills"            ADD COLUMN IF NOT EXISTS "FirmID" INTEGER;
ALTER TABLE "EWayBills"            ADD COLUMN IF NOT EXISTS "BranchID" INTEGER;
ALTER TABLE "EWayBills"            ADD COLUMN IF NOT EXISTS "FinancialYearID" INTEGER;

ALTER TABLE "SystemConfig"         ADD COLUMN IF NOT EXISTS "FirmID" INTEGER;
ALTER TABLE "SystemConfig"         ADD COLUMN IF NOT EXISTS "BranchID" INTEGER;
ALTER TABLE "SystemConfig"         ADD COLUMN IF NOT EXISTS "FinancialYearID" INTEGER;

ALTER TABLE "AppSettings"          ADD COLUMN IF NOT EXISTS "FirmID" INTEGER;
ALTER TABLE "AppSettings"          ADD COLUMN IF NOT EXISTS "BranchID" INTEGER;
ALTER TABLE "AppSettings"          ADD COLUMN IF NOT EXISTS "FinancialYearID" INTEGER;

ALTER TABLE "VoucherPrintSettings" ADD COLUMN IF NOT EXISTS "FirmID" INTEGER;
ALTER TABLE "VoucherPrintSettings" ADD COLUMN IF NOT EXISTS "BranchID" INTEGER;
ALTER TABLE "VoucherPrintSettings" ADD COLUMN IF NOT EXISTS "FinancialYearID" INTEGER;

-- Composite scope indexes for fast multi-firm / multi-branch / multi-year filtering
CREATE INDEX IF NOT EXISTS "idx_vouchers_scope"          ON "Vouchers"             ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_opening_bal_scope"       ON "opening_balance"      ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_purchase_orders_scope"   ON "PurchaseOrders"       ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_purchase_inwards_scope"  ON "PurchaseInwards"      ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_purchase_invoices_scope" ON "PurchaseInvoices"     ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_purchase_returns_scope"  ON "PurchaseReturns"      ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_other_purchases_scope"   ON "OtherPurchases"       ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_sales_orders_scope"      ON "SalesOrders"          ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_delivery_challans_scope" ON "DeliveryChallans"     ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_sales_invoices_scope"    ON "SalesInvoices"        ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_sales_returns_scope"     ON "SalesReturns"         ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_other_sales_scope"       ON "OtherSales"           ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_eway_bills_scope"        ON "EWayBills"            ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_system_config_scope"     ON "SystemConfig"         ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_app_settings_scope"      ON "AppSettings"          ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_print_settings_scope"    ON "VoucherPrintSettings" ("FirmID", "BranchID", "FinancialYearID");

-- Backfill existing NULL rows using first existing Firm / Branch / FinancialYear (without spamming audit logs)
DO $$
DECLARE
    v_firm_id INT;
    v_branch_id INT;
    v_fy_id INT;
    tbl TEXT;
    tables TEXT[] := ARRAY[
        'Vouchers', 'opening_balance',
        'PurchaseOrders', 'PurchaseInwards', 'PurchaseInvoices', 'PurchaseReturns', 'OtherPurchases',
        'SalesOrders', 'DeliveryChallans', 'SalesInvoices', 'SalesReturns', 'OtherSales',
        'EWayBills', 'SystemConfig', 'AppSettings', 'VoucherPrintSettings'
    ];
BEGIN
    SELECT "FirmID" INTO v_firm_id FROM "Firms" ORDER BY "FirmID" LIMIT 1;
    SELECT "BranchID" INTO v_branch_id FROM "Branches" ORDER BY "BranchID" LIMIT 1;
    SELECT "FinancialYearID" INTO v_fy_id FROM "FinancialYears" ORDER BY "FinancialYearID" LIMIT 1;

    IF v_firm_id IS NULL THEN
        RETURN;
    END IF;

    FOREACH tbl IN ARRAY tables LOOP
        IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = tbl) THEN
            EXECUTE format('ALTER TABLE %I DISABLE TRIGGER USER', tbl);
            EXECUTE format(
                'UPDATE %I SET "FirmID" = COALESCE("FirmID", $1), "BranchID" = COALESCE("BranchID", $2), "FinancialYearID" = COALESCE("FinancialYearID", $3) WHERE "FirmID" IS NULL OR "BranchID" IS NULL OR "FinancialYearID" IS NULL',
                tbl
            ) USING v_firm_id, v_branch_id, v_fy_id;
            EXECUTE format('ALTER TABLE %I ENABLE TRIGGER USER', tbl);
        END IF;
    END LOOP;
END $$;
