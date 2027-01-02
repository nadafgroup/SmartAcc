-- =============================================================================
-- BizNex ERP — Additional Masters (Godowns, Departments, Product Openings,
-- Transports, Narrations)
-- Mirrors dssAgri.NET:
--   UNITED2526.dbo.mst014      -> "Godowns" (enhanced)
--   UNITED2526.dbo.mst007      -> "Departments"
--   UNITED2526.dbo.mst010_01   -> "ProductOpenings"
--   UNITED2526.dbo.mst016      -> "Transports"
--   DssAgriMaster.dbo.mst018   -> "Narrations"
-- =============================================================================

-- 1. Enhance Godowns (dbo.mst014)
ALTER TABLE "Godowns"
    ADD COLUMN IF NOT EXISTS "LegacyGwnCode"  INTEGER,
    ADD COLUMN IF NOT EXISTS "Alias"          VARCHAR(20) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "GodownPlace"    VARCHAR(60) NOT NULL DEFAULT 'Inside Octroi',
    ADD COLUMN IF NOT EXISTS "Address"        VARCHAR(400) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "City"           VARCHAR(100) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "Pincode"        VARCHAR(12) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "State"          VARCHAR(60) NOT NULL DEFAULT 'MAHARASHTRA',
    ADD COLUMN IF NOT EXISTS "Phone"          VARCHAR(100) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "Mobile"         VARCHAR(100) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "ContactPerson"  VARCHAR(120) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "ShowForBank"    BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS "ModifiedDate"   TIMESTAMP;
CREATE UNIQUE INDEX IF NOT EXISTS "UQ_Godowns_LegacyGwnCode" ON "Godowns"("LegacyGwnCode") WHERE "LegacyGwnCode" IS NOT NULL;

-- 2. Departments / Bill Types (dbo.mst007)
CREATE TABLE IF NOT EXISTS "Departments" (
    "DepartmentID"     SERIAL PRIMARY KEY,
    "LegacyDeptCode"   INTEGER UNIQUE,
    "BillType"         VARCHAR(120) NOT NULL,
    "BillAlias"        VARCHAR(30) NOT NULL DEFAULT '',
    "BillCopies"       INTEGER NOT NULL DEFAULT 3,
    "PriceList"        VARCHAR(40) NOT NULL DEFAULT 'WholeSale',
    "BillFile"         VARCHAR(300) NOT NULL DEFAULT '',
    "GodownID"         INTEGER REFERENCES "Godowns"("GodownID") ON DELETE SET NULL,
    "IsSubsidyAllowed" BOOLEAN NOT NULL DEFAULT FALSE,
    "IsActive"         BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"      TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"     TIMESTAMP
);

-- 3. Product Opening Stock (dbo.mst010_01)
CREATE TABLE IF NOT EXISTS "ProductOpenings" (
    "OpeningID"       SERIAL PRIMARY KEY,
    "LegacyHeadId"    VARCHAR(60) UNIQUE,
    "FirmID"          INTEGER REFERENCES "Firms"("FirmID") ON DELETE SET NULL,
    "BranchID"        INTEGER REFERENCES "Branches"("BranchID") ON DELETE SET NULL,
    "FinancialYearID" INTEGER REFERENCES "FinancialYears"("FinancialYearID") ON DELETE SET NULL,
    "DepartmentID"    INTEGER REFERENCES "Departments"("DepartmentID") ON DELETE SET NULL,
    "ProductID"       INTEGER NOT NULL REFERENCES "Products"("ProductID") ON DELETE CASCADE,
    "GodownID"        INTEGER REFERENCES "Godowns"("GodownID") ON DELETE SET NULL,
    "BatchNo"         VARCHAR(100) NOT NULL DEFAULT '',
    "MfgDate"         DATE,
    "ExpiryDate"      DATE,
    "CFTL"            VARCHAR(20) NOT NULL DEFAULT '',
    "Cases"           NUMERIC(14,2) NOT NULL DEFAULT 0,
    "Qty"             NUMERIC(14,3) NOT NULL DEFAULT 0,
    "Rate"            NUMERIC(14,2) NOT NULL DEFAULT 0,
    "Amount"          NUMERIC(16,2) NOT NULL DEFAULT 0,
    "MRP"             NUMERIC(14,2) NOT NULL DEFAULT 0,
    "SaleQty"         NUMERIC(14,3) NOT NULL DEFAULT 0,
    "CreatedDate"     TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"    TIMESTAMP
);
CREATE INDEX IF NOT EXISTS "IX_ProductOpenings_Product" ON "ProductOpenings"("ProductID");
CREATE INDEX IF NOT EXISTS "IX_ProductOpenings_Dept" ON "ProductOpenings"("DepartmentID");
CREATE INDEX IF NOT EXISTS "IX_ProductOpenings_Godown" ON "ProductOpenings"("GodownID");
CREATE INDEX IF NOT EXISTS "IX_ProductOpenings_Scope" ON "ProductOpenings"("FirmID", "BranchID", "FinancialYearID");

-- 4. Transports (dbo.mst016)
CREATE TABLE IF NOT EXISTS "Transports" (
    "TransportID"    SERIAL PRIMARY KEY,
    "LegacyTransCode" INTEGER UNIQUE,
    "TransportName"  VARCHAR(240) NOT NULL,
    "Address"        VARCHAR(300) NOT NULL DEFAULT '',
    "ContactNo"      VARCHAR(100) NOT NULL DEFAULT '',
    "Narration"      VARCHAR(300) NOT NULL DEFAULT '',
    "IsActive"       BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"    TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"   TIMESTAMP
);

-- 5. Standard Narrations (DssAgriMaster.dbo.mst018)
CREATE TABLE IF NOT EXISTS "Narrations" (
    "NarrationID"     SERIAL PRIMARY KEY,
    "LegacyNarCode"   INTEGER UNIQUE,
    "NarrationText"   VARCHAR(500) NOT NULL,
    "NarrationTypeID" INTEGER,
    "IsActive"        BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"     TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"    TIMESTAMP
);
