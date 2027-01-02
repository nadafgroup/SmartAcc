-- BizNex ERP: Finance Credit Note / Debit Note & Sales Quotation tables
-- Safe & idempotent: can be run multiple times.

CREATE TABLE IF NOT EXISTS "FinanceNotes" (
    "NoteID" SERIAL PRIMARY KEY,
    "NoteType" VARCHAR(20) NOT NULL CHECK ("NoteType" IN ('CreditNote', 'DebitNote')),
    "NoteNo" VARCHAR(50) NOT NULL UNIQUE,
    "NoteDate" DATE NOT NULL,
    "DocNo" VARCHAR(50),
    "AgainstType" VARCHAR(20) NOT NULL DEFAULT 'General',
    "AccountID" INTEGER NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "Reason" VARCHAR(120) DEFAULT 'Post sale discount',
    "MemoNo" VARCHAR(50),
    "TaxType" VARCHAR(30) DEFAULT 'GST',
    "GSTRegType" VARCHAR(30) DEFAULT 'Regular',
    "PartyType" VARCHAR(20) DEFAULT 'Local',
    "RefNo" VARCHAR(80),
    "RefDate" DATE,
    "BillNo" VARCHAR(80),
    "BillDate" DATE,
    "EInvoiceIRN" VARCHAR(100),
    "EInvoiceAckNo" VARCHAR(60),
    "EInvoiceAckDate" TIMESTAMP,
    "EInvoiceCancelDate" TIMESTAMP,
    "TaxableAmount" NUMERIC(14,2) DEFAULT 0,
    "SGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "CGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "IGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "NetAmount" NUMERIC(14,2) DEFAULT 0,
    "Remarks" TEXT,
    "Status" VARCHAR(20) DEFAULT 'Posted',
    "VoucherID" INTEGER,
    "FirmID" INTEGER,
    "BranchID" INTEGER,
    "FinancialYearID" INTEGER,
    "CreatedBy" VARCHAR(60) DEFAULT 'Admin',
    "CreatedDate" TIMESTAMP DEFAULT NOW(),
    "ModifiedDate" TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "FinanceNoteItems" (
    "NoteItemID" SERIAL PRIMARY KEY,
    "NoteID" INTEGER NOT NULL REFERENCES "FinanceNotes"("NoteID") ON DELETE CASCADE,
    "LineNo" INTEGER NOT NULL DEFAULT 1,
    "AccountID" INTEGER NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "TaxableAmount" NUMERIC(14,2) DEFAULT 0,
    "SGSTPercent" NUMERIC(6,2) DEFAULT 0,
    "SGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "CGSTPercent" NUMERIC(6,2) DEFAULT 0,
    "CGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "IGSTPercent" NUMERIC(6,2) DEFAULT 0,
    "IGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "TotalAmount" NUMERIC(14,2) DEFAULT 0,
    "Narration" TEXT,
    "AgainstRef" VARCHAR(30) DEFAULT 'None',
    "LinkedBill" VARCHAR(80),
    "HSNCode" VARCHAR(30)
);

CREATE INDEX IF NOT EXISTS "idx_finance_notes_scope" ON "FinanceNotes" ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_finance_notes_type"  ON "FinanceNotes" ("NoteType", "NoteDate");
CREATE INDEX IF NOT EXISTS "idx_finance_note_items_note" ON "FinanceNoteItems" ("NoteID");

CREATE TABLE IF NOT EXISTS "SalesQuotations" (
    "QuotationID" SERIAL PRIMARY KEY,
    "QuotationNo" VARCHAR(50) NOT NULL UNIQUE,
    "QuotationDate" DATE NOT NULL,
    "ValidUntil" DATE,
    "CustomerAccountID" INTEGER NOT NULL REFERENCES "AccountInfo"("AccountID"),
    "FirmID" INTEGER,
    "BranchID" INTEGER,
    "FinancialYearID" INTEGER,
    "SubTotal" NUMERIC(14,2) DEFAULT 0,
    "DiscountAmount" NUMERIC(14,2) DEFAULT 0,
    "TaxAmount" NUMERIC(14,2) DEFAULT 0,
    "NetAmount" NUMERIC(14,2) DEFAULT 0,
    "Status" VARCHAR(20) DEFAULT 'Open',
    "Remarks" TEXT,
    "CreatedBy" VARCHAR(60) DEFAULT 'Admin',
    "CreatedDate" TIMESTAMP DEFAULT NOW(),
    "ModifiedDate" TIMESTAMP DEFAULT NOW(),
    "CreditDays" INTEGER DEFAULT 0,
    "DueDate" DATE,
    "Transporter" VARCHAR(120),
    "Location" VARCHAR(120),
    "GSTNo" VARCHAR(30),
    "DeliveryAt" VARCHAR(200),
    "TaxType" VARCHAR(30) DEFAULT 'GST',
    "GSTRegType" VARCHAR(30) DEFAULT 'Regular',
    "PartyType" VARCHAR(20) DEFAULT 'Local',
    "RCM" VARCHAR(10) DEFAULT 'NO',
    "WithTOD" BOOLEAN DEFAULT FALSE,
    "DCNo" VARCHAR(50),
    "OtherTaxableAmount" NUMERIC(14,2) DEFAULT 0,
    "SGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "CGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "IGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "CessAmount" NUMERIC(14,2) DEFAULT 0,
    "RebateAmount" NUMERIC(14,2) DEFAULT 0,
    "PFCharges" NUMERIC(14,2) DEFAULT 0,
    "FreightCharges" NUMERIC(14,2) DEFAULT 0,
    "TCSAmount" NUMERIC(14,2) DEFAULT 0,
    "TDSApplicable" NUMERIC(14,2) DEFAULT 0,
    "TDSPercent" NUMERIC(6,2) DEFAULT 0,
    "TDSAmount" NUMERIC(14,2) DEFAULT 0,
    "RoundOff" NUMERIC(14,2) DEFAULT 0
);

CREATE TABLE IF NOT EXISTS "SalesQuotationItems" (
    "QuotationItemID" SERIAL PRIMARY KEY,
    "QuotationID" INTEGER NOT NULL REFERENCES "SalesQuotations"("QuotationID") ON DELETE CASCADE,
    "LineNo" INTEGER NOT NULL DEFAULT 1,
    "ProductID" INTEGER NOT NULL REFERENCES "Products"("ProductID"),
    "UnitID" INTEGER,
    "QuotedQty" NUMERIC(14,3) NOT NULL DEFAULT 0,
    "Rate" NUMERIC(14,2) DEFAULT 0,
    "DiscountPercent" NUMERIC(6,2) DEFAULT 0,
    "TaxPercent" NUMERIC(6,2) DEFAULT 0,
    "TaxAmount" NUMERIC(14,2) DEFAULT 0,
    "LineTotal" NUMERIC(14,2) DEFAULT 0,
    "Cases" NUMERIC(14,2) DEFAULT 0,
    "MRP" NUMERIC(14,2) DEFAULT 0,
    "GodownName" VARCHAR(80),
    "DiscPer" VARCHAR(10) DEFAULT 'Pct',
    "DiscRate" NUMERIC(14,2) DEFAULT 0,
    "DiscountAmount" NUMERIC(14,2) DEFAULT 0,
    "SpecialDiscount" NUMERIC(14,2) DEFAULT 0,
    "SGSTPercent" NUMERIC(6,2) DEFAULT 0,
    "SGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "CGSTPercent" NUMERIC(6,2) DEFAULT 0,
    "CGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "IGSTPercent" NUMERIC(6,2) DEFAULT 0,
    "IGSTAmount" NUMERIC(14,2) DEFAULT 0,
    "RebateAmount" NUMERIC(14,2) DEFAULT 0,
    "CessPercent" NUMERIC(6,2) DEFAULT 0,
    "CessAmount" NUMERIC(14,2) DEFAULT 0
);

CREATE INDEX IF NOT EXISTS "idx_sales_quotations_scope" ON "SalesQuotations" ("FirmID", "BranchID", "FinancialYearID");
CREATE INDEX IF NOT EXISTS "idx_sales_quotation_items_q" ON "SalesQuotationItems" ("QuotationID");

-- Allow CreditNote and DebitNote voucher types in Vouchers check constraint
ALTER TABLE "Vouchers" DROP CONSTRAINT IF EXISTS "CK_Vouchers_Type";
ALTER TABLE "Vouchers" ADD CONSTRAINT "CK_Vouchers_Type"
    CHECK ("VoucherType" IN ('Receipt', 'Payment', 'Contra', 'Journal', 'Sales', 'Purchase', 'PurchaseReturn', 'SalesReturn', 'CreditNote', 'DebitNote'));

-- Ensure legacy AccountGroups are linked to proper MainGroups (mg_code)
UPDATE "AccountGroups" SET "MainGroupID" = (SELECT "MainGroupID" FROM "MainGroups" WHERE "LegacyGrpCode" = 3  LIMIT 1) WHERE "GroupCode" = 'CASH' AND "MainGroupID" IS NULL;
UPDATE "AccountGroups" SET "MainGroupID" = (SELECT "MainGroupID" FROM "MainGroups" WHERE "LegacyGrpCode" = 25 LIMIT 1) WHERE "GroupCode" = 'BANK' AND "MainGroupID" IS NULL;
UPDATE "AccountGroups" SET "MainGroupID" = (SELECT "MainGroupID" FROM "MainGroups" WHERE "LegacyGrpCode" = 23 LIMIT 1) WHERE "GroupCode" IN ('SALES', '004SALEb') AND "MainGroupID" IS NULL;
UPDATE "AccountGroups" SET "MainGroupID" = (SELECT "MainGroupID" FROM "MainGroups" WHERE "LegacyGrpCode" = 24 LIMIT 1) WHERE "GroupCode" = 'PURCHASE' AND "MainGroupID" IS NULL;
UPDATE "AccountGroups" SET "MainGroupID" = (SELECT "MainGroupID" FROM "MainGroups" WHERE "LegacyGrpCode" = 28 LIMIT 1) WHERE "GroupCode" = 'ASSETS' AND "MainGroupID" IS NULL;
UPDATE "AccountGroups" SET "MainGroupID" = (SELECT "MainGroupID" FROM "MainGroups" WHERE "LegacyGrpCode" = 29 LIMIT 1) WHERE "GroupCode" = 'LIABILITIES' AND "MainGroupID" IS NULL;
