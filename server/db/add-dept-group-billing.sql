-- =============================================================================
-- BizNex ERP — Department-Wise (Purchase & Sales) and Group-Wise (Sales Invoice
-- & Sales Return ONLY) Billing Columns
-- Controlled by SystemConfig.BillDeptWise & SystemConfig.BillGroupWise
-- =============================================================================

-- DepartmentID on Purchase & Sales trading tables (NOT Finance vouchers)
ALTER TABLE "PurchaseOrders"   ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "PurchaseInwards"  ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "PurchaseInvoices" ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "PurchaseReturns"  ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "OtherPurchases"   ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;

ALTER TABLE "SalesQuotations"  ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "SalesOrders"      ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "DeliveryChallans" ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "SalesInvoices"    ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "SalesReturns"     ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;
ALTER TABLE "OtherSales"       ADD COLUMN IF NOT EXISTS "DepartmentID" INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL;

-- ProductGroupID ONLY on Sales Invoices & Sales Returns
ALTER TABLE "SalesInvoices"    ADD COLUMN IF NOT EXISTS "ProductGroupID" INTEGER REFERENCES "ProductGroups"("GroupID") ON DELETE SET NULL;
ALTER TABLE "SalesReturns"     ADD COLUMN IF NOT EXISTS "ProductGroupID" INTEGER REFERENCES "ProductGroups"("GroupID") ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS "IX_PurchaseInvoices_Dept" ON "PurchaseInvoices"("FinancialYearID", "DepartmentID");
CREATE INDEX IF NOT EXISTS "IX_SalesInvoices_DeptGrp" ON "SalesInvoices"("FinancialYearID", "DepartmentID", "ProductGroupID");
CREATE INDEX IF NOT EXISTS "IX_SalesReturns_DeptGrp"  ON "SalesReturns"("FinancialYearID", "DepartmentID", "ProductGroupID");
