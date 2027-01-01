-- =====================================================================
-- AccSmart Automatic Database Audit Trail (PostgreSQL)
-- Captures INSERT (CREATE), UPDATE (EDIT with field diff), and DELETE
-- on ALL business, master, transaction & security tables automatically!
-- =====================================================================

-- 1. Extend AuditLogs with Before/After snapshots and ChangedFields
ALTER TABLE "AuditLogs" ADD COLUMN IF NOT EXISTS "OldData" JSONB;
ALTER TABLE "AuditLogs" ADD COLUMN IF NOT EXISTS "NewData" JSONB;
ALTER TABLE "AuditLogs" ADD COLUMN IF NOT EXISTS "ChangedFields" TEXT;

CREATE INDEX IF NOT EXISTS "IX_AuditLogs_EntityName" ON "AuditLogs" ("EntityName");

-- 2. Trigger function capturing exact Old/New snapshots and changed columns
CREATE OR REPLACE FUNCTION fn_audit_trail()
RETURNS TRIGGER AS $$
DECLARE
    v_action TEXT;
    v_old JSONB := NULL;
    v_new JSONB := NULL;
    v_changed TEXT := NULL;
    v_entity_id TEXT := '';
    v_user TEXT;
    v_pk_col TEXT;
    v_details TEXT;
BEGIN
    -- Never audit the AuditLogs table itself
    IF TG_TABLE_NAME = 'AuditLogs' THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
    END IF;

    -- Read app user if set via SET LOCAL app.current_user, else fallback to System
    v_user := COALESCE(NULLIF(current_setting('app.current_user', true), ''), 'System');

    IF TG_OP = 'INSERT' THEN
        v_action := 'CREATE';
        v_new := to_jsonb(NEW);
        -- Redact sensitive password fields in audit snapshot
        IF v_new ? 'Password' THEN v_new := v_new || jsonb_build_object('Password', '***'); END IF;
        IF v_new ? 'PasswordHash' THEN v_new := v_new || jsonb_build_object('PasswordHash', '***'); END IF;
        v_details := 'Created record in ' || TG_TABLE_NAME;
    ELSIF TG_OP = 'UPDATE' THEN
        v_action := 'EDIT';
        v_old := to_jsonb(OLD);
        v_new := to_jsonb(NEW);

        -- Compute exact list of changed columns (ignoring ModifiedDate / UpdatedAt)
        SELECT string_agg(k, ', ' ORDER BY k)
        INTO v_changed
        FROM jsonb_object_keys(v_new) AS k
        WHERE k NOT IN ('ModifiedDate', 'UpdatedAt', 'LastLoginDate')
          AND (v_old -> k) IS DISTINCT FROM (v_new -> k);

        -- Skip pure timestamp-only updates (like LastLoginDate)
        IF v_changed IS NULL OR v_changed = '' THEN
            RETURN NEW;
        END IF;

        IF v_old ? 'Password' THEN v_old := v_old || jsonb_build_object('Password', '***'); END IF;
        IF v_old ? 'PasswordHash' THEN v_old := v_old || jsonb_build_object('PasswordHash', '***'); END IF;
        IF v_new ? 'Password' THEN v_new := v_new || jsonb_build_object('Password', '***'); END IF;
        IF v_new ? 'PasswordHash' THEN v_new := v_new || jsonb_build_object('PasswordHash', '***'); END IF;

        v_details := 'Edited ' || TG_TABLE_NAME || ' — Changed: ' || v_changed;
    ELSIF TG_OP = 'DELETE' THEN
        v_action := 'DELETE';
        v_old := to_jsonb(OLD);
        IF v_old ? 'Password' THEN v_old := v_old || jsonb_build_object('Password', '***'); END IF;
        IF v_old ? 'PasswordHash' THEN v_old := v_old || jsonb_build_object('PasswordHash', '***'); END IF;
        v_details := 'Deleted record from ' || TG_TABLE_NAME;
    END IF;

    -- Try to extract primary key value dynamically (first column ending in ID)
    SELECT a.attname INTO v_pk_col
    FROM pg_index i
    JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
    WHERE i.indrelid = TG_RELID AND i.indisprimary
    LIMIT 1;

    IF v_pk_col IS NOT NULL THEN
        IF v_new IS NOT NULL THEN
            v_entity_id := COALESCE(v_new ->> v_pk_col, '');
        ELSIF v_old IS NOT NULL THEN
            v_entity_id := COALESCE(v_old ->> v_pk_col, '');
        END IF;
    END IF;

    INSERT INTO "AuditLogs" ("Username", "Action", "Module", "EntityName", "EntityID", "Details", "OldData", "NewData", "ChangedFields")
    VALUES (v_user, v_action, 'Data Audit', TG_TABLE_NAME, v_entity_id, v_details, v_old, v_new, v_changed);

    IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END;
$$ LANGUAGE plpgsql;

-- 3. Attach trigger to every base table in public schema (except AuditLogs)
DO $$
DECLARE
    tbl RECORD;
BEGIN
    FOR tbl IN
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public'
          AND table_type = 'BASE TABLE'
          AND table_name <> 'AuditLogs'
        ORDER BY table_name
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'trg_audit_' || tbl.table_name, tbl.table_name);
        EXECUTE format(
            'CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I FOR EACH ROW EXECUTE FUNCTION fn_audit_trail()',
            'trg_audit_' || tbl.table_name,
            tbl.table_name
        );
    END LOOP;
END $$;
