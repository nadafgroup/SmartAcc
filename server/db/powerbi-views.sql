-- =====================================================================
-- AccSmart Power BI Analytics Views (PostgreSQL)
-- Connect Power BI Desktop -> Get Data -> PostgreSQL database
-- Server: localhost:5432 | Database: AccSmartDB
-- =====================================================================

-- 1. Daybook / All Voucher Entries (Fact Table)
CREATE OR REPLACE VIEW "vw_bi_daybook" AS
SELECT
    v."VoucherID",
    v."VoucherNo",
    v."VoucherDate",
    EXTRACT(YEAR FROM v."VoucherDate")::int AS "Year",
    EXTRACT(MONTH FROM v."VoucherDate")::int AS "MonthNo",
    TO_CHAR(v."VoucherDate", 'Mon YYYY') AS "MonthName",
    v."VoucherType",
    v."ReferenceNo",
    v."Status",
    f."TradeName" AS "FirmName",
    b."Name" AS "BranchName",
    fy."YearCode" AS "FinancialYear",
    vl."LineNo",
    ai."AccountID",
    ai."AccountCode",
    ai."AccountName",
    ag."GroupName",
    ag."GroupType",
    ag."NatureOfAccount",
    vl."DebitAmount",
    vl."CreditAmount",
    (vl."DebitAmount" - vl."CreditAmount") AS "NetAmount",
    COALESCE(NULLIF(vl."Narration", ''), v."Narration") AS "Narration"
FROM "Vouchers" v
INNER JOIN "VoucherLines" vl ON v."VoucherID" = vl."VoucherID"
INNER JOIN "AccountInfo" ai ON vl."AccountID" = ai."AccountID"
LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
LEFT JOIN "Firms" f ON v."FirmID" = f."FirmID"
LEFT JOIN "Branches" b ON v."BranchID" = b."BranchID"
LEFT JOIN "FinancialYears" fy ON v."FinancialYearID" = fy."FinancialYearID";

-- 2. Account Ledger Summary (with Opening & Closing Balance)
CREATE OR REPLACE VIEW "vw_bi_trial_balance" AS
SELECT
    ai."AccountID",
    ai."AccountCode",
    ai."AccountName",
    ai."City",
    ai."State",
    ag."GroupName",
    ag."GroupType",
    ag."NatureOfAccount",
    CASE WHEN ai."BalanceType" = 'Cr' THEN 0 ELSE COALESCE(ai."OpeningBalance", 0) END AS "OpeningDebit",
    CASE WHEN ai."BalanceType" = 'Cr' THEN COALESCE(ai."OpeningBalance", 0) ELSE 0 END AS "OpeningCredit",
    COALESCE(SUM(vl."DebitAmount"), 0) AS "PeriodDebit",
    COALESCE(SUM(vl."CreditAmount"), 0) AS "PeriodCredit",
    CASE
        WHEN ((CASE WHEN ai."BalanceType" = 'Cr' THEN -COALESCE(ai."OpeningBalance", 0) ELSE COALESCE(ai."OpeningBalance", 0) END)
              + COALESCE(SUM(vl."DebitAmount" - vl."CreditAmount"), 0)) > 0
        THEN (CASE WHEN ai."BalanceType" = 'Cr' THEN -COALESCE(ai."OpeningBalance", 0) ELSE COALESCE(ai."OpeningBalance", 0) END)
              + COALESCE(SUM(vl."DebitAmount" - vl."CreditAmount"), 0)
        ELSE 0
    END AS "ClosingDebit",
    CASE
        WHEN ((CASE WHEN ai."BalanceType" = 'Cr' THEN -COALESCE(ai."OpeningBalance", 0) ELSE COALESCE(ai."OpeningBalance", 0) END)
              + COALESCE(SUM(vl."DebitAmount" - vl."CreditAmount"), 0)) < 0
        THEN ABS((CASE WHEN ai."BalanceType" = 'Cr' THEN -COALESCE(ai."OpeningBalance", 0) ELSE COALESCE(ai."OpeningBalance", 0) END)
              + COALESCE(SUM(vl."DebitAmount" - vl."CreditAmount"), 0))
        ELSE 0
    END AS "ClosingCredit"
FROM "AccountInfo" ai
LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
LEFT JOIN "VoucherLines" vl ON vl."AccountID" = ai."AccountID"
WHERE ai."IsActive" = TRUE
GROUP BY ai."AccountID", ai."AccountCode", ai."AccountName", ai."City", ai."State",
         ag."GroupName", ag."GroupType", ag."NatureOfAccount", ai."OpeningBalance", ai."BalanceType";

-- 3. Profit & Loss View (Income & Expenses)
CREATE OR REPLACE VIEW "vw_bi_profit_loss" AS
SELECT
    "AccountID",
    "AccountCode",
    "AccountName",
    "GroupName",
    "GroupType",
    CASE
        WHEN LOWER(COALESCE("GroupType", '')) LIKE '%income%' OR LOWER(COALESCE("GroupType", '')) LIKE '%revenue%' THEN 'Income'
        ELSE 'Expense'
    END AS "PLSection",
    CASE
        WHEN LOWER(COALESCE("GroupType", '')) LIKE '%income%' OR LOWER(COALESCE("GroupType", '')) LIKE '%revenue%' THEN ("ClosingCredit" - "ClosingDebit")
        ELSE ("ClosingDebit" - "ClosingCredit")
    END AS "Amount"
FROM "vw_bi_trial_balance"
WHERE LOWER(COALESCE("GroupType", '')) LIKE '%income%'
   OR LOWER(COALESCE("GroupType", '')) LIKE '%revenue%'
   OR LOWER(COALESCE("GroupType", '')) LIKE '%expense%';

-- 4. Balance Sheet View (Assets, Current Assets, Liabilities, Current Liabilities & Equity)
CREATE OR REPLACE VIEW "vw_bi_balance_sheet" AS
SELECT
    "AccountID",
    "AccountCode",
    "AccountName",
    "GroupName",
    "GroupType",
    CASE
        WHEN LOWER(COALESCE("GroupType", '')) LIKE '%asset%' THEN 'Assets'
        ELSE 'Liabilities & Equity'
    END AS "BSSection",
    CASE
        WHEN LOWER(COALESCE("GroupType", '')) LIKE '%asset%' THEN ("ClosingDebit" - "ClosingCredit")
        ELSE ("ClosingCredit" - "ClosingDebit")
    END AS "Amount"
FROM "vw_bi_trial_balance"
WHERE LOWER(COALESCE("GroupType", '')) LIKE '%asset%'
   OR LOWER(COALESCE("GroupType", '')) LIKE '%liabilit%'
   OR LOWER(COALESCE("GroupType", '')) LIKE '%equity%'
   OR LOWER(COALESCE("GroupType", '')) LIKE '%capital%';

-- 5. Stock & Inventory Valuation View
CREATE OR REPLACE VIEW "vw_bi_stock_summary" AS
SELECT
    p."ProductID",
    p."ProductCode",
    p."ProductName",
    p."Category",
    p."Price",
    p."StockQuantity",
    ROUND((p."Price" * p."StockQuantity")::numeric, 2) AS "StockValue",
    p."IsActive",
    COALESCE(SUM(pi."Quantity"), 0) AS "TotalPurchasedQty",
    COALESCE(SUM(pi."LineTotal"), 0) AS "TotalPurchaseValue"
FROM "Products" p
LEFT JOIN "PurchaseInvoiceItems" pi ON pi."ProductID" = p."ProductID"
GROUP BY p."ProductID";

-- 6. Purchase Register View
CREATE OR REPLACE VIEW "vw_bi_purchases" AS
SELECT
    p."PurchaseID",
    p."InvoiceNo",
    p."InvoiceDate",
    EXTRACT(YEAR FROM p."InvoiceDate")::int AS "Year",
    TO_CHAR(p."InvoiceDate", 'Mon YYYY') AS "MonthName",
    p."BillNo",
    p."PaymentMode",
    p."Status",
    ai."AccountCode" AS "SupplierCode",
    ai."AccountName" AS "SupplierName",
    ai."City" AS "SupplierCity",
    ai."State" AS "SupplierState",
    pr."ProductCode",
    pr."ProductName",
    pr."Category",
    u."UnitCode",
    pi."Quantity",
    pi."Rate",
    pi."DiscountPercent",
    pi."TaxPercent",
    pi."TaxAmount",
    pi."LineTotal",
    p."NetAmount" AS "InvoiceNetAmount"
FROM "PurchaseInvoices" p
INNER JOIN "PurchaseInvoiceItems" pi ON p."PurchaseID" = pi."PurchaseID"
INNER JOIN "AccountInfo" ai ON p."SupplierAccountID" = ai."AccountID"
INNER JOIN "Products" pr ON pi."ProductID" = pr."ProductID"
LEFT JOIN "Units" u ON pi."UnitID" = u."UnitID";

-- 7. Dimension Table: Accounts
CREATE OR REPLACE VIEW "vw_bi_dim_accounts" AS
SELECT
    ai."AccountID",
    ai."AccountCode",
    ai."AccountName",
    ag."GroupName",
    ag."GroupType",
    ag."NatureOfAccount",
    ai."City",
    ai."State",
    ai."GSTIN",
    ai."PAN",
    ai."IsActive"
FROM "AccountInfo" ai
LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID";
