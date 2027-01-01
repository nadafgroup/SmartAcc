-- =====================================================================
-- BizNex ERP — GST Implementation, Application Configuration,
-- Voucher Print Profiles, E-Invoice (IRN) & E-Way Bill Schema
-- =====================================================================

-- 1. GST & Accounting Configuration (single-row org configuration)
CREATE TABLE IF NOT EXISTS "SystemConfig" (
    "ConfigID"                  INT PRIMARY KEY DEFAULT 1,
    "SGSTAccountID"             INT REFERENCES "AccountInfo"("AccountID"),
    "CGSTAccountID"             INT REFERENCES "AccountInfo"("AccountID"),
    "IGSTAccountID"             INT REFERENCES "AccountInfo"("AccountID"),
    "SGSTRCMAccountID"          INT REFERENCES "AccountInfo"("AccountID"),
    "CGSTRCMAccountID"          INT REFERENCES "AccountInfo"("AccountID"),
    "IGSTRCMAccountID"          INT REFERENCES "AccountInfo"("AccountID"),
    "GSTInputRCMAccountID"      INT REFERENCES "AccountInfo"("AccountID"),
    "CessAccountID"             INT REFERENCES "AccountInfo"("AccountID"),
    "ITCNotEligibleAccountID"   INT REFERENCES "AccountInfo"("AccountID"),
    "RoundOffAccountID"         INT REFERENCES "AccountInfo"("AccountID"),
    "RoundOffAuto"              BOOLEAN NOT NULL DEFAULT TRUE,
    "RoundOffMidPoint"          INT NOT NULL DEFAULT 49,
    "DepreciationAccountID"     INT REFERENCES "AccountInfo"("AccountID"),
    "StockTransferAccountID"    INT REFERENCES "AccountInfo"("AccountID"),
    "ClosingStockType"          VARCHAR(40) NOT NULL DEFAULT 'Last Purchase',
    "ClosingStockAuto"          BOOLEAN NOT NULL DEFAULT TRUE,
    "DefaultSACCode"            VARCHAR(20) DEFAULT '',
    "DefaultGSTPercent"         NUMERIC(6,2) NOT NULL DEFAULT 0,
    "EnableGodownWise"          BOOLEAN NOT NULL DEFAULT TRUE,
    "ShowStockOnOutward"        BOOLEAN NOT NULL DEFAULT TRUE,
    "EnableBatchExpiry"         BOOLEAN NOT NULL DEFAULT TRUE,
    "EnableCostCenter"          BOOLEAN NOT NULL DEFAULT FALSE,
    -- Purchase Defaults
    "PurDebitNoteAccountID"     INT REFERENCES "AccountInfo"("AccountID"),
    "PurRebateAccountID"        INT REFERENCES "AccountInfo"("AccountID"),
    "PurPFAccountID"            INT REFERENCES "AccountInfo"("AccountID"),
    "PurFreightAccountID"       INT REFERENCES "AccountInfo"("AccountID"),
    "PurTCSReceivableAccountID" INT REFERENCES "AccountInfo"("AccountID"),
    "PurTDSPayableAccountID"    INT REFERENCES "AccountInfo"("AccountID"),
    "PurTDSLimit"               NUMERIC(18,2) NOT NULL DEFAULT 5000000,
    "PurTDSRate"                NUMERIC(6,3)  NOT NULL DEFAULT 0.100,
    -- Sales Defaults
    "SalDebitNoteAccountID"     INT REFERENCES "AccountInfo"("AccountID"),
    "SalRebateAccountID"        INT REFERENCES "AccountInfo"("AccountID"),
    "SalPFAccountID"            INT REFERENCES "AccountInfo"("AccountID"),
    "SalFreightAccountID"       INT REFERENCES "AccountInfo"("AccountID"),
    "SalTCSPayableAccountID"    INT REFERENCES "AccountInfo"("AccountID"),
    "SalTCSCriteria"            VARCHAR(40) NOT NULL DEFAULT 'Sales Invoice',
    "SalTCSLimit"               NUMERIC(18,2) NOT NULL DEFAULT 5000000,
    "SalTCSWithPAN"             NUMERIC(6,3)  NOT NULL DEFAULT 0.100,
    "SalTCSWithoutPAN"          NUMERIC(6,3)  NOT NULL DEFAULT 1.000,
    -- Billing Options
    "RateInDC"                  BOOLEAN NOT NULL DEFAULT TRUE,
    "SalesRateNegotiable"       BOOLEAN NOT NULL DEFAULT FALSE,
    "MaxRatePercent"            NUMERIC(6,2) NOT NULL DEFAULT 0,
    "BillDeptWise"              BOOLEAN NOT NULL DEFAULT TRUE,
    "BillGroupWise"             BOOLEAN NOT NULL DEFAULT TRUE,
    "BillClientWiseDept"        BOOLEAN NOT NULL DEFAULT FALSE,
    "BillBookWise"              BOOLEAN NOT NULL DEFAULT FALSE,
    "BillCashCredit"            BOOLEAN NOT NULL DEFAULT TRUE,
    "SalesRateInclGST"          BOOLEAN NOT NULL DEFAULT FALSE,
    "ModifiedDate"              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO "SystemConfig" ("ConfigID") VALUES (1) ON CONFLICT ("ConfigID") DO NOTHING;

-- 2. Application Settings (Key-Value Parameters matching screenshot 2)
CREATE TABLE IF NOT EXISTS "AppSettings" (
    "SettingID"    SERIAL PRIMARY KEY,
    "ParamKey"     VARCHAR(80) NOT NULL UNIQUE,
    "ParamLabel"   VARCHAR(160) NOT NULL,
    "ParamValue"   VARCHAR(250) NOT NULL DEFAULT '',
    "InputType"    VARCHAR(20) NOT NULL DEFAULT 'text', -- text | boolean | number | select
    "Options"      VARCHAR(250),
    "SortOrder"    INT NOT NULL DEFAULT 0,
    "ModifiedDate" TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO "AppSettings" ("ParamKey", "ParamLabel", "ParamValue", "InputType", "Options", "SortOrder") VALUES
    ('ENABLE_VOUCHER_COL',     'Enable Voucher Column in Transaction',            'True',            'boolean', 'True,False', 1),
    ('SHOW_PREV_RECORDS',      'Show Previous Records Upto Date',                 'Up To Date',      'select',  'Up To Date,Current Month,Current Quarter,Current FY', 2),
    ('OUTSTANDING_AGEING',     'Outstanding Ageing (Days)',                       '15,30,45,60,90',  'text',    NULL, 3),
    ('EXPIRY_AGEING',          'Expiry Ageing (Days)',                            '15,30,45,60,90',  'text',    NULL, 4),
    ('ENABLE_EXPIRY_DASH',     'Enable Expiry Dashboard',                         'True',            'boolean', 'True,False', 5),
    ('EXPIRY_ALERT_DAYS',      'Expiry Alert Period (Days) For Stock History',    '30',              'number',  NULL, 6),
    ('SHOW_CALENDAR',          'Show Calendar Widget',                            'Yes',             'select',  'Yes,No', 7),
    ('REPORT_PATH',            'Default Report Export Path',                      'F:\BizNexReports','text',    NULL, 8),
    ('SHOW_FIN_FROM',          'Show Financial From (Offset)',                    '0',               'number',  NULL, 9),
    ('SHOW_FIN_TO',            'Show Financial To (Offset)',                      '0',               'number',  NULL, 10),
    ('ASK_PRINT_CONFIRM',      'Ask Print Confirmation on New Transaction',       'True',            'boolean', 'True,False', 11),
    ('ROWS_IN_SALES_INV',      'Default Rows In Sales Invoice',                   '9',               'number',  NULL, 12),
    ('ADMIN_MAIL_ID',          'Administrator Mail ID',                           'admin@biznex.erp','text',    NULL, 13),
    ('EINVOICE_MODE',          'E-Invoice / E-Way Mode',                          'Sandbox / JSON',  'select',  'Sandbox / JSON,Live GSP API', 14),
    ('EWAY_THRESHOLD',         'E-Way Bill Threshold Amount (₹)',                 '50000',           'number',  NULL, 15)
ON CONFLICT ("ParamKey") DO NOTHING;

-- 3. Voucher Print Settings (matching screenshot 3)
CREATE TABLE IF NOT EXISTS "VoucherPrintSettings" (
    "PrintID"      SERIAL PRIMARY KEY,
    "VoucherType"  VARCHAR(50) NOT NULL,
    "BillType"     VARCHAR(40) NOT NULL DEFAULT 'Not Applicable',
    "AccountGroup" VARCHAR(40) NOT NULL DEFAULT 'Not Applicable',
    "CashCredit"   VARCHAR(20) NOT NULL DEFAULT 'All',
    "TaxType"      VARCHAR(20) NOT NULL DEFAULT 'GST',
    "TemplateName" VARCHAR(120) NOT NULL DEFAULT 'Standard GST Tax Invoice',
    "PrinterName"  VARCHAR(120) NOT NULL DEFAULT 'Microsoft Print to PDF',
    "PaperSize"    VARCHAR(20) NOT NULL DEFAULT 'A4',
    "IsLandscape"  BOOLEAN NOT NULL DEFAULT FALSE,
    "PromptPrint"  BOOLEAN NOT NULL DEFAULT FALSE,
    "ShowPreview"  BOOLEAN NOT NULL DEFAULT TRUE,
    "Copies"       INT NOT NULL DEFAULT 1,
    "ModifiedDate" TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO "VoucherPrintSettings" ("VoucherType", "TaxType", "TemplateName", "PrinterName", "PaperSize", "IsLandscape", "Copies")
SELECT v.vt, v.tt, v.tpl, v.prn, v.ps, v.land, 1
FROM (VALUES
    ('Sales Invoice',    'GST', 'Standard GST Tax Invoice', 'Microsoft Print to PDF', 'A5', TRUE),
    ('Delivery Challan', 'GST', 'Delivery Challan Note',    'Microsoft Print to PDF', 'A5', TRUE),
    ('Sales Return',     'GST', 'Credit Note (GST)',        'Microsoft Print to PDF', 'A5', TRUE),
    ('Purchase Order',   'GST', 'Purchase Order Format',    'Microsoft Print to PDF', 'A4', FALSE),
    ('Purchase Invoice', 'GST', 'Purchase Invoice Summary', 'Microsoft Print to PDF', 'A4', FALSE),
    ('Purchase Return',  'GST', 'Debit Note (GST)',         'Microsoft Print to PDF', 'A5', TRUE),
    ('Other Purchase',   'GST', 'Service / Expense Bill',   'Microsoft Print to PDF', 'A4', FALSE),
    ('Other Sales',      'GST', 'Service / Income Bill',    'Microsoft Print to PDF', 'A4', FALSE),
    ('Receipt',          'GST', 'Payment Receipt Voucher',  'Microsoft Print to PDF', 'A5', TRUE),
    ('Payment',          'GST', 'Payment Voucher',          'Microsoft Print to PDF', 'A5', TRUE)
) AS v(vt, tt, tpl, prn, ps, land)
WHERE NOT EXISTS (SELECT 1 FROM "VoucherPrintSettings" LIMIT 1);

-- 4. E-Invoice (IRN) Columns on SalesInvoices & PurchaseInvoices
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EInvoiceStatus"      VARCHAR(20) DEFAULT 'Pending';
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EInvoiceIRN"         VARCHAR(80);
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EInvoiceAckNo"       VARCHAR(40);
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EInvoiceAckDate"     TIMESTAMPTZ;
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EInvoiceCancelDate"  TIMESTAMPTZ;
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EInvoiceCancelReason" VARCHAR(200);
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EWayBillNo"          VARCHAR(30);
ALTER TABLE "SalesInvoices" ADD COLUMN IF NOT EXISTS "EWayValidUpto"       TIMESTAMPTZ;

ALTER TABLE "DeliveryChallans" ADD COLUMN IF NOT EXISTS "EWayBillNo"    VARCHAR(30);
ALTER TABLE "DeliveryChallans" ADD COLUMN IF NOT EXISTS "EWayValidUpto" TIMESTAMPTZ;

-- 5. E-Way Bills Table (matching screenshot 5)
CREATE TABLE IF NOT EXISTS "EWayBills" (
    "EWayID"         SERIAL PRIMARY KEY,
    "DocType"        VARCHAR(30) NOT NULL DEFAULT 'SalesInvoice', -- SalesInvoice | DeliveryChallan | PurchaseInvoice
    "DocID"          INT NOT NULL,
    "DocNo"          VARCHAR(50) NOT NULL,
    "EWayBillNo"     VARCHAR(30),
    "IRN"            VARCHAR(80),
    "DistanceKm"     INT NOT NULL DEFAULT 0,
    "Transporter"    VARCHAR(120),
    "TransporterID"  VARCHAR(30),
    "LRNo"           VARCHAR(50),
    "LRDate"         DATE,
    "VehicleNo"      VARCHAR(30),
    "BillDate"       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ValidUptoDate"  TIMESTAMPTZ,
    "Status"         VARCHAR(20) NOT NULL DEFAULT 'Saved', -- Saved | Generated | Cancelled
    "PayloadJSON"    JSONB,
    "CreatedDate"    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "ModifiedDate"   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE ("DocType", "DocID")
);

CREATE INDEX IF NOT EXISTS "IX_EWay_Doc" ON "EWayBills" ("DocType", "DocID");

-- 6. Attach automatic Audit Trail triggers
DO $$
DECLARE
    tbl TEXT;
BEGIN
    IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'fn_audit_trail') THEN
        FOREACH tbl IN ARRAY ARRAY['SystemConfig', 'AppSettings', 'VoucherPrintSettings', 'EWayBills']
        LOOP
            EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'trg_audit_' || tbl, tbl);
            EXECUTE format(
                'CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I FOR EACH ROW EXECUTE FUNCTION fn_audit_trail()',
                'trg_audit_' || tbl, tbl
            );
        END LOOP;
    END IF;
END $$;

-- 7. Seed RBAC Modules
INSERT INTO "Modules" ("ModuleCode", "ModuleName", "Category", "Route", "SortOrder", "IsActive")
VALUES
    ('SYS_CONFIG',   'GST & Accounting Config',  'Admin', '/admin/configuration',  51, TRUE),
    ('APP_SETTINGS', 'Application Settings',     'Admin', '/admin/app-settings',   52, TRUE),
    ('PRINT_CONFIG', 'Voucher Print Profiles',   'Admin', '/admin/print-settings', 53, TRUE),
    ('GST_EINVOICE', 'E-Invoice & E-Way Hub',    'Sales', '/sales/einvoice-eway',  36, TRUE)
ON CONFLICT ("ModuleCode") DO NOTHING;

INSERT INTO "RolePermissions" ("RoleID", "ModuleID", "CanView", "CanAdd", "CanEdit", "CanDelete", "CanPrint", "CanExport")
SELECT r."RoleID", m."ModuleID", TRUE, TRUE, TRUE, TRUE, TRUE, TRUE
FROM "Roles" r
CROSS JOIN "Modules" m
WHERE r."RoleCode" = 'ADMIN'
  AND m."ModuleCode" IN ('SYS_CONFIG', 'APP_SETTINGS', 'PRINT_CONFIG', 'GST_EINVOICE')
ON CONFLICT ("RoleID", "ModuleID") DO NOTHING;
