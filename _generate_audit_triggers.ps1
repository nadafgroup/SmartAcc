$ErrorActionPreference = 'Stop'

$inFile = 'F:\RashidWeb\AccSmart\_audit_columns.txt'
$outFile = 'F:\RashidWeb\AccSmart\create-audit-trail-all-tables.sql'

# Only audit columns of these types directly in XML (skip text/ntext/image/timestamp/rowversion/sql_variant/xml)
$skipType = @('text','ntext','image','timestamp','rowversion','sql_variant','xml')

$tables = @{}
foreach ($line in [System.IO.File]::ReadAllLines($inFile)) {
    $line = $line.Trim()
    if (-not $line) { continue }
    $p = $line.Split('|')
    if ($p.Count -lt 7) { continue }
    $tbl = $p[0]; $col = $p[1]; $type = $p[2]; $maxLen = $p[3]; $prec = $p[4]; $scale = $p[5]; $ord = [int]$p[6]
    if (-not $tables.ContainsKey($tbl)) { $tables[$tbl] = New-Object System.Collections.ArrayList }
    [void]$tables[$tbl].Add([pscustomobject]@{ Name=$col; Type=$type; MaxLen=$maxLen; Prec=$prec; Scale=$scale; Ord=$ord })
}

function Gen-TableTrigger {
    param([string]$Table, $Columns)

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("-- ===== Audit trigger for [$Table] =====")
    [void]$sb.AppendLine("IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_$Table')")
    [void]$sb.AppendLine("    DROP TRIGGER [dbo].[trg_Audit_$Table];")
    [void]$sb.AppendLine("GO")
    [void]$sb.AppendLine("CREATE TRIGGER [dbo].[trg_Audit_$Table]")
    [void]$sb.AppendLine("ON [dbo].[$Table]")
    [void]$sb.AppendLine("AFTER INSERT, UPDATE, DELETE")
    [void]$sb.AppendLine("AS")
    [void]$sb.AppendLine("BEGIN")
    [void]$sb.AppendLine("    SET NOCOUNT ON;")
    [void]$sb.AppendLine("    DECLARE @op varchar(10);")
    [void]$sb.AppendLine("    DECLARE @changedBy nvarchar(200);")
    [void]$sb.AppendLine("    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');")
    [void]$sb.AppendLine("    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();")
    [void]$sb.AppendLine("    DECLARE @now datetime;")
    [void]$sb.AppendLine("    SET @now = GETDATE();")

    # Build a full row snapshot expression function
    $func = "CREATE FUNCTION dbo.fn_Audit_$Table`_Snapshot ("
    $parts = @()
    foreach ($c in ($Columns | Sort-Object Ord)) {
        $t = $c.Type.ToLower()
        if ($skipType -contains $t) { continue }
        # We will pass columns positionally; build a table-valued function returning XML
    }
    # Simpler approach: generate inline XML directly in trigger using a SELECT ... FOR XML RAW over the pseudo-table

    # Build column list to snapshot
    $snapshotCols = @()
    foreach ($c in ($Columns | Sort-Object Ord)) {
        $t = $c.Type.ToLower()
        if ($skipType -contains $t) { continue }
        $snapshotCols += $c.Name
    }

    # Key value expression (best effort: use primary key cols if obvious, else first col)
    $keyCol = ($Columns | Sort-Object Ord | Select-Object -First 1).Name

    $colList = ($snapshotCols | ForEach-Object { "[$_]" }) -join ', '

    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("    -- INSERTED")
    [void]$sb.AppendLine("    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)")
    [void]$sb.AppendLine("    BEGIN")
    [void]$sb.AppendLine("        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)")
    [void]$sb.AppendLine("        SELECT '$Table', 'INSERT', CONVERT(nvarchar(200), i.[$keyCol]), @changedBy, @now, NULL, x.NewXml")
    [void]$sb.AppendLine("        FROM inserted i")
    [void]$sb.AppendLine("        CROSS APPLY (SELECT (SELECT $colList FROM inserted WHERE [$keyCol] = i.[$keyCol] FOR XML PATH('row'), TYPE) AS NewXml) x;")
    [void]$sb.AppendLine("    END")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("    -- DELETE")
    [void]$sb.AppendLine("    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)")
    [void]$sb.AppendLine("    BEGIN")
    [void]$sb.AppendLine("        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)")
    [void]$sb.AppendLine("        SELECT '$Table', 'DELETE', CONVERT(nvarchar(200), d.[$keyCol]), @changedBy, @now, x.OldXml, NULL")
    [void]$sb.AppendLine("        FROM deleted d")
    [void]$sb.AppendLine("        CROSS APPLY (SELECT (SELECT $colList FROM deleted WHERE [$keyCol] = d.[$keyCol] FOR XML PATH('row'), TYPE) AS OldXml) x;")
    [void]$sb.AppendLine("    END")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("    -- UPDATE")
    [void]$sb.AppendLine("    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)")
    [void]$sb.AppendLine("    BEGIN")
    [void]$sb.AppendLine("        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)")
    [void]$sb.AppendLine("        SELECT '$Table', 'UPDATE', CONVERT(nvarchar(200), i.[$keyCol]), @changedBy, @now, xo.OldXml, xn.NewXml")
    [void]$sb.AppendLine("        FROM inserted i")
    [void]$sb.AppendLine("        CROSS APPLY (SELECT (SELECT $colList FROM deleted WHERE [$keyCol] = i.[$keyCol] FOR XML PATH('row'), TYPE) AS OldXml) xo")
    [void]$sb.AppendLine("        CROSS APPLY (SELECT (SELECT $colList FROM inserted WHERE [$keyCol] = i.[$keyCol] FOR XML PATH('row'), TYPE) AS NewXml) xn;")
    [void]$sb.AppendLine("    END")
    [void]$sb.AppendLine("END")
    [void]$sb.AppendLine("GO")
    [void]$sb.AppendLine("")
    return $sb.ToString()
}

# Header
$header = @"
/* ============================================================
   AUDIT TRAIL FOR UNITED2526
   Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
   Target: SQL Server 2008 R2
   ============================================================ */
USE [UNITED2526];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ---------- 1. Central Audit Log table ---------- */
IF OBJECT_ID('dbo.Audit_Log', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Audit_Log (
        AuditId     bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_Audit_Log PRIMARY KEY,
        TableName   nvarchar(128)  NOT NULL,
        Operation   varchar(10)    NOT NULL,
        KeyValue    nvarchar(200)  NULL,
        ChangedBy   nvarchar(200)  NULL,
        ChangedAt   datetime       NOT NULL CONSTRAINT DF_Audit_Log_ChangedAt DEFAULT (GETDATE()),
        OldValues   xml            NULL,
        NewValues   xml            NULL
    );
    CREATE INDEX IX_Audit_Log_Table_Time ON dbo.Audit_Log (TableName, ChangedAt DESC);
    CREATE INDEX IX_Audit_Log_ChangedAt ON dbo.Audit_Log (ChangedAt DESC);
    CREATE INDEX IX_Audit_Log_ChangedBy ON dbo.Audit_Log (ChangedBy);
END
GO

"@

$body = New-Object System.Text.StringBuilder
[void]$body.Append($header)

$count = 0
foreach ($tbl in ($tables.Keys | Sort-Object)) {
    $cols = $tables[$tbl]
    # Skip audit table itself
    if ($tbl -eq 'Audit_Log') { continue }
    [void]$body.Append((Gen-TableTrigger -Table $tbl -Columns $cols))
    $count++
}

[void]$body.AppendLine("/* Total tables with audit triggers: $count */")

[System.IO.File]::WriteAllText($outFile, $body.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Generated $outFile with $count table triggers."
