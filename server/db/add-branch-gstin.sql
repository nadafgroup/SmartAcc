-- Add branch-level GSTIN (Indian GST registration is state-wise / branch-wise)
ALTER TABLE "Branches"
    ADD COLUMN IF NOT EXISTS "GSTIN" VARCHAR(15) NOT NULL DEFAULT '';
