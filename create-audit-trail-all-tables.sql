/* ============================================================
   AUDIT TRAIL FOR UNITED2526
   Generated: 2026-12-07 16:17:24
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
-- ===== Audit trigger for [acc001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc001')
    DROP TRIGGER [dbo].[trg_Audit_acc001];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc001]
ON [dbo].[acc001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [inv_head_id], [nar], [isbrokerage], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [vch_ref], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [inv_head_id], [nar], [isbrokerage], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [vch_ref], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [inv_head_id], [nar], [isbrokerage], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [vch_ref], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [inv_head_id], [nar], [isbrokerage], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [vch_ref], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc001_01')
    DROP TRIGGER [dbo].[trg_Audit_acc001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc001_01]
ON [dbo].[acc001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [Against], [nar], [detl_id], [balance], [Linked], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [Against], [nar], [detl_id], [balance], [Linked], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [Against], [nar], [detl_id], [balance], [Linked], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [Against], [nar], [detl_id], [balance], [Linked], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc001_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc001_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc001_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc001_01_01]
ON [dbo].[acc001_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_bill_type], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_bill_type], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_bill_type], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_bill_type], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc001_01_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc001_01_02')
    DROP TRIGGER [dbo].[trg_Audit_acc001_01_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc001_01_02]
ON [dbo].[acc001_01_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01_02', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [rec_id], [rec_amt], [tcsbase_amt], [tcs_rate], [tcs_amt] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01_02', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [rec_id], [rec_amt], [tcsbase_amt], [tcs_rate], [tcs_amt] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_01_02', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [rec_id], [rec_amt], [tcsbase_amt], [tcs_rate], [tcs_amt] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [rec_id], [rec_amt], [tcsbase_amt], [tcs_rate], [tcs_amt] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc001_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc001_06')
    DROP TRIGGER [dbo].[trg_Audit_acc001_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc001_06]
ON [dbo].[acc001_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_06', 'INSERT', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_06', 'DELETE', CONVERT(nvarchar(200), d.[irnId]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = d.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc001_06', 'UPDATE', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc002')
    DROP TRIGGER [dbo].[trg_Audit_acc002];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc002]
ON [dbo].[acc002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [cheque_no], [acc_code], [linked_amt], [against], [isrtgs], [dd_no], [dd_date], [Payableat], [postDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [cheque_no], [acc_code], [linked_amt], [against], [isrtgs], [dd_no], [dd_date], [Payableat], [postDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [cheque_no], [acc_code], [linked_amt], [against], [isrtgs], [dd_no], [dd_date], [Payableat], [postDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [cheque_no], [acc_code], [linked_amt], [against], [isrtgs], [dd_no], [dd_date], [Payableat], [postDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc002_01')
    DROP TRIGGER [dbo].[trg_Audit_acc002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc002_01]
ON [dbo].[acc002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc002_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc002_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc002_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc002_01_01]
ON [dbo].[acc002_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc002_01_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc002_01_02')
    DROP TRIGGER [dbo].[trg_Audit_acc002_01_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc002_01_02]
ON [dbo].[acc002_01_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_02', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_02', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_02', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc002_01_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc002_01_03')
    DROP TRIGGER [dbo].[trg_Audit_acc002_01_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc002_01_03]
ON [dbo].[acc002_01_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [ITC_Eligible] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [ITC_Eligible] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc002_01_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [ITC_Eligible] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [ITC_Eligible] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc003')
    DROP TRIGGER [dbo].[trg_Audit_acc003];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc003]
ON [dbo].[acc003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [acc_code], [against], [linked_amt], [Nar], [ac_dt], [ref_code], [cheque_no], [cheque_date], [drawn_on], [by_whom], [branch_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isrtgs], [catid], [ref_no], [vch_ref] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [acc_code], [against], [linked_amt], [Nar], [ac_dt], [ref_code], [cheque_no], [cheque_date], [drawn_on], [by_whom], [branch_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isrtgs], [catid], [ref_no], [vch_ref] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [acc_code], [against], [linked_amt], [Nar], [ac_dt], [ref_code], [cheque_no], [cheque_date], [drawn_on], [by_whom], [branch_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isrtgs], [catid], [ref_no], [vch_ref] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [mode], [vch_date], [vch_no], [acc_code], [against], [linked_amt], [Nar], [ac_dt], [ref_code], [cheque_no], [cheque_date], [drawn_on], [by_whom], [branch_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isrtgs], [catid], [ref_no], [vch_ref] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc003_01')
    DROP TRIGGER [dbo].[trg_Audit_acc003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc003_01]
ON [dbo].[acc003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [Balance], [tds_code], [tds_amt], [net_amt], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [interest], [BillNos], [cost_id], [PostDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [Balance], [tds_code], [tds_amt], [net_amt], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [interest], [BillNos], [cost_id], [PostDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [Balance], [tds_code], [tds_amt], [net_amt], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [interest], [BillNos], [cost_id], [PostDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [Balance], [tds_code], [tds_amt], [net_amt], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [interest], [BillNos], [cost_id], [PostDatedId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc003_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc003_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc003_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc003_01_01]
ON [dbo].[acc003_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc003_01_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc003_01_02')
    DROP TRIGGER [dbo].[trg_Audit_acc003_01_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc003_01_02]
ON [dbo].[acc003_01_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01_02', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [LinkedSaleAmt] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01_02', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [LinkedSaleAmt] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc003_01_02', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [LinkedSaleAmt] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [hsn_code], [taxableAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [gstId], [rcm_id], [LinkedSaleAmt] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc004')
    DROP TRIGGER [dbo].[trg_Audit_acc004];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc004]
ON [dbo].[acc004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [Rcm], [vch_ref], [db_note_no], [db_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [Rcm], [vch_ref], [db_note_no], [db_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn_no] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [Rcm], [vch_ref], [db_note_no], [db_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn_no] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [vch_no], [mode], [bill_type], [vch_date], [acc_code], [ref_no], [ref_head_id], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [party_type], [sgstamt], [cgstamt], [igstamt], [Rcm], [vch_ref], [db_note_no], [db_note_date], [bill_no], [bill_date], [reason_issue_note], [gstur], [irn_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc004_01')
    DROP TRIGGER [dbo].[trg_Audit_acc004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc004_01]
ON [dbo].[acc004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc004_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc004_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc004_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc004_01_01]
ON [dbo].[acc004_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc004_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc004_06')
    DROP TRIGGER [dbo].[trg_Audit_acc004_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc004_06]
ON [dbo].[acc004_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_06', 'INSERT', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_06', 'DELETE', CONVERT(nvarchar(200), d.[irnId]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = d.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc004_06', 'UPDATE', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc005] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc005')
    DROP TRIGGER [dbo].[trg_Audit_acc005];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc005]
ON [dbo].[acc005]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [Amount], [ref_no], [ref_head_id], [linked_amt], [acc_type], [against], [ref_detl_id], [Isauto], [cost_id], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [Amount], [ref_no], [ref_head_id], [linked_amt], [acc_type], [against], [ref_detl_id], [Isauto], [cost_id], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [Amount], [ref_no], [ref_head_id], [linked_amt], [acc_type], [against], [ref_detl_id], [Isauto], [cost_id], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [Amount], [ref_no], [ref_head_id], [linked_amt], [acc_type], [against], [ref_detl_id], [Isauto], [cost_id], [memo_head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [vch_ref] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc005_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc005_01')
    DROP TRIGGER [dbo].[trg_Audit_acc005_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc005_01]
ON [dbo].[acc005_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [Against], [nar], [balance], [detl_id], [tds_code], [tds_amt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [Against], [nar], [balance], [detl_id], [tds_code], [tds_amt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [Against], [nar], [balance], [detl_id], [tds_code], [tds_amt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [Against], [nar], [balance], [detl_id], [tds_code], [tds_amt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc005_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc005_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc005_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc005_01_01]
ON [dbo].[acc005_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc005_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc006] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc006')
    DROP TRIGGER [dbo].[trg_Audit_acc006];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc006]
ON [dbo].[acc006]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc006', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [dt], [vch], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [ref_no], [vch_ref] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc006', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [dt], [vch], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [ref_no], [vch_ref] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc006', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [dt], [vch], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [ref_no], [vch_ref] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [dt], [vch], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [ref_no], [vch_ref] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc006_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc006_01')
    DROP TRIGGER [dbo].[trg_Audit_acc006_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc006_01]
ON [dbo].[acc006_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc006_01', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_credit], [acc_debit], [Amount], [nar], [cheque_no], [subid], [ac_Dt1], [ac_Dt2], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc006_01', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_credit], [acc_debit], [Amount], [nar], [cheque_no], [subid], [ac_Dt1], [ac_Dt2], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc006_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_credit], [acc_debit], [Amount], [nar], [cheque_no], [subid], [ac_Dt1], [ac_Dt2], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_credit], [acc_debit], [Amount], [nar], [cheque_no], [subid], [ac_Dt1], [ac_Dt2], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc007')
    DROP TRIGGER [dbo].[trg_Audit_acc007];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc007]
ON [dbo].[acc007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc007', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [RCM], [ref_no], [GSTUR], [ITC_Eligible], [elg] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc007', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [RCM], [ref_no], [GSTUR], [ITC_Eligible], [elg] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc007', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [RCM], [ref_no], [GSTUR], [ITC_Eligible], [elg] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [RCM], [ref_no], [GSTUR], [ITC_Eligible], [elg] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc007_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc007_01')
    DROP TRIGGER [dbo].[trg_Audit_acc007_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc007_01]
ON [dbo].[acc007_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc007_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc007_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc007_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc008')
    DROP TRIGGER [dbo].[trg_Audit_acc008];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc008]
ON [dbo].[acc008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [challan_head_id], [challan_no], [challan_date], [acc_code], [linked_amt], [acc_type], [against], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [challan_head_id], [challan_no], [challan_date], [acc_code], [linked_amt], [acc_type], [against], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [challan_head_id], [challan_no], [challan_date], [acc_code], [linked_amt], [acc_type], [against], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [challan_head_id], [challan_no], [challan_date], [acc_code], [linked_amt], [acc_type], [against], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc008_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc008_01')
    DROP TRIGGER [dbo].[trg_Audit_acc008_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc008_01]
ON [dbo].[acc008_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [nar], [Balance], [detl_id], [ac_dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [nar], [Balance], [detl_id], [ac_dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [nar], [Balance], [detl_id], [ac_dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Amount], [nar], [Balance], [detl_id], [ac_dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc008_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc008_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc008_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc008_01_01]
ON [dbo].[acc008_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc008_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc009')
    DROP TRIGGER [dbo].[trg_Audit_acc009];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc009]
ON [dbo].[acc009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [cheque_no], [Cheque_date], [linked_amt], [against], [acc_Code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [cheque_no], [Cheque_date], [linked_amt], [against], [acc_Code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [cheque_no], [Cheque_date], [linked_amt], [against], [acc_Code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [cheque_no], [Cheque_date], [linked_amt], [against], [acc_Code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc009_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc009_01')
    DROP TRIGGER [dbo].[trg_Audit_acc009_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc009_01]
ON [dbo].[acc009_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [tds_code], [tds_amt], [net_amt], [Balance], [Against], [nar], [detl_id], [bill_type], [ac_Dt], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc009_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc009_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc009_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc009_01_01]
ON [dbo].[acc009_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc009_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc010')
    DROP TRIGGER [dbo].[trg_Audit_acc010];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc010]
ON [dbo].[acc010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [div_id], [vch_no], [vch_date], [against], [linked_amt], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [div_id], [vch_no], [vch_date], [against], [linked_amt], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [div_id], [vch_no], [vch_date], [against], [linked_amt], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [div_id], [vch_no], [vch_date], [against], [linked_amt], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [ref_no] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc010_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc010_01')
    DROP TRIGGER [dbo].[trg_Audit_acc010_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc010_01]
ON [dbo].[acc010_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [net_amt], [Against], [nar], [detl_id], [cost_id], [cheque_no], [cheque_date], [rec_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [net_amt], [Against], [nar], [detl_id], [cost_id], [cheque_no], [cheque_date], [rec_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [net_amt], [Against], [nar], [detl_id], [cost_id], [cheque_no], [cheque_date], [rec_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Debit_amt], [net_amt], [Against], [nar], [detl_id], [cost_id], [cheque_no], [cheque_date], [rec_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc010_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc010_01_01')
    DROP TRIGGER [dbo].[trg_Audit_acc010_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc010_01_01]
ON [dbo].[acc010_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc010_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_head_id], [inv_div_id], [inv_no], [inv_date], [linked_amt], [bill_no], [bill_date], [inv_detl_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchInvdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc011')
    DROP TRIGGER [dbo].[trg_Audit_acc011];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc011]
ON [dbo].[acc011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [ref_no], [GSTUR], [isServ], [isRcm] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [ref_no], [GSTUR], [isServ], [isRcm] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [ref_no], [GSTUR], [isServ], [isRcm] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [div_id], [bill_type], [vch_date], [vch_no], [acc_code], [bill_no], [bill_date], [Taxable], [TaxAmt], [NetAmount], [Nar], [Party_type], [against_form], [form_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [sgstamt], [cgstamt], [igstamt], [ref_no], [GSTUR], [isServ], [isRcm] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc011_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc011_01')
    DROP TRIGGER [dbo].[trg_Audit_acc011_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc011_01]
ON [dbo].[acc011_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [sr_no], [acc_code], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [Against], [nar], [balance], [detl_id], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [hsn] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc011_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc011_06')
    DROP TRIGGER [dbo].[trg_Audit_acc011_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc011_06]
ON [dbo].[acc011_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011_06', 'INSERT', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011_06', 'DELETE', CONVERT(nvarchar(200), d.[irnId]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = d.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc011_06', 'UPDATE', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc012')
    DROP TRIGGER [dbo].[trg_Audit_acc012];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc012]
ON [dbo].[acc012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc012', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_no], [vch_date], [acc_code], [amt_type], [Amount], [nar], [isSwitched], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc012', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_no], [vch_date], [acc_code], [amt_type], [Amount], [nar], [isSwitched], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc012', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_no], [vch_date], [acc_code], [amt_type], [Amount], [nar], [isSwitched], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_no], [vch_date], [acc_code], [amt_type], [Amount], [nar], [isSwitched], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [acc999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_acc999')
    DROP TRIGGER [dbo].[trg_Audit_acc999];
GO
CREATE TRIGGER [dbo].[trg_Audit_acc999]
ON [dbo].[acc999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc999', 'INSERT', CONVERT(nvarchar(200), i.[L_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [vch_ref], [mode], [bill_no], [bill_date], [acc_Code], [ref_code], [Broker_code], [Against_form], [Form_no], [prod_code], [lot_no], [bags], [Weight], [cramt], [dramt], [balance], [Narration], [against], [ref_name], [detl_id], [l_type], [ac_dt], [mill_stat_id], [srno], [grp_code], [crdrNote], [catid] FROM inserted WHERE [L_id] = i.[L_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc999', 'DELETE', CONVERT(nvarchar(200), d.[L_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [vch_ref], [mode], [bill_no], [bill_date], [acc_Code], [ref_code], [Broker_code], [Against_form], [Form_no], [prod_code], [lot_no], [bags], [Weight], [cramt], [dramt], [balance], [Narration], [against], [ref_name], [detl_id], [l_type], [ac_dt], [mill_stat_id], [srno], [grp_code], [crdrNote], [catid] FROM deleted WHERE [L_id] = d.[L_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'acc999', 'UPDATE', CONVERT(nvarchar(200), i.[L_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [vch_ref], [mode], [bill_no], [bill_date], [acc_Code], [ref_code], [Broker_code], [Against_form], [Form_no], [prod_code], [lot_no], [bags], [Weight], [cramt], [dramt], [balance], [Narration], [against], [ref_name], [detl_id], [l_type], [ac_dt], [mill_stat_id], [srno], [grp_code], [crdrNote], [catid] FROM deleted WHERE [L_id] = i.[L_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [vch_ref], [mode], [bill_no], [bill_date], [acc_Code], [ref_code], [Broker_code], [Against_form], [Form_no], [prod_code], [lot_no], [bags], [Weight], [cramt], [dramt], [balance], [Narration], [against], [ref_name], [detl_id], [l_type], [ac_dt], [mill_stat_id], [srno], [grp_code], [crdrNote], [catid] FROM inserted WHERE [L_id] = i.[L_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc001')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc001];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc001]
ON [dbo].[audit_acc001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [inv_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [isbrokerage], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [nar], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [inv_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [isbrokerage], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [nar], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [inv_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [isbrokerage], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [nar], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [inv_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [isbrokerage], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [against], [nar], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc001_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc001_01]
ON [dbo].[audit_acc001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [balance], [Linked], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [balance], [Linked], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [balance], [Linked], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Debit_amt], [balance], [Linked], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc001_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc001_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc001_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc001_01_01]
ON [dbo].[audit_acc001_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_div_id], [inv_no], [inv_bill_type], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_div_id], [inv_no], [inv_bill_type], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc001_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_div_id], [inv_no], [inv_bill_type], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_div_id], [inv_no], [inv_bill_type], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc002')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc002];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc002]
ON [dbo].[audit_acc002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [postDatedId], [mode], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [dd_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [dd_no], [Payableat], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [postDatedId], [mode], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [dd_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [dd_no], [Payableat], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [postDatedId], [mode], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [dd_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [dd_no], [Payableat], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [postDatedId], [mode], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [dd_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [dd_no], [Payableat], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc002_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc002_01]
ON [dbo].[audit_acc002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc002_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc002_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc002_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc002_01_01]
ON [dbo].[audit_acc002_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc002_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc003')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc003]
ON [dbo].[audit_acc003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_code], [mode], [bill_type], [vch_no], [branch_id], [vch_date], [ac_dt], [cheque_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [Nar], [cheque_no], [drawn_on], [by_whom], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_code], [mode], [bill_type], [vch_no], [branch_id], [vch_date], [ac_dt], [cheque_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [Nar], [cheque_no], [drawn_on], [by_whom], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_code], [mode], [bill_type], [vch_no], [branch_id], [vch_date], [ac_dt], [cheque_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [Nar], [cheque_no], [drawn_on], [by_whom], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_code], [mode], [bill_type], [vch_no], [branch_id], [vch_date], [ac_dt], [cheque_date], [ModifiedDt], [isrtgs], [linked_amt], [against], [Nar], [cheque_no], [drawn_on], [by_whom], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc003_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc003_01]
ON [dbo].[audit_acc003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [PostDatedId], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [interest], [Debit_amt], [Balance], [tds_amt], [net_amt], [nar], [BillNos], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [PostDatedId], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [interest], [Debit_amt], [Balance], [tds_amt], [net_amt], [nar], [BillNos], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [PostDatedId], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [interest], [Debit_amt], [Balance], [tds_amt], [net_amt], [nar], [BillNos], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [PostDatedId], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [interest], [Debit_amt], [Balance], [tds_amt], [net_amt], [nar], [BillNos], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc003_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc003_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc003_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc003_01_01]
ON [dbo].[audit_acc003_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc003_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc004')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc004];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc004]
ON [dbo].[audit_acc004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [vch_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [linked_amt], [Against], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc004_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc004_01]
ON [dbo].[audit_acc004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc004_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc004_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc004_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc004_01_01]
ON [dbo].[audit_acc004_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc004_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc005] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc005')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc005];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc005]
ON [dbo].[audit_acc005]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [ref_detl_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [acc_type], [cost_id], [vch_date], [ModifiedDt], [Isauto], [Amount], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [ref_detl_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [acc_type], [cost_id], [vch_date], [ModifiedDt], [Isauto], [Amount], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [ref_detl_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [acc_type], [cost_id], [vch_date], [ModifiedDt], [Isauto], [Amount], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [ref_head_id], [ref_detl_id], [memo_head_id], [bill_type], [vch_no], [ref_no], [acc_type], [cost_id], [vch_date], [ModifiedDt], [Isauto], [Amount], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc005_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc005_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc005_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc005_01]
ON [dbo].[audit_acc005_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [cost_id], [ModifiedDt], [Amount], [balance], [tds_amt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [cost_id], [ModifiedDt], [Amount], [balance], [tds_amt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [cost_id], [ModifiedDt], [Amount], [balance], [tds_amt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [cost_id], [ModifiedDt], [Amount], [balance], [tds_amt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc005_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc005_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc005_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc005_01_01]
ON [dbo].[audit_acc005_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc005_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc006] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc006')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc006];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc006]
ON [dbo].[audit_acc006]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc006', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch], [dt], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc006', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch], [dt], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc006', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch], [dt], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch], [dt], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc006_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc006_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc006_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc006_01]
ON [dbo].[audit_acc006_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc006_01', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_credit], [acc_debit], [subid], [sr_no], [ac_Dt1], [ac_Dt2], [ModifiedDt], [Amount], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc006_01', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_credit], [acc_debit], [subid], [sr_no], [ac_Dt1], [ac_Dt2], [ModifiedDt], [Amount], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc006_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_credit], [acc_debit], [subid], [sr_no], [ac_Dt1], [ac_Dt2], [ModifiedDt], [Amount], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_credit], [acc_debit], [subid], [sr_no], [ac_Dt1], [ac_Dt2], [ModifiedDt], [Amount], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc007')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc007];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc007]
ON [dbo].[audit_acc007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc007', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc007', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc007', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc007_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc007_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc007_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc007_01]
ON [dbo].[audit_acc007_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc007_01', 'INSERT', CONVERT(nvarchar(200), i.[nar]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM inserted WHERE [nar] = i.[nar] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc007_01', 'DELETE', CONVERT(nvarchar(200), d.[nar]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM deleted WHERE [nar] = d.[nar] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc007_01', 'UPDATE', CONVERT(nvarchar(200), i.[nar]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM deleted WHERE [nar] = i.[nar] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM inserted WHERE [nar] = i.[nar] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc008')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc008];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc008]
ON [dbo].[audit_acc008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [challan_head_id], [acc_code], [bill_type], [vch_no], [challan_no], [acc_type], [vch_date], [challan_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [challan_head_id], [acc_code], [bill_type], [vch_no], [challan_no], [acc_type], [vch_date], [challan_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [challan_head_id], [acc_code], [bill_type], [vch_no], [challan_no], [acc_type], [vch_date], [challan_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [challan_head_id], [acc_code], [bill_type], [vch_no], [challan_no], [acc_type], [vch_date], [challan_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc008_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc008_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc008_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc008_01]
ON [dbo].[audit_acc008_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [sr_no], [cost_id], [ac_dt], [ModifiedDt], [Amount], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [sr_no], [cost_id], [ac_dt], [ModifiedDt], [Amount], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [sr_no], [cost_id], [ac_dt], [ModifiedDt], [Amount], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [sr_no], [cost_id], [ac_dt], [ModifiedDt], [Amount], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc008_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc008_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc008_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc008_01_01]
ON [dbo].[audit_acc008_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc008_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc009')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc009];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc009]
ON [dbo].[audit_acc009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_Code], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [Cheque_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_Code], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [Cheque_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_Code], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [Cheque_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_Code], [div_id], [bill_type], [vch_no], [cheque_no], [vch_date], [Cheque_date], [ModifiedDt], [linked_amt], [against], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc009_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc009_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc009_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc009_01]
ON [dbo].[audit_acc009_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [Against], [sr_no], [tds_code], [bill_type], [cost_id], [ac_Dt], [ModifiedDt], [Debit_amt], [tds_amt], [net_amt], [Balance], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc009_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc009_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc009_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc009_01_01]
ON [dbo].[audit_acc009_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc009_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc010')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc010];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc010]
ON [dbo].[audit_acc010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [linked_amt], [against], [Nar], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [linked_amt], [against], [Nar], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [linked_amt], [against], [Nar], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [linked_amt], [against], [Nar], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc010_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc010_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc010_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc010_01]
ON [dbo].[audit_acc010_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [rec_detl_id], [Against], [sr_no], [cost_id], [cheque_date], [ModifiedDt], [Debit_amt], [net_amt], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [rec_detl_id], [Against], [sr_no], [cost_id], [cheque_date], [ModifiedDt], [Debit_amt], [net_amt], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [rec_detl_id], [Against], [sr_no], [cost_id], [cheque_date], [ModifiedDt], [Debit_amt], [net_amt], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [detl_id], [rec_detl_id], [Against], [sr_no], [cost_id], [cheque_date], [ModifiedDt], [Debit_amt], [net_amt], [nar], [cheque_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc010_01_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc010_01_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc010_01_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc010_01_01]
ON [dbo].[audit_acc010_01_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010_01_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010_01_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc010_01_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [inv_head_id], [inv_detl_id], [sr_no], [inv_vch_type], [inv_bill_type], [inv_div_id], [inv_no], [inv_date], [bill_date], [ModifiedDt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc011')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc011];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc011]
ON [dbo].[audit_acc011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc011', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc011', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc011', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [acc_code], [bill_type], [vch_no], [Party_type], [against_form], [vch_date], [bill_date], [ModifiedDt], [Taxable], [TaxAmt], [NetAmount], [bill_no], [Nar], [form_no], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc011_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc011_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc011_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc011_01]
ON [dbo].[audit_acc011_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc011_01', 'INSERT', CONVERT(nvarchar(200), i.[nar]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM inserted WHERE [nar] = i.[nar] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc011_01', 'DELETE', CONVERT(nvarchar(200), d.[nar]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM deleted WHERE [nar] = d.[nar] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc011_01', 'UPDATE', CONVERT(nvarchar(200), i.[nar]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM deleted WHERE [nar] = i.[nar] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [nar], [Head_id], [acc_code], [detl_id], [Against], [sr_no], [cost_id], [ModifiedDt], [Taxable_amt], [vat], [Totalvat], [Credit_amt], [balance], [ModifiedUser], [ActionStatus] FROM inserted WHERE [nar] = i.[nar] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc012')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc012];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc012]
ON [dbo].[audit_acc012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc012', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [amt_type], [div_id], [vch_no], [vch_date], [ModifiedDt], [isSwitched], [Amount], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc012', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [amt_type], [div_id], [vch_no], [vch_date], [ModifiedDt], [isSwitched], [Amount], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc012', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [amt_type], [div_id], [vch_no], [vch_date], [ModifiedDt], [isSwitched], [Amount], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [amt_type], [div_id], [vch_no], [vch_date], [ModifiedDt], [isSwitched], [Amount], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_acc999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_acc999')
    DROP TRIGGER [dbo].[trg_Audit_audit_acc999];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_acc999]
ON [dbo].[audit_acc999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc999', 'INSERT', CONVERT(nvarchar(200), i.[L_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [acc_Code], [ref_code], [Broker_code], [detl_id], [mode], [l_type], [div_id], [bill_type], [vch_type], [vch_no], [Against_form], [prod_code], [bags], [mill_stat_id], [srno], [grp_code], [vch_date], [bill_date], [ac_dt], [cramt], [dramt], [balance], [Weight], [vch_ref], [bill_no], [Form_no], [lot_no], [Narration], [against], [ref_name], [ActionStatus] FROM inserted WHERE [L_id] = i.[L_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc999', 'DELETE', CONVERT(nvarchar(200), d.[L_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [acc_Code], [ref_code], [Broker_code], [detl_id], [mode], [l_type], [div_id], [bill_type], [vch_type], [vch_no], [Against_form], [prod_code], [bags], [mill_stat_id], [srno], [grp_code], [vch_date], [bill_date], [ac_dt], [cramt], [dramt], [balance], [Weight], [vch_ref], [bill_no], [Form_no], [lot_no], [Narration], [against], [ref_name], [ActionStatus] FROM deleted WHERE [L_id] = d.[L_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_acc999', 'UPDATE', CONVERT(nvarchar(200), i.[L_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [acc_Code], [ref_code], [Broker_code], [detl_id], [mode], [l_type], [div_id], [bill_type], [vch_type], [vch_no], [Against_form], [prod_code], [bags], [mill_stat_id], [srno], [grp_code], [vch_date], [bill_date], [ac_dt], [cramt], [dramt], [balance], [Weight], [vch_ref], [bill_no], [Form_no], [lot_no], [Narration], [against], [ref_name], [ActionStatus] FROM deleted WHERE [L_id] = i.[L_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [L_id], [vch_id], [acc_Code], [ref_code], [Broker_code], [detl_id], [mode], [l_type], [div_id], [bill_type], [vch_type], [vch_no], [Against_form], [prod_code], [bags], [mill_stat_id], [srno], [grp_code], [vch_date], [bill_date], [ac_dt], [cramt], [dramt], [balance], [Weight], [vch_ref], [bill_no], [Form_no], [lot_no], [Narration], [against], [ref_name], [ActionStatus] FROM inserted WHERE [L_id] = i.[L_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_CustomPaperSettings] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_CustomPaperSettings')
    DROP TRIGGER [dbo].[trg_Audit_audit_CustomPaperSettings];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_CustomPaperSettings]
ON [dbo].[audit_CustomPaperSettings]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_CustomPaperSettings', 'INSERT', CONVERT(nvarchar(200), i.[Report_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Report_id], [width], [Height], [Copies], [PaperOrientation], [ModifiedDt], [ShowDialog], [Report_Caption], [DefaultPrinterName], [Report], [PaperName], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Report_id] = i.[Report_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_CustomPaperSettings', 'DELETE', CONVERT(nvarchar(200), d.[Report_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Report_id], [width], [Height], [Copies], [PaperOrientation], [ModifiedDt], [ShowDialog], [Report_Caption], [DefaultPrinterName], [Report], [PaperName], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Report_id] = d.[Report_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_CustomPaperSettings', 'UPDATE', CONVERT(nvarchar(200), i.[Report_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Report_id], [width], [Height], [Copies], [PaperOrientation], [ModifiedDt], [ShowDialog], [Report_Caption], [DefaultPrinterName], [Report], [PaperName], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Report_id] = i.[Report_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Report_id], [width], [Height], [Copies], [PaperOrientation], [ModifiedDt], [ShowDialog], [Report_Caption], [DefaultPrinterName], [Report], [PaperName], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Report_id] = i.[Report_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_gwn003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_gwn003')
    DROP TRIGGER [dbo].[trg_Audit_audit_gwn003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_gwn003]
ON [dbo].[audit_gwn003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_gwn003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [firm_id], [bill_type], [mode], [grp_code], [vch_type], [div_id], [gwn_code], [disp_date], [vch_Date], [vch_no], [transport], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_gwn003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [firm_id], [bill_type], [mode], [grp_code], [vch_type], [div_id], [gwn_code], [disp_date], [vch_Date], [vch_no], [transport], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_gwn003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [firm_id], [bill_type], [mode], [grp_code], [vch_type], [div_id], [gwn_code], [disp_date], [vch_Date], [vch_no], [transport], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [firm_id], [bill_type], [mode], [grp_code], [vch_type], [div_id], [gwn_code], [disp_date], [vch_Date], [vch_no], [transport], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_gwn003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_gwn003_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_gwn003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_gwn003_01]
ON [dbo].[audit_gwn003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_gwn003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [detl_id], [sr_no], [prod_code], [Cases], [cftl], [disp_date], [exp_date], [mfd_date], [Qty], [batch_no], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_gwn003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [detl_id], [sr_no], [prod_code], [Cases], [cftl], [disp_date], [exp_date], [mfd_date], [Qty], [batch_no], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_gwn003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [detl_id], [sr_no], [prod_code], [Cases], [cftl], [disp_date], [exp_date], [mfd_date], [Qty], [batch_no], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [detl_id], [sr_no], [prod_code], [Cases], [cftl], [disp_date], [exp_date], [mfd_date], [Qty], [batch_no], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Inv001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Inv001')
    DROP TRIGGER [dbo].[trg_Audit_audit_Inv001];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Inv001]
ON [dbo].[audit_Inv001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Inv001', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Inv001', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Inv001', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv001_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv001_01]
ON [dbo].[audit_inv001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv001_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv001_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv001_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv001_02]
ON [dbo].[audit_inv001_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv001_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv001_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv001_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv001_03]
ON [dbo].[audit_inv001_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv001_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv002')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv002];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv002]
ON [dbo].[audit_inv002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv002_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv002_01]
ON [dbo].[audit_inv002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [Rate], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [Rate], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [Rate], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [Rate], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv002_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv002_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv002_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv002_02]
ON [dbo].[audit_inv002_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv002_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv002_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv002_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv002_03]
ON [dbo].[audit_inv002_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv002_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv003')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv003]
ON [dbo].[audit_inv003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [to_gwn_code], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [to_gwn_code], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [to_gwn_code], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [to_gwn_code], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv003_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv003_01]
ON [dbo].[audit_inv003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv003_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv003_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv003_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv003_02]
ON [dbo].[audit_inv003_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv003_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv003_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv003_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv003_03]
ON [dbo].[audit_inv003_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv003_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004]
ON [dbo].[audit_inv004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_no], [vch_date], [ModifiedDt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004_01]
ON [dbo].[audit_inv004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004_02]
ON [dbo].[audit_inv004_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004_03]
ON [dbo].[audit_inv004_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004_04')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004_04]
ON [dbo].[audit_inv004_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_04', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [rate], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_04', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [rate], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [rate], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [case_Qty], [cftl], [sr_no], [userDt], [ModifiedDt], [Accepted], [mrp], [rate], [prod_qty], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004_05] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004_05')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004_05];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004_05]
ON [dbo].[audit_inv004_05]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_05', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_05', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_05', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv004_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv004_06')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv004_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv004_06]
ON [dbo].[audit_inv004_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_06', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_06', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv004_06', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_inv100] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_inv100')
    DROP TRIGGER [dbo].[trg_Audit_audit_inv100];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_inv100]
ON [dbo].[audit_inv100]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv100', 'INSERT', CONVERT(nvarchar(200), i.[firm_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [exp_date], [mfd_date], [ModifiedDt], [Qty], [LinkedQty], [Mrp], [ID], [batch_no], [ModifiedUser], [cftl], [ActionStatus] FROM inserted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv100', 'DELETE', CONVERT(nvarchar(200), d.[firm_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [exp_date], [mfd_date], [ModifiedDt], [Qty], [LinkedQty], [Mrp], [ID], [batch_no], [ModifiedUser], [cftl], [ActionStatus] FROM deleted WHERE [firm_id] = d.[firm_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_inv100', 'UPDATE', CONVERT(nvarchar(200), i.[firm_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [exp_date], [mfd_date], [ModifiedDt], [Qty], [LinkedQty], [Mrp], [ID], [batch_no], [ModifiedUser], [cftl], [ActionStatus] FROM deleted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [exp_date], [mfd_date], [ModifiedDt], [Qty], [LinkedQty], [Mrp], [ID], [batch_no], [ModifiedUser], [cftl], [ActionStatus] FROM inserted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_misc025] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_misc025')
    DROP TRIGGER [dbo].[trg_Audit_audit_misc025];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_misc025]
ON [dbo].[audit_misc025]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc025', 'INSERT', CONVERT(nvarchar(200), i.[class_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [class_id], [ModifiedDt], [class_Name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [class_id] = i.[class_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc025', 'DELETE', CONVERT(nvarchar(200), d.[class_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [class_id], [ModifiedDt], [class_Name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [class_id] = d.[class_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc025', 'UPDATE', CONVERT(nvarchar(200), i.[class_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [class_id], [ModifiedDt], [class_Name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [class_id] = i.[class_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [class_id], [ModifiedDt], [class_Name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [class_id] = i.[class_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Misc026] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Misc026')
    DROP TRIGGER [dbo].[trg_Audit_audit_Misc026];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Misc026]
ON [dbo].[audit_Misc026]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc026', 'INSERT', CONVERT(nvarchar(200), i.[POB_ID]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [POB_ID], [ModifiedDt], [POB_NAME], [ModifiedUser], [ActionStatus] FROM inserted WHERE [POB_ID] = i.[POB_ID] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc026', 'DELETE', CONVERT(nvarchar(200), d.[POB_ID]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [POB_ID], [ModifiedDt], [POB_NAME], [ModifiedUser], [ActionStatus] FROM deleted WHERE [POB_ID] = d.[POB_ID] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc026', 'UPDATE', CONVERT(nvarchar(200), i.[POB_ID]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [POB_ID], [ModifiedDt], [POB_NAME], [ModifiedUser], [ActionStatus] FROM deleted WHERE [POB_ID] = i.[POB_ID] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [POB_ID], [ModifiedDt], [POB_NAME], [ModifiedUser], [ActionStatus] FROM inserted WHERE [POB_ID] = i.[POB_ID] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Misc027] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Misc027')
    DROP TRIGGER [dbo].[trg_Audit_audit_Misc027];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Misc027]
ON [dbo].[audit_Misc027]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc027', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [tds_id], [ModifiedDt], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [tds_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc027', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [tds_id], [ModifiedDt], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [tds_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc027', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [tds_id], [ModifiedDt], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [tds_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [tds_id], [ModifiedDt], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [tds_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_misc028] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_misc028')
    DROP TRIGGER [dbo].[trg_Audit_audit_misc028];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_misc028]
ON [dbo].[audit_misc028]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc028', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [head_id], [firm_id], [ch_no], [ModifiedDt], [tag], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc028', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [head_id], [firm_id], [ch_no], [ModifiedDt], [tag], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc028', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [head_id], [firm_id], [ch_no], [ModifiedDt], [tag], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [head_id], [firm_id], [ch_no], [ModifiedDt], [tag], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_misc029] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_misc029')
    DROP TRIGGER [dbo].[trg_Audit_audit_misc029];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_misc029]
ON [dbo].[audit_misc029]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc029', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [edu_code], [sEdu_code], [stax_id], [eff_date], [ModifiedDt], [stax_rate], [stax_edu], [stax_hsedu], [stax_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc029', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [edu_code], [sEdu_code], [stax_id], [eff_date], [ModifiedDt], [stax_rate], [stax_edu], [stax_hsedu], [stax_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc029', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [edu_code], [sEdu_code], [stax_id], [eff_date], [ModifiedDt], [stax_rate], [stax_edu], [stax_hsedu], [stax_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [edu_code], [sEdu_code], [stax_id], [eff_date], [ModifiedDt], [stax_rate], [stax_edu], [stax_hsedu], [stax_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_misc030] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_misc030')
    DROP TRIGGER [dbo].[trg_Audit_audit_misc030];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_misc030]
ON [dbo].[audit_misc030]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc030', 'INSERT', CONVERT(nvarchar(200), i.[Acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Acc_code], [Id], [Group_id], [ModifiedDt], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Acc_code] = i.[Acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc030', 'DELETE', CONVERT(nvarchar(200), d.[Acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Acc_code], [Id], [Group_id], [ModifiedDt], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Acc_code] = d.[Acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_misc030', 'UPDATE', CONVERT(nvarchar(200), i.[Acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Acc_code], [Id], [Group_id], [ModifiedDt], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Acc_code] = i.[Acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Acc_code], [Id], [Group_id], [ModifiedDt], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Acc_code] = i.[Acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Misc100] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Misc100')
    DROP TRIGGER [dbo].[trg_Audit_audit_Misc100];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Misc100]
ON [dbo].[audit_Misc100]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc100', 'INSERT', CONVERT(nvarchar(200), i.[ModifiedDt]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [Product_key], [Serial_no], [Lic_Key], [ModifiedUser], [ActionStatus] FROM inserted WHERE [ModifiedDt] = i.[ModifiedDt] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc100', 'DELETE', CONVERT(nvarchar(200), d.[ModifiedDt]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [Product_key], [Serial_no], [Lic_Key], [ModifiedUser], [ActionStatus] FROM deleted WHERE [ModifiedDt] = d.[ModifiedDt] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Misc100', 'UPDATE', CONVERT(nvarchar(200), i.[ModifiedDt]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [Product_key], [Serial_no], [Lic_Key], [ModifiedUser], [ActionStatus] FROM deleted WHERE [ModifiedDt] = i.[ModifiedDt] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [Product_key], [Serial_no], [Lic_Key], [ModifiedUser], [ActionStatus] FROM inserted WHERE [ModifiedDt] = i.[ModifiedDt] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt007')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt007];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt007]
ON [dbo].[audit_Mrkt007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt007', 'INSERT', CONVERT(nvarchar(200), i.[div_off_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_off_code], [ModifiedDt], [div_off_name], [mob_no], [div_off_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [div_off_code] = i.[div_off_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt007', 'DELETE', CONVERT(nvarchar(200), d.[div_off_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_off_code], [ModifiedDt], [div_off_name], [mob_no], [div_off_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [div_off_code] = d.[div_off_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt007', 'UPDATE', CONVERT(nvarchar(200), i.[div_off_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_off_code], [ModifiedDt], [div_off_name], [mob_no], [div_off_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [div_off_code] = i.[div_off_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_off_code], [ModifiedDt], [div_off_name], [mob_no], [div_off_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [div_off_code] = i.[div_off_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt008')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt008];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt008]
ON [dbo].[audit_Mrkt008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt008', 'INSERT', CONVERT(nvarchar(200), i.[sales_man_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sales_man_code], [div_code], [ModifiedDt], [sales_man_name], [mob_no], [sales_man_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [sales_man_code] = i.[sales_man_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt008', 'DELETE', CONVERT(nvarchar(200), d.[sales_man_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [sales_man_code], [div_code], [ModifiedDt], [sales_man_name], [mob_no], [sales_man_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [sales_man_code] = d.[sales_man_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt008', 'UPDATE', CONVERT(nvarchar(200), i.[sales_man_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sales_man_code], [div_code], [ModifiedDt], [sales_man_name], [mob_no], [sales_man_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [sales_man_code] = i.[sales_man_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [sales_man_code], [div_code], [ModifiedDt], [sales_man_name], [mob_no], [sales_man_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [sales_man_code] = i.[sales_man_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt009')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt009];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt009]
ON [dbo].[audit_Mrkt009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt009', 'INSERT', CONVERT(nvarchar(200), i.[area_off_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [area_off_code], [sales_code], [ModifiedDt], [area_off_name], [mob_no], [area_off_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [area_off_code] = i.[area_off_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt009', 'DELETE', CONVERT(nvarchar(200), d.[area_off_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [area_off_code], [sales_code], [ModifiedDt], [area_off_name], [mob_no], [area_off_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [area_off_code] = d.[area_off_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt009', 'UPDATE', CONVERT(nvarchar(200), i.[area_off_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [area_off_code], [sales_code], [ModifiedDt], [area_off_name], [mob_no], [area_off_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [area_off_code] = i.[area_off_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [area_off_code], [sales_code], [ModifiedDt], [area_off_name], [mob_no], [area_off_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [area_off_code] = i.[area_off_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt010')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt010];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt010]
ON [dbo].[audit_Mrkt010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt010', 'INSERT', CONVERT(nvarchar(200), i.[soff_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [soff_code], [area_code], [ModifiedDt], [soff_name], [mob_no], [soff_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [soff_code] = i.[soff_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt010', 'DELETE', CONVERT(nvarchar(200), d.[soff_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [soff_code], [area_code], [ModifiedDt], [soff_name], [mob_no], [soff_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [soff_code] = d.[soff_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt010', 'UPDATE', CONVERT(nvarchar(200), i.[soff_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [soff_code], [area_code], [ModifiedDt], [soff_name], [mob_no], [soff_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [soff_code] = i.[soff_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [soff_code], [area_code], [ModifiedDt], [soff_name], [mob_no], [soff_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [soff_code] = i.[soff_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt011')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt011];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt011]
ON [dbo].[audit_Mrkt011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt011', 'INSERT', CONVERT(nvarchar(200), i.[field_off_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [field_off_code], [soff_code], [ModifiedDt], [field_off_name], [mob_no], [field_off_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [field_off_code] = i.[field_off_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt011', 'DELETE', CONVERT(nvarchar(200), d.[field_off_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [field_off_code], [soff_code], [ModifiedDt], [field_off_name], [mob_no], [field_off_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [field_off_code] = d.[field_off_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt011', 'UPDATE', CONVERT(nvarchar(200), i.[field_off_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [field_off_code], [soff_code], [ModifiedDt], [field_off_name], [mob_no], [field_off_address], [ModifiedUser], [ActionStatus] FROM deleted WHERE [field_off_code] = i.[field_off_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [field_off_code], [soff_code], [ModifiedDt], [field_off_name], [mob_no], [field_off_address], [ModifiedUser], [ActionStatus] FROM inserted WHERE [field_off_code] = i.[field_off_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt012')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt012];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt012]
ON [dbo].[audit_Mrkt012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt012', 'INSERT', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [area_off_code], [gwn_code], [ModifiedDt], [rout_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt012', 'DELETE', CONVERT(nvarchar(200), d.[rout_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [rout_id], [area_off_code], [gwn_code], [ModifiedDt], [rout_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [rout_id] = d.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt012', 'UPDATE', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [area_off_code], [gwn_code], [ModifiedDt], [rout_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [rout_id], [area_off_code], [gwn_code], [ModifiedDt], [rout_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Mrkt012_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Mrkt012_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_Mrkt012_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Mrkt012_01]
ON [dbo].[audit_Mrkt012_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt012_01', 'INSERT', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt012_01', 'DELETE', CONVERT(nvarchar(200), d.[rout_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [rout_id] = d.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Mrkt012_01', 'UPDATE', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst002')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst002];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst002]
ON [dbo].[audit_mst002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst002', 'INSERT', CONVERT(nvarchar(200), i.[grp_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [Sr_no], [ModifiedDt], [grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst002', 'DELETE', CONVERT(nvarchar(200), d.[grp_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [Sr_no], [ModifiedDt], [grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [grp_code] = d.[grp_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst002', 'UPDATE', CONVERT(nvarchar(200), i.[grp_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [Sr_no], [ModifiedDt], [grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [Sr_no], [ModifiedDt], [grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst003')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst003]
ON [dbo].[audit_mst003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst003', 'INSERT', CONVERT(nvarchar(200), i.[sg_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sr_no], [ModifiedDt], [show], [sg_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [sg_code] = i.[sg_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst003', 'DELETE', CONVERT(nvarchar(200), d.[sg_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sr_no], [ModifiedDt], [show], [sg_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [sg_code] = d.[sg_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst003', 'UPDATE', CONVERT(nvarchar(200), i.[sg_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sr_no], [ModifiedDt], [show], [sg_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [sg_code] = i.[sg_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sr_no], [ModifiedDt], [show], [sg_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [sg_code] = i.[sg_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst007')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst007];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst007]
ON [dbo].[audit_mst007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst007', 'INSERT', CONVERT(nvarchar(200), i.[mill_type_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_type_code], [bill_copies], [price_id], [gwn_code], [ModifiedDt], [issubcidy], [bill_alias], [mill_type_name], [bill_file], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_type_code] = i.[mill_type_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst007', 'DELETE', CONVERT(nvarchar(200), d.[mill_type_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_type_code], [bill_copies], [price_id], [gwn_code], [ModifiedDt], [issubcidy], [bill_alias], [mill_type_name], [bill_file], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_type_code] = d.[mill_type_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst007', 'UPDATE', CONVERT(nvarchar(200), i.[mill_type_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_type_code], [bill_copies], [price_id], [gwn_code], [ModifiedDt], [issubcidy], [bill_alias], [mill_type_name], [bill_file], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_type_code] = i.[mill_type_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_type_code], [bill_copies], [price_id], [gwn_code], [ModifiedDt], [issubcidy], [bill_alias], [mill_type_name], [bill_file], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_type_code] = i.[mill_type_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst008')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst008];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst008]
ON [dbo].[audit_mst008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008', 'INSERT', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [mill_grp_code], [ModifiedDt], [is_brok], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008', 'DELETE', CONVERT(nvarchar(200), d.[mill_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [mill_grp_code], [ModifiedDt], [is_brok], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_code] = d.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008', 'UPDATE', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [mill_grp_code], [ModifiedDt], [is_brok], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [mill_grp_code], [ModifiedDt], [is_brok], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst008_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst008_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst008_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst008_01]
ON [dbo].[audit_mst008_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008_01', 'INSERT', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [subid], [from_dt], [ModifiedDt], [com_rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008_01', 'DELETE', CONVERT(nvarchar(200), d.[mill_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [subid], [from_dt], [ModifiedDt], [com_rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_code] = d.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008_01', 'UPDATE', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [subid], [from_dt], [ModifiedDt], [com_rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [subid], [from_dt], [ModifiedDt], [com_rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst008_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst008_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst008_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst008_02]
ON [dbo].[audit_mst008_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008_02', 'INSERT', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [accode], [firm_id], [brokerage_on], [rate_on], [subid], [broker_dt], [ModifiedDt], [broker_rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008_02', 'DELETE', CONVERT(nvarchar(200), d.[mill_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_code], [accode], [firm_id], [brokerage_on], [rate_on], [subid], [broker_dt], [ModifiedDt], [broker_rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_code] = d.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst008_02', 'UPDATE', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [accode], [firm_id], [brokerage_on], [rate_on], [subid], [broker_dt], [ModifiedDt], [broker_rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_code], [accode], [firm_id], [brokerage_on], [rate_on], [subid], [broker_dt], [ModifiedDt], [broker_rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst009')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst009];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst009]
ON [dbo].[audit_mst009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst009', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [yarn_type_code], [grp_code], [ModifiedDt], [stax], [os_tax], [yarn_type_name], [tech_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst009', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [yarn_type_code], [grp_code], [ModifiedDt], [stax], [os_tax], [yarn_type_name], [tech_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst009', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [yarn_type_code], [grp_code], [ModifiedDt], [stax], [os_tax], [yarn_type_name], [tech_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [yarn_type_code], [grp_code], [ModifiedDt], [stax], [os_tax], [yarn_type_name], [tech_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst009_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst009_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst009_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst009_01]
ON [dbo].[audit_mst009_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst009_01', 'INSERT', CONVERT(nvarchar(200), i.[yarn_type_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [eff_date], [ModifiedDt], [stax], [os_tax], [ModifiedUser], [Sch_Name], [Sch_Id], [ActionStatus] FROM inserted WHERE [yarn_type_code] = i.[yarn_type_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst009_01', 'DELETE', CONVERT(nvarchar(200), d.[yarn_type_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [eff_date], [ModifiedDt], [stax], [os_tax], [ModifiedUser], [Sch_Name], [Sch_Id], [ActionStatus] FROM deleted WHERE [yarn_type_code] = d.[yarn_type_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst009_01', 'UPDATE', CONVERT(nvarchar(200), i.[yarn_type_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [eff_date], [ModifiedDt], [stax], [os_tax], [ModifiedUser], [Sch_Name], [Sch_Id], [ActionStatus] FROM deleted WHERE [yarn_type_code] = i.[yarn_type_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [eff_date], [ModifiedDt], [stax], [os_tax], [ModifiedUser], [Sch_Name], [Sch_Id], [ActionStatus] FROM inserted WHERE [yarn_type_code] = i.[yarn_type_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst010')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst010];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst010]
ON [dbo].[audit_mst010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst010', 'INSERT', CONVERT(nvarchar(200), i.[prod_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [prod_code], [yarn_type_id], [unit_id_pack], [Case_qty], [unit_id_stock], [Order_on], [Order_Qty], [Min_res_Qty], [ModifiedDt], [pack], [stock_pack], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [mfms_id], [mfgr], [ModifiedUser], [prod_alias], [ActionStatus] FROM inserted WHERE [prod_code] = i.[prod_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst010', 'DELETE', CONVERT(nvarchar(200), d.[prod_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [prod_code], [yarn_type_id], [unit_id_pack], [Case_qty], [unit_id_stock], [Order_on], [Order_Qty], [Min_res_Qty], [ModifiedDt], [pack], [stock_pack], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [mfms_id], [mfgr], [ModifiedUser], [prod_alias], [ActionStatus] FROM deleted WHERE [prod_code] = d.[prod_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst010', 'UPDATE', CONVERT(nvarchar(200), i.[prod_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [prod_code], [yarn_type_id], [unit_id_pack], [Case_qty], [unit_id_stock], [Order_on], [Order_Qty], [Min_res_Qty], [ModifiedDt], [pack], [stock_pack], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [mfms_id], [mfgr], [ModifiedUser], [prod_alias], [ActionStatus] FROM deleted WHERE [prod_code] = i.[prod_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [prod_code], [yarn_type_id], [unit_id_pack], [Case_qty], [unit_id_stock], [Order_on], [Order_Qty], [Min_res_Qty], [ModifiedDt], [pack], [stock_pack], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [mfms_id], [mfgr], [ModifiedUser], [prod_alias], [ActionStatus] FROM inserted WHERE [prod_code] = i.[prod_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst010_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst010_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst010_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst010_01]
ON [dbo].[audit_mst010_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst010_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [prod_code], [gwn_code], [CFTL], [case_qty], [mfd_date], [exp_date], [ModifiedDt], [Qty], [Rate], [Amount], [mrp], [sale_qty], [batch_no], [ModifiedUser], [Div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst010_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [prod_code], [gwn_code], [CFTL], [case_qty], [mfd_date], [exp_date], [ModifiedDt], [Qty], [Rate], [Amount], [mrp], [sale_qty], [batch_no], [ModifiedUser], [Div_id], [ActionStatus] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst010_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [prod_code], [gwn_code], [CFTL], [case_qty], [mfd_date], [exp_date], [ModifiedDt], [Qty], [Rate], [Amount], [mrp], [sale_qty], [batch_no], [ModifiedUser], [Div_id], [ActionStatus] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [bill_type], [prod_code], [gwn_code], [CFTL], [case_qty], [mfd_date], [exp_date], [ModifiedDt], [Qty], [Rate], [Amount], [mrp], [sale_qty], [batch_no], [ModifiedUser], [Div_id], [ActionStatus] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011]
ON [dbo].[audit_mst011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [city_code], [sg_code], [credit_limit_days], [Party_Type], [ModifiedDt], [active_in_due], [is_own_firm], [is_credit_limit], [BillWise_Pay], [BillWise_Rec], [active_in_brokbill], [frt_per_case], [credit_limit], [w_mfms_id], [r_mfms_id], [Acc_name], [division], [comm_rate], [ModifiedUser], [acc_alias], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [city_code], [sg_code], [credit_limit_days], [Party_Type], [ModifiedDt], [active_in_due], [is_own_firm], [is_credit_limit], [BillWise_Pay], [BillWise_Rec], [active_in_brokbill], [frt_per_case], [credit_limit], [w_mfms_id], [r_mfms_id], [Acc_name], [division], [comm_rate], [ModifiedUser], [acc_alias], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [city_code], [sg_code], [credit_limit_days], [Party_Type], [ModifiedDt], [active_in_due], [is_own_firm], [is_credit_limit], [BillWise_Pay], [BillWise_Rec], [active_in_brokbill], [frt_per_case], [credit_limit], [w_mfms_id], [r_mfms_id], [Acc_name], [division], [comm_rate], [ModifiedUser], [acc_alias], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [city_code], [sg_code], [credit_limit_days], [Party_Type], [ModifiedDt], [active_in_due], [is_own_firm], [is_credit_limit], [BillWise_Pay], [BillWise_Rec], [active_in_brokbill], [frt_per_case], [credit_limit], [w_mfms_id], [r_mfms_id], [Acc_name], [division], [comm_rate], [ModifiedUser], [acc_alias], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_01]
ON [dbo].[audit_mst011_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_01', 'INSERT', CONVERT(nvarchar(200), i.[acc_address]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_address], [acc_address2], [acc_code], [acc_city_code], [acc_city_code2], [ModifiedDt], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [pest_lic_no], [ModifiedUser], [import_lic_no], [stax_lic_no], [range], [division], [fert_lic_no], [seeds_lic_no], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [ActionStatus] FROM inserted WHERE [acc_address] = i.[acc_address] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_01', 'DELETE', CONVERT(nvarchar(200), d.[acc_address]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_address], [acc_address2], [acc_code], [acc_city_code], [acc_city_code2], [ModifiedDt], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [pest_lic_no], [ModifiedUser], [import_lic_no], [stax_lic_no], [range], [division], [fert_lic_no], [seeds_lic_no], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [ActionStatus] FROM deleted WHERE [acc_address] = d.[acc_address] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_01', 'UPDATE', CONVERT(nvarchar(200), i.[acc_address]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_address], [acc_address2], [acc_code], [acc_city_code], [acc_city_code2], [ModifiedDt], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [pest_lic_no], [ModifiedUser], [import_lic_no], [stax_lic_no], [range], [division], [fert_lic_no], [seeds_lic_no], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [ActionStatus] FROM deleted WHERE [acc_address] = i.[acc_address] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_address], [acc_address2], [acc_code], [acc_city_code], [acc_city_code2], [ModifiedDt], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [pest_lic_no], [ModifiedUser], [import_lic_no], [stax_lic_no], [range], [division], [fert_lic_no], [seeds_lic_no], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [ActionStatus] FROM inserted WHERE [acc_address] = i.[acc_address] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_02]
ON [dbo].[audit_mst011_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_02', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [ID], [div_id], [ModifiedDt], [CLAMT], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_02', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [ID], [div_id], [ModifiedDt], [CLAMT], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_02', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [ID], [div_id], [ModifiedDt], [CLAMT], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [ID], [div_id], [ModifiedDt], [CLAMT], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_03]
ON [dbo].[audit_mst011_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_03', 'INSERT', CONVERT(nvarchar(200), i.[BANK_ADDRESS]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [BANK_ADDRESS], [acc_code], [div_id], [ModifiedDt], [Credit_limit], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [ModifiedUser], [ActionStatus] FROM inserted WHERE [BANK_ADDRESS] = i.[BANK_ADDRESS] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_03', 'DELETE', CONVERT(nvarchar(200), d.[BANK_ADDRESS]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [BANK_ADDRESS], [acc_code], [div_id], [ModifiedDt], [Credit_limit], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [ModifiedUser], [ActionStatus] FROM deleted WHERE [BANK_ADDRESS] = d.[BANK_ADDRESS] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_03', 'UPDATE', CONVERT(nvarchar(200), i.[BANK_ADDRESS]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [BANK_ADDRESS], [acc_code], [div_id], [ModifiedDt], [Credit_limit], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [ModifiedUser], [ActionStatus] FROM deleted WHERE [BANK_ADDRESS] = i.[BANK_ADDRESS] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [BANK_ADDRESS], [acc_code], [div_id], [ModifiedDt], [Credit_limit], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [ModifiedUser], [ActionStatus] FROM inserted WHERE [BANK_ADDRESS] = i.[BANK_ADDRESS] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_04')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_04]
ON [dbo].[audit_mst011_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_04', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [id], [bill_type], [div_id], [ModifiedDt], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_04', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [id], [bill_type], [div_id], [ModifiedDt], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_04', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [id], [bill_type], [div_id], [ModifiedDt], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [id], [bill_type], [div_id], [ModifiedDt], [dramt], [cramt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_05] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_05')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_05];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_05]
ON [dbo].[audit_mst011_05]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_05', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [ModifiedDt], [depr_Rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_05', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [ModifiedDt], [depr_Rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_05', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [ModifiedDt], [depr_Rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [ModifiedDt], [depr_Rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_06')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_06]
ON [dbo].[audit_mst011_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_06', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [ModifiedDt], [Rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_06', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [ModifiedDt], [Rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_06', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [ModifiedDt], [Rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [ModifiedDt], [Rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst011_07] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst011_07')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst011_07];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst011_07]
ON [dbo].[audit_mst011_07]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_07', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_07', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst011_07', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst012')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst012];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst012]
ON [dbo].[audit_mst012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst012', 'INSERT', CONVERT(nvarchar(200), i.[unit_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [unit_code], [uom_code], [ModifiedDt], [pack], [mfms_code], [unit_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [unit_code] = i.[unit_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst012', 'DELETE', CONVERT(nvarchar(200), d.[unit_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [unit_code], [uom_code], [ModifiedDt], [pack], [mfms_code], [unit_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [unit_code] = d.[unit_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst012', 'UPDATE', CONVERT(nvarchar(200), i.[unit_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [unit_code], [uom_code], [ModifiedDt], [pack], [mfms_code], [unit_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [unit_code] = i.[unit_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [unit_code], [uom_code], [ModifiedDt], [pack], [mfms_code], [unit_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [unit_code] = i.[unit_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst013] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst013')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst013];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst013]
ON [dbo].[audit_mst013]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst013', 'INSERT', CONVERT(nvarchar(200), i.[ModifiedDt]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [mfms_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [ModifiedUser], [mfg_code], [ActionStatus] FROM inserted WHERE [ModifiedDt] = i.[ModifiedDt] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst013', 'DELETE', CONVERT(nvarchar(200), d.[ModifiedDt]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [mfms_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [ModifiedUser], [mfg_code], [ActionStatus] FROM deleted WHERE [ModifiedDt] = d.[ModifiedDt] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst013', 'UPDATE', CONVERT(nvarchar(200), i.[ModifiedDt]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [mfms_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [ModifiedUser], [mfg_code], [ActionStatus] FROM deleted WHERE [ModifiedDt] = i.[ModifiedDt] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [ModifiedDt], [mfms_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [ModifiedUser], [mfg_code], [ActionStatus] FROM inserted WHERE [ModifiedDt] = i.[ModifiedDt] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst014] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst014')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst014];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst014]
ON [dbo].[audit_mst014]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst014', 'INSERT', CONVERT(nvarchar(200), i.[gwn_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_place_id], [ModifiedDt], [show_for_bank], [gwn_name], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [Gwn_alias], [ModifiedUser], [ActionStatus] FROM inserted WHERE [gwn_code] = i.[gwn_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst014', 'DELETE', CONVERT(nvarchar(200), d.[gwn_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_place_id], [ModifiedDt], [show_for_bank], [gwn_name], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [Gwn_alias], [ModifiedUser], [ActionStatus] FROM deleted WHERE [gwn_code] = d.[gwn_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst014', 'UPDATE', CONVERT(nvarchar(200), i.[gwn_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_place_id], [ModifiedDt], [show_for_bank], [gwn_name], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [Gwn_alias], [ModifiedUser], [ActionStatus] FROM deleted WHERE [gwn_code] = i.[gwn_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_place_id], [ModifiedDt], [show_for_bank], [gwn_name], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [Gwn_alias], [ModifiedUser], [ActionStatus] FROM inserted WHERE [gwn_code] = i.[gwn_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst015] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst015')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst015];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst015]
ON [dbo].[audit_mst015]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst015', 'INSERT', CONVERT(nvarchar(200), i.[count_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [count_code], [ModifiedDt], [count_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [count_code] = i.[count_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst015', 'DELETE', CONVERT(nvarchar(200), d.[count_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [count_code], [ModifiedDt], [count_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [count_code] = d.[count_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst015', 'UPDATE', CONVERT(nvarchar(200), i.[count_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [count_code], [ModifiedDt], [count_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [count_code] = i.[count_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [count_code], [ModifiedDt], [count_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [count_code] = i.[count_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst016] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst016')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst016];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst016]
ON [dbo].[audit_mst016]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst016', 'INSERT', CONVERT(nvarchar(200), i.[trans_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [trans_code], [ModifiedDt], [trans_name], [trans_address], [trans_phno], [trans_nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [trans_code] = i.[trans_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst016', 'DELETE', CONVERT(nvarchar(200), d.[trans_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [trans_code], [ModifiedDt], [trans_name], [trans_address], [trans_phno], [trans_nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [trans_code] = d.[trans_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst016', 'UPDATE', CONVERT(nvarchar(200), i.[trans_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [trans_code], [ModifiedDt], [trans_name], [trans_address], [trans_phno], [trans_nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [trans_code] = i.[trans_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [trans_code], [ModifiedDt], [trans_name], [trans_address], [trans_phno], [trans_nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [trans_code] = i.[trans_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst017] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst017')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst017];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst017]
ON [dbo].[audit_mst017]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst017', 'INSERT', CONVERT(nvarchar(200), i.[uom_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [uom_code], [ModifiedDt], [uom_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [uom_code] = i.[uom_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst017', 'DELETE', CONVERT(nvarchar(200), d.[uom_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [uom_code], [ModifiedDt], [uom_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [uom_code] = d.[uom_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst017', 'UPDATE', CONVERT(nvarchar(200), i.[uom_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [uom_code], [ModifiedDt], [uom_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [uom_code] = i.[uom_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [uom_code], [ModifiedDt], [uom_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [uom_code] = i.[uom_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst019] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst019')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst019];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst019]
ON [dbo].[audit_mst019]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst019', 'INSERT', CONVERT(nvarchar(200), i.[sl_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [grp_code], [ModifiedDt], [cftl], [batch_no], [exp_date], [grp_alias], [grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [sl_code] = i.[sl_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst019', 'DELETE', CONVERT(nvarchar(200), d.[sl_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [grp_code], [ModifiedDt], [cftl], [batch_no], [exp_date], [grp_alias], [grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [sl_code] = d.[sl_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst019', 'UPDATE', CONVERT(nvarchar(200), i.[sl_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [grp_code], [ModifiedDt], [cftl], [batch_no], [exp_date], [grp_alias], [grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [sl_code] = i.[sl_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [grp_code], [ModifiedDt], [cftl], [batch_no], [exp_date], [grp_alias], [grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [sl_code] = i.[sl_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst020] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst020')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst020];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst020]
ON [dbo].[audit_mst020]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst020', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [accode], [broker_dt], [ModifiedDt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst020', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [accode], [broker_dt], [ModifiedDt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst020', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [accode], [broker_dt], [ModifiedDt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [ModifiedUser], [div_id], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [accode], [broker_dt], [ModifiedDt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [ModifiedUser], [div_id], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst020_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst020_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst020_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst020_01]
ON [dbo].[audit_mst020_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst020_01', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [brokerage_on], [rate_on], [subid], [ModifiedDt], [bro_rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst020_01', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [brokerage_on], [rate_on], [subid], [ModifiedDt], [bro_rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst020_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [brokerage_on], [rate_on], [subid], [ModifiedDt], [bro_rate], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [brokerage_on], [rate_on], [subid], [ModifiedDt], [bro_rate], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst024] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst024')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst024];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst024]
ON [dbo].[audit_mst024]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst024', 'INSERT', CONVERT(nvarchar(200), i.[Mill_grp_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [ModifiedDt], [Mill_grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Mill_grp_id] = i.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst024', 'DELETE', CONVERT(nvarchar(200), d.[Mill_grp_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [ModifiedDt], [Mill_grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Mill_grp_id] = d.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst024', 'UPDATE', CONVERT(nvarchar(200), i.[Mill_grp_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [ModifiedDt], [Mill_grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Mill_grp_id] = i.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [ModifiedDt], [Mill_grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Mill_grp_id] = i.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst025] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst025')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst025];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst025]
ON [dbo].[audit_mst025]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst025', 'INSERT', CONVERT(nvarchar(200), i.[dbtr_grp_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [ModifiedDt], [dbtr_grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst025', 'DELETE', CONVERT(nvarchar(200), d.[dbtr_grp_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [ModifiedDt], [dbtr_grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [dbtr_grp_code] = d.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst025', 'UPDATE', CONVERT(nvarchar(200), i.[dbtr_grp_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [ModifiedDt], [dbtr_grp_name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [ModifiedDt], [dbtr_grp_name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst025_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst025_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst025_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst025_01]
ON [dbo].[audit_mst025_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst025_01', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [dbtr_grp_code], [ModifiedDt], [SubId], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst025_01', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [dbtr_grp_code], [ModifiedDt], [SubId], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst025_01', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [dbtr_grp_code], [ModifiedDt], [SubId], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [dbtr_grp_code], [ModifiedDt], [SubId], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst026] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst026')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst026];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst026]
ON [dbo].[audit_mst026]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst026', 'INSERT', CONVERT(nvarchar(200), i.[code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [code], [hacc], [vatacc], [ModifiedDt], [security], [id], [name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [code] = i.[code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst026', 'DELETE', CONVERT(nvarchar(200), d.[code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [code], [hacc], [vatacc], [ModifiedDt], [security], [id], [name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [code] = d.[code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst026', 'UPDATE', CONVERT(nvarchar(200), i.[code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [code], [hacc], [vatacc], [ModifiedDt], [security], [id], [name], [ModifiedUser], [ActionStatus] FROM deleted WHERE [code] = i.[code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [code], [hacc], [vatacc], [ModifiedDt], [security], [id], [name], [ModifiedUser], [ActionStatus] FROM inserted WHERE [code] = i.[code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst027] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst027')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst027];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst027]
ON [dbo].[audit_mst027]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst027', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [branch_id], [ModifiedDt], [branch_name], [phone_no], [ModifiedUser], [ifsc_code], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst027', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [branch_id], [ModifiedDt], [branch_name], [phone_no], [ModifiedUser], [ifsc_code], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst027', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [branch_id], [ModifiedDt], [branch_name], [phone_no], [ModifiedUser], [ifsc_code], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [branch_id], [ModifiedDt], [branch_name], [phone_no], [ModifiedUser], [ifsc_code], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst028] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst028')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst028];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst028]
ON [dbo].[audit_mst028]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst028', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst028', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst028', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_mst200] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_mst200')
    DROP TRIGGER [dbo].[trg_Audit_audit_mst200];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_mst200]
ON [dbo].[audit_mst200]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst200', 'INSERT', CONVERT(nvarchar(200), i.[dt]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dt], [userid], [ActionStatus] FROM inserted WHERE [dt] = i.[dt] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst200', 'DELETE', CONVERT(nvarchar(200), d.[dt]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [dt], [userid], [ActionStatus] FROM deleted WHERE [dt] = d.[dt] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_mst200', 'UPDATE', CONVERT(nvarchar(200), i.[dt]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dt], [userid], [ActionStatus] FROM deleted WHERE [dt] = i.[dt] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [dt], [userid], [ActionStatus] FROM inserted WHERE [dt] = i.[dt] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur001')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur001];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur001]
ON [dbo].[audit_pur001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur001', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [deliverymode], [div_id], [order_no], [order_type], [acc_Order_No], [Against], [order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Transporter], [Delivery_Place], [Delivery_Period], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur001', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [deliverymode], [div_id], [order_no], [order_type], [acc_Order_No], [Against], [order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Transporter], [Delivery_Place], [Delivery_Period], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur001', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [deliverymode], [div_id], [order_no], [order_type], [acc_Order_No], [Against], [order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Transporter], [Delivery_Place], [Delivery_Period], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [deliverymode], [div_id], [order_no], [order_type], [acc_Order_No], [Against], [order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Transporter], [Delivery_Place], [Delivery_Period], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur001_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur001_01]
ON [dbo].[audit_pur001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur001_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [prod_qty], [purch_Qty], [cancel_Qty], [pur_rate], [Rate], [Amount], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur001_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [prod_qty], [purch_Qty], [cancel_Qty], [pur_rate], [Rate], [Amount], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur001_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [prod_qty], [purch_Qty], [cancel_Qty], [pur_rate], [Rate], [Amount], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [prod_qty], [purch_Qty], [cancel_Qty], [pur_rate], [Rate], [Amount], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur002')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur002];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur002]
ON [dbo].[audit_pur002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [vch_date], [dc_Date], [arrival_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Unloading_charges], [other_charges], [transport], [lr_no], [ModifiedUser], [nar], [Dc_no], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [vch_date], [dc_Date], [arrival_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Unloading_charges], [other_charges], [transport], [lr_no], [ModifiedUser], [nar], [Dc_no], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [vch_date], [dc_Date], [arrival_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Unloading_charges], [other_charges], [transport], [lr_no], [ModifiedUser], [nar], [Dc_no], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [vch_date], [dc_Date], [arrival_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Unloading_charges], [other_charges], [transport], [lr_no], [ModifiedUser], [nar], [Dc_no], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur002_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur002_01]
ON [dbo].[audit_pur002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Rate], [purch_qty], [Accepted], [incl_tax], [mrp], [amount], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Rate], [purch_qty], [Accepted], [incl_tax], [mrp], [amount], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Rate], [purch_qty], [Accepted], [incl_tax], [mrp], [amount], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Rate], [purch_qty], [Accepted], [incl_tax], [mrp], [amount], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur002_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur002_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur002_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur002_02]
ON [dbo].[audit_pur002_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_pur_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_pur_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_pur_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_pur_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur002_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur002_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur002_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur002_03]
ON [dbo].[audit_pur002_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_pur_Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_pur_Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur002_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_pur_Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_pur_Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur003')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur003]
ON [dbo].[audit_pur003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [cr_days], [Against_form], [under_form], [vch_date], [bill_date], [Due_date], [ModifiedDt], [withtod], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [bill_no], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [cr_days], [Against_form], [under_form], [vch_date], [bill_date], [Due_date], [ModifiedDt], [withtod], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [bill_no], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [cr_days], [Against_form], [under_form], [vch_date], [bill_date], [Due_date], [ModifiedDt], [withtod], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [bill_no], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [cr_days], [Against_form], [under_form], [vch_date], [bill_date], [Due_date], [ModifiedDt], [withtod], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [bill_no], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur003_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur003_01]
ON [dbo].[audit_pur003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [order_detl_id], [in_detl_id], [sale_Detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [rtn_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [order_detl_id], [in_detl_id], [sale_Detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [rtn_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [order_detl_id], [in_detl_id], [sale_Detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [rtn_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [order_detl_id], [in_detl_id], [sale_Detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [rtn_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur003_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur003_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur003_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur003_02]
ON [dbo].[audit_pur003_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur003_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur003_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur003_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur003_03]
ON [dbo].[audit_pur003_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur003_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur003_04')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur003_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur003_04]
ON [dbo].[audit_pur003_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur003_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur004')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur004];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur004]
ON [dbo].[audit_pur004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [rate_tos], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [rate_tos], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [rate_tos], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [rate_tos], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur004_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur004_01]
ON [dbo].[audit_pur004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur004_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur004_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur004_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur004_02]
ON [dbo].[audit_pur004_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur004_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur004_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur004_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur004_03]
ON [dbo].[audit_pur004_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur004_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur004_04')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur004_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur004_04]
ON [dbo].[audit_pur004_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur004_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur007')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur007];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur007]
ON [dbo].[audit_pur007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur007', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [bill_Date], [ModifiedDt], [NetAmt], [ModifiedUser], [bill_no], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur007', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [bill_Date], [ModifiedDt], [NetAmt], [ModifiedUser], [bill_no], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur007', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [bill_Date], [ModifiedDt], [NetAmt], [ModifiedUser], [bill_no], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [bill_Date], [ModifiedDt], [NetAmt], [ModifiedUser], [bill_no], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur007_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur007_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur007_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur007_01]
ON [dbo].[audit_pur007_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur007_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur007_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur007_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur008')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur008];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur008]
ON [dbo].[audit_pur008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur008', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [ModifiedUser], [form_no], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur008', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [ModifiedUser], [form_no], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur008', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [ModifiedUser], [form_no], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [ModifiedUser], [form_no], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur009')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur009];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur009]
ON [dbo].[audit_pur009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur009', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur009', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur009', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_pur999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_pur999')
    DROP TRIGGER [dbo].[trg_Audit_audit_pur999];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_pur999]
ON [dbo].[audit_pur999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur999', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [broker_code], [div_id], [bill_type], [vch_no], [prod_code], [vch_Date], [due_date], [ModifiedDt], [bill_amt], [left_amt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur999', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [broker_code], [div_id], [bill_type], [vch_no], [prod_code], [vch_Date], [due_date], [ModifiedDt], [bill_amt], [left_amt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_pur999', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [broker_code], [div_id], [bill_type], [vch_no], [prod_code], [vch_Date], [due_date], [ModifiedDt], [bill_amt], [left_amt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [broker_code], [div_id], [bill_type], [vch_no], [prod_code], [vch_Date], [due_date], [ModifiedDt], [bill_amt], [left_amt], [linked_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_reco999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_reco999')
    DROP TRIGGER [dbo].[trg_Audit_audit_reco999];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_reco999]
ON [dbo].[audit_reco999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_reco999', 'INSERT', CONVERT(nvarchar(200), i.[vch_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [vch_id], [acc_code], [ref_code], [div_id], [vch_type], [vch_no], [vch_date], [ac_dt], [ModifiedDt], [Dramt], [Cramt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [vch_id] = i.[vch_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_reco999', 'DELETE', CONVERT(nvarchar(200), d.[vch_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [vch_id], [acc_code], [ref_code], [div_id], [vch_type], [vch_no], [vch_date], [ac_dt], [ModifiedDt], [Dramt], [Cramt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [vch_id] = d.[vch_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_reco999', 'UPDATE', CONVERT(nvarchar(200), i.[vch_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [vch_id], [acc_code], [ref_code], [div_id], [vch_type], [vch_no], [vch_date], [ac_dt], [ModifiedDt], [Dramt], [Cramt], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [vch_id] = i.[vch_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [vch_id], [acc_code], [ref_code], [div_id], [vch_type], [vch_no], [vch_date], [ac_dt], [ModifiedDt], [Dramt], [Cramt], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [vch_id] = i.[vch_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales001')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales001];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales001]
ON [dbo].[audit_sales001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales001', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [quot_head_id], [deliverymode], [div_id], [order_no], [order_type], [Against], [field_off_code], [rate_tos], [order_date], [acc_order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [acc_Order_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales001', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [quot_head_id], [deliverymode], [div_id], [order_no], [order_type], [Against], [field_off_code], [rate_tos], [order_date], [acc_order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [acc_Order_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales001', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [quot_head_id], [deliverymode], [div_id], [order_no], [order_type], [Against], [field_off_code], [rate_tos], [order_date], [acc_order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [acc_Order_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [Broker_Code], [quot_head_id], [deliverymode], [div_id], [order_no], [order_type], [Against], [field_off_code], [rate_tos], [order_date], [acc_order_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [acc_Order_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales001_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales001_01]
ON [dbo].[audit_sales001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales001_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales001_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales001_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales002')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales002];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales002]
ON [dbo].[audit_sales002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [rate_tos], [field_off_code], [vch_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Loading_charges], [other_charges], [transport], [lr_no], [DeliveryAt], [ModifiedUser], [nar], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [rate_tos], [field_off_code], [vch_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Loading_charges], [other_charges], [transport], [lr_no], [DeliveryAt], [ModifiedUser], [nar], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [rate_tos], [field_off_code], [vch_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Loading_charges], [other_charges], [transport], [lr_no], [DeliveryAt], [ModifiedUser], [nar], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [vch_type], [vch_no], [rate_tos], [field_off_code], [vch_date], [lr_date], [ModifiedDt], [freight_amount], [octroi], [Loading_charges], [other_charges], [transport], [lr_no], [DeliveryAt], [ModifiedUser], [nar], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales002_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales002_01]
ON [dbo].[audit_sales002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Sale_qty], [Accepted], [incl_tax], [Rate], [mrp], [amount], [ModifiedUser], [forfirm], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Sale_qty], [Accepted], [incl_tax], [Rate], [mrp], [amount], [ModifiedUser], [forfirm], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Sale_qty], [Accepted], [incl_tax], [Rate], [mrp], [amount], [ModifiedUser], [forfirm], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [case_Qty], [Rate_per], [cftl], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Sale_qty], [Accepted], [incl_tax], [Rate], [mrp], [amount], [ModifiedUser], [forfirm], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales002_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales002_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales002_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales002_02]
ON [dbo].[audit_sales002_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [mrp], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [mrp], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [mrp], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_sl_Qty], [mrp], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales002_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales002_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales002_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales002_03]
ON [dbo].[audit_sales002_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales002_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [Case_Qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_sl_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales003')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales003]
ON [dbo].[audit_sales003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_no], [rate_tos], [field_off_code], [to_bill_type], [Party_type], [cr_days], [Against_form], [under_form], [bk_no], [ch_no], [vch_date], [Due_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_no], [rate_tos], [field_off_code], [to_bill_type], [Party_type], [cr_days], [Against_form], [under_form], [bk_no], [ch_no], [vch_date], [Due_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_no], [rate_tos], [field_off_code], [to_bill_type], [Party_type], [cr_days], [Against_form], [under_form], [bk_no], [ch_no], [vch_date], [Due_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_no], [rate_tos], [field_off_code], [to_bill_type], [Party_type], [cr_days], [Against_form], [under_form], [bk_no], [ch_no], [vch_date], [Due_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [mfms_id], [Transport], [DeliveryAt], [Form_no], [under_form_no], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales003_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales003_01]
ON [dbo].[audit_sales003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [out_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [net_rate], [userDt], [ModifiedDt], [prod_qty], [Rtn_Qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Price], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [out_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [net_rate], [userDt], [ModifiedDt], [prod_qty], [Rtn_Qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Price], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [out_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [net_rate], [userDt], [ModifiedDt], [prod_qty], [Rtn_Qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Price], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [Order_detl_id], [out_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [net_rate], [userDt], [ModifiedDt], [prod_qty], [Rtn_Qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Price], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales003_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales003_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales003_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales003_02]
ON [dbo].[audit_sales003_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [gwn_rtn_Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales003_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales003_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales003_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales003_03]
ON [dbo].[audit_sales003_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [cftl], [exp_date], [mfd_date], [ModifiedDt], [Qty], [bn_rtn_qty], [mrp], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales003_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales003_04')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales003_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales003_04]
ON [dbo].[audit_sales003_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales003_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales004')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales004];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales004]
ON [dbo].[audit_sales004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [field_off_code], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Form_no], [under_form_no], [Cash_Suppl_Tin], [Transport], [Cash_Suppl_name], [Cash_Suppl_city], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [field_off_code], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Form_no], [under_form_no], [Cash_Suppl_Tin], [Transport], [Cash_Suppl_name], [Cash_Suppl_city], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [field_off_code], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Form_no], [under_form_no], [Cash_Suppl_Tin], [Transport], [Cash_Suppl_name], [Cash_Suppl_city], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [Broker_code], [div_id], [bill_type], [vch_type], [vch_no], [Party_type], [Against_form], [under_form], [field_off_code], [vch_date], [ModifiedDt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Form_no], [under_form_no], [Cash_Suppl_Tin], [Transport], [Cash_Suppl_name], [Cash_Suppl_city], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales004_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales004_01]
ON [dbo].[audit_sales004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [out_detl_id], [in_detl_id], [pur_detl_id], [prod_code], [cftl], [case_Qty], [Rate_per], [Disc_per], [sr_no], [userDt], [ModifiedDt], [prod_qty], [Accepted], [mrp], [Rate], [Gross_amt], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [ModifiedUser], [userId], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales004_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales004_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales004_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales004_02]
ON [dbo].[audit_sales004_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [sr_no], [ModifiedDt], [Qty], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales004_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales004_03')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales004_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales004_03]
ON [dbo].[audit_sales004_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [case_qty], [exp_date], [mfd_date], [ModifiedDt], [Qty], [batch_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales004_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales004_04')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales004_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales004_04]
ON [dbo].[audit_sales004_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales004_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Qty], [Debit], [Credit], [product], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Sales007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Sales007')
    DROP TRIGGER [dbo].[trg_Audit_audit_Sales007];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Sales007]
ON [dbo].[audit_Sales007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Sales007', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [ModifiedDt], [NetAmt], [Discount], [GrossAmt], [vat_rate], [TotalVAT], [Nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Sales007', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [ModifiedDt], [NetAmt], [Discount], [GrossAmt], [vat_rate], [TotalVAT], [Nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Sales007', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [ModifiedDt], [NetAmt], [Discount], [GrossAmt], [vat_rate], [TotalVAT], [Nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [bill_type], [vch_no], [Class_Id], [vch_Date], [ModifiedDt], [NetAmt], [Discount], [GrossAmt], [vat_rate], [TotalVAT], [Nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_Sales007_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_Sales007_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_Sales007_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_Sales007_01]
ON [dbo].[audit_Sales007_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Sales007_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Sales007_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_Sales007_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [tax_code], [sr_no], [cost_id], [ModifiedDt], [GrossAmt], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [descr], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales007_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales007_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales007_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales007_02]
ON [dbo].[audit_sales007_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales007_02', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [prod_code], [sr_no], [ModifiedDt], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [DescrGoods], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales007_02', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [prod_code], [sr_no], [ModifiedDt], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [DescrGoods], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales007_02', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [prod_code], [sr_no], [ModifiedDt], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [DescrGoods], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [prod_code], [sr_no], [ModifiedDt], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [DescrGoods], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales009')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales009];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales009]
ON [dbo].[audit_sales009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales009', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales009', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales009', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales010')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales010];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales010]
ON [dbo].[audit_sales010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales010', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales010', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales010', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [vch_no], [form_type], [date], [p_form], [p_to], [ModifiedDt], [pkgs], [amt], [form_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales011')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales011];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales011]
ON [dbo].[audit_sales011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales011', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [bill_date], [ModifiedDt], [Amount], [rec_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales011', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [bill_date], [ModifiedDt], [Amount], [rec_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales011', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [bill_date], [ModifiedDt], [Amount], [rec_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [bill_date], [ModifiedDt], [Amount], [rec_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales011_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales011_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales011_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales011_01]
ON [dbo].[audit_sales011_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales011_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [Sr_no], [ModifiedDt], [bill_date], [amount], [rec_amt], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales011_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [Sr_no], [ModifiedDt], [bill_date], [amount], [rec_amt], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales011_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [Sr_no], [ModifiedDt], [bill_date], [amount], [rec_amt], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [Sr_no], [ModifiedDt], [bill_date], [amount], [rec_amt], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales012')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales012];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales012]
ON [dbo].[audit_sales012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [Acc_code], [div_id], [vch_no], [vch_Date], [ModifiedDt], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales012_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales012_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales012_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales012_01]
ON [dbo].[audit_sales012_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_date], [ModifiedDt], [amount], [admited_amt], [dis_allowed], [pending], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_date], [ModifiedDt], [amount], [admited_amt], [dis_allowed], [pending], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_date], [ModifiedDt], [amount], [admited_amt], [dis_allowed], [pending], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_date], [ModifiedDt], [amount], [admited_amt], [dis_allowed], [pending], [bill_no], [nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales012_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales012_02')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales012_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales012_02]
ON [dbo].[audit_sales012_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012_02', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Debit], [Credit], [Nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012_02', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Debit], [Credit], [Nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales012_02', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Debit], [Credit], [Nar], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [ref_code], [sr_no], [ModifiedDt], [Debit], [Credit], [Nar], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales013] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales013')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales013];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales013]
ON [dbo].[audit_sales013]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales013', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [deliverymode], [div_id], [quot_no], [Against], [rate_tos], [quot_date], [Indent_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Indent_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [customer_name], [customer_address], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales013', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [deliverymode], [div_id], [quot_no], [Against], [rate_tos], [quot_date], [Indent_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Indent_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [customer_name], [customer_address], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales013', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [deliverymode], [div_id], [quot_no], [Against], [rate_tos], [quot_date], [Indent_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Indent_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [customer_name], [customer_address], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_Code], [deliverymode], [div_id], [quot_no], [Against], [rate_tos], [quot_date], [Indent_date], [ModifiedDt], [Remark], [Canceled], [Incl_Tax], [disc_rate], [Indent_No], [Transporter], [Delivery_Place], [Delivery_Period], [ModifiedUser], [customer_name], [customer_address], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales013_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales013_01')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales013_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales013_01]
ON [dbo].[audit_sales013_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales013_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales013_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales013_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [Detl_id], [prod_code], [CaseQty], [Rate_per], [sr_no], [ModifiedDt], [disc_rate], [prod_qty], [Rate], [Amount], [Sale_Qty], [Cancel_qty], [ModifiedUser], [cftl], [ActionStatus] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sales999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sales999')
    DROP TRIGGER [dbo].[trg_Audit_audit_sales999];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sales999]
ON [dbo].[audit_sales999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales999', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [prod_code], [field_off_code], [bill_Date], [due_date], [ModifiedDt], [bill_amt], [linked_amt], [Left_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales999', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [prod_code], [field_off_code], [bill_Date], [due_date], [ModifiedDt], [bill_amt], [linked_amt], [Left_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sales999', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [prod_code], [field_off_code], [bill_Date], [due_date], [ModifiedDt], [bill_amt], [linked_amt], [Left_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [acc_code], [div_id], [bill_type], [prod_code], [field_off_code], [bill_Date], [due_date], [ModifiedDt], [bill_amt], [linked_amt], [Left_amt], [bill_no], [ModifiedUser], [ActionStatus] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sys001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sys001')
    DROP TRIGGER [dbo].[trg_Audit_audit_sys001];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sys001]
ON [dbo].[audit_sys001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sys001', 'INSERT', CONVERT(nvarchar(200), i.[Local_tax_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [pur_dbNote_code], [pur_rebet_code], [StockTrs_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [id], [Trading_Type], [RoundingMidPoint], [ModifiedDt], [rdlpath], [Roundingoff], [show_calender], [SalesInclVat], [isNegociable], [RateIndc], [dr_int_rate], [cr_int_rate], [RateNegociable], [clacc_type], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Local_tax_code] = i.[Local_tax_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sys001', 'DELETE', CONVERT(nvarchar(200), d.[Local_tax_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [pur_dbNote_code], [pur_rebet_code], [StockTrs_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [id], [Trading_Type], [RoundingMidPoint], [ModifiedDt], [rdlpath], [Roundingoff], [show_calender], [SalesInclVat], [isNegociable], [RateIndc], [dr_int_rate], [cr_int_rate], [RateNegociable], [clacc_type], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Local_tax_code] = d.[Local_tax_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sys001', 'UPDATE', CONVERT(nvarchar(200), i.[Local_tax_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [pur_dbNote_code], [pur_rebet_code], [StockTrs_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [id], [Trading_Type], [RoundingMidPoint], [ModifiedDt], [rdlpath], [Roundingoff], [show_calender], [SalesInclVat], [isNegociable], [RateIndc], [dr_int_rate], [cr_int_rate], [RateNegociable], [clacc_type], [ModifiedUser], [ActionStatus] FROM deleted WHERE [Local_tax_code] = i.[Local_tax_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [pur_dbNote_code], [pur_rebet_code], [StockTrs_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [id], [Trading_Type], [RoundingMidPoint], [ModifiedDt], [rdlpath], [Roundingoff], [show_calender], [SalesInclVat], [isNegociable], [RateIndc], [dr_int_rate], [cr_int_rate], [RateNegociable], [clacc_type], [ModifiedUser], [ActionStatus] FROM inserted WHERE [Local_tax_code] = i.[Local_tax_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [audit_sys003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_audit_sys003')
    DROP TRIGGER [dbo].[trg_Audit_audit_sys003];
GO
CREATE TRIGGER [dbo].[trg_Audit_audit_sys003]
ON [dbo].[audit_sys003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sys003', 'INSERT', CONVERT(nvarchar(200), i.[tds_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_from_date], [tds_to_date], [ModifiedDt], [tds_on], [ModifiedUser], [ActionStatus] FROM inserted WHERE [tds_id] = i.[tds_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sys003', 'DELETE', CONVERT(nvarchar(200), d.[tds_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_from_date], [tds_to_date], [ModifiedDt], [tds_on], [ModifiedUser], [ActionStatus] FROM deleted WHERE [tds_id] = d.[tds_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'audit_sys003', 'UPDATE', CONVERT(nvarchar(200), i.[tds_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_from_date], [tds_to_date], [ModifiedDt], [tds_on], [ModifiedUser], [ActionStatus] FROM deleted WHERE [tds_id] = i.[tds_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_from_date], [tds_to_date], [ModifiedDt], [tds_on], [ModifiedUser], [ActionStatus] FROM inserted WHERE [tds_id] = i.[tds_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [billSundries] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_billSundries')
    DROP TRIGGER [dbo].[trg_Audit_billSundries];
GO
CREATE TRIGGER [dbo].[trg_Audit_billSundries]
ON [dbo].[billSundries]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'billSundries', 'INSERT', CONVERT(nvarchar(200), i.[id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [id], [name], [acc_code], [hsn], [igst], [sgst], [cgst] FROM inserted WHERE [id] = i.[id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'billSundries', 'DELETE', CONVERT(nvarchar(200), d.[id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [id], [name], [acc_code], [hsn], [igst], [sgst], [cgst] FROM deleted WHERE [id] = d.[id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'billSundries', 'UPDATE', CONVERT(nvarchar(200), i.[id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [id], [name], [acc_code], [hsn], [igst], [sgst], [cgst] FROM deleted WHERE [id] = i.[id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [id], [name], [acc_code], [hsn], [igst], [sgst], [cgst] FROM inserted WHERE [id] = i.[id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [CustomPaperSettings] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_CustomPaperSettings')
    DROP TRIGGER [dbo].[trg_Audit_CustomPaperSettings];
GO
CREATE TRIGGER [dbo].[trg_Audit_CustomPaperSettings]
ON [dbo].[CustomPaperSettings]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'CustomPaperSettings', 'INSERT', CONVERT(nvarchar(200), i.[Report_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Report_id], [Report_Caption], [width], [Height], [ShowDialog], [DefaultPrinterName], [Copies], [Report], [PaperName], [PaperOrientation], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Report_id] = i.[Report_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'CustomPaperSettings', 'DELETE', CONVERT(nvarchar(200), d.[Report_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Report_id], [Report_Caption], [width], [Height], [ShowDialog], [DefaultPrinterName], [Copies], [Report], [PaperName], [PaperOrientation], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Report_id] = d.[Report_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'CustomPaperSettings', 'UPDATE', CONVERT(nvarchar(200), i.[Report_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Report_id], [Report_Caption], [width], [Height], [ShowDialog], [DefaultPrinterName], [Copies], [Report], [PaperName], [PaperOrientation], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Report_id] = i.[Report_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Report_id], [Report_Caption], [width], [Height], [ShowDialog], [DefaultPrinterName], [Copies], [Report], [PaperName], [PaperOrientation], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Report_id] = i.[Report_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [documents] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_documents')
    DROP TRIGGER [dbo].[trg_Audit_documents];
GO
CREATE TRIGGER [dbo].[trg_Audit_documents]
ON [dbo].[documents]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'documents', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [docid] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'documents', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [docid] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'documents', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [docid] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [docid] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [gwn003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_gwn003')
    DROP TRIGGER [dbo].[trg_Audit_gwn003];
GO
CREATE TRIGGER [dbo].[trg_Audit_gwn003]
ON [dbo].[gwn003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'gwn003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [firm_id], [bill_type], [mode], [vch_Date], [vch_no], [grp_code], [vch_type], [acc_code], [div_id], [transport], [gwn_code] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'gwn003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [firm_id], [bill_type], [mode], [vch_Date], [vch_no], [grp_code], [vch_type], [acc_code], [div_id], [transport], [gwn_code] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'gwn003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [firm_id], [bill_type], [mode], [vch_Date], [vch_no], [grp_code], [vch_type], [acc_code], [div_id], [transport], [gwn_code] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [firm_id], [bill_type], [mode], [vch_Date], [vch_no], [grp_code], [vch_type], [acc_code], [div_id], [transport], [gwn_code] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [gwn003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_gwn003_01')
    DROP TRIGGER [dbo].[trg_Audit_gwn003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_gwn003_01]
ON [dbo].[gwn003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'gwn003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [detl_id], [sr_no], [prod_code], [batch_no], [exp_date], [Qty], [Cases], [cftl], [mfd_date] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'gwn003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [detl_id], [sr_no], [prod_code], [batch_no], [exp_date], [Qty], [Cases], [cftl], [mfd_date] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'gwn003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [detl_id], [sr_no], [prod_code], [batch_no], [exp_date], [Qty], [Cases], [cftl], [mfd_date] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [disp_date], [detl_id], [sr_no], [prod_code], [batch_no], [exp_date], [Qty], [Cases], [cftl], [mfd_date] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [hsn] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_hsn')
    DROP TRIGGER [dbo].[trg_Audit_hsn];
GO
CREATE TRIGGER [dbo].[trg_Audit_hsn]
ON [dbo].[hsn]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'hsn', 'INSERT', CONVERT(nvarchar(200), i.[hsncode]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [hsncode], [description], [gst], [sgst], [cgst], [igst], [cmp_gst], [cmp_sgst], [cmp_cgst], [cmp_igst] FROM inserted WHERE [hsncode] = i.[hsncode] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'hsn', 'DELETE', CONVERT(nvarchar(200), d.[hsncode]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [hsncode], [description], [gst], [sgst], [cgst], [igst], [cmp_gst], [cmp_sgst], [cmp_cgst], [cmp_igst] FROM deleted WHERE [hsncode] = d.[hsncode] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'hsn', 'UPDATE', CONVERT(nvarchar(200), i.[hsncode]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [hsncode], [description], [gst], [sgst], [cgst], [igst], [cmp_gst], [cmp_sgst], [cmp_cgst], [cmp_igst] FROM deleted WHERE [hsncode] = i.[hsncode] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [hsncode], [description], [gst], [sgst], [cgst], [igst], [cmp_gst], [cmp_sgst], [cmp_cgst], [cmp_igst] FROM inserted WHERE [hsncode] = i.[hsncode] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Inv001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Inv001')
    DROP TRIGGER [dbo].[trg_Audit_Inv001];
GO
CREATE TRIGGER [dbo].[trg_Audit_Inv001]
ON [dbo].[Inv001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Inv001', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Inv001', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Inv001', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv001_01')
    DROP TRIGGER [dbo].[trg_Audit_inv001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv001_01]
ON [dbo].[inv001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv001_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv001_02')
    DROP TRIGGER [dbo].[trg_Audit_inv001_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv001_02]
ON [dbo].[inv001_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv001_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv001_03')
    DROP TRIGGER [dbo].[trg_Audit_inv001_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv001_03]
ON [dbo].[inv001_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv001_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv002')
    DROP TRIGGER [dbo].[trg_Audit_inv002];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv002]
ON [dbo].[inv002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv002_01')
    DROP TRIGGER [dbo].[trg_Audit_inv002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv002_01]
ON [dbo].[inv002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [Rate], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [Rate], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [Rate], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [Rate], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv002_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv002_02')
    DROP TRIGGER [dbo].[trg_Audit_inv002_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv002_02]
ON [dbo].[inv002_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv002_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv002_03')
    DROP TRIGGER [dbo].[trg_Audit_inv002_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv002_03]
ON [dbo].[inv002_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv002_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv003')
    DROP TRIGGER [dbo].[trg_Audit_inv003];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv003]
ON [dbo].[inv003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [to_gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [to_gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [to_gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [to_gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv003_01')
    DROP TRIGGER [dbo].[trg_Audit_inv003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv003_01]
ON [dbo].[inv003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv003_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv003_02')
    DROP TRIGGER [dbo].[trg_Audit_inv003_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv003_02]
ON [dbo].[inv003_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv003_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv003_03')
    DROP TRIGGER [dbo].[trg_Audit_inv003_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv003_03]
ON [dbo].[inv003_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv003_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [sr_no], [gwn_code], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004')
    DROP TRIGGER [dbo].[trg_Audit_inv004];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004]
ON [dbo].[inv004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_date], [vch_no], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004_01')
    DROP TRIGGER [dbo].[trg_Audit_inv004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004_01]
ON [dbo].[inv004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004_02')
    DROP TRIGGER [dbo].[trg_Audit_inv004_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004_02]
ON [dbo].[inv004_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004_03')
    DROP TRIGGER [dbo].[trg_Audit_inv004_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004_03]
ON [dbo].[inv004_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [mrp], [prod_code] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004_04')
    DROP TRIGGER [dbo].[trg_Audit_inv004_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004_04]
ON [dbo].[inv004_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_04', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [rate], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_04', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [rate], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [rate], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [cftl], [mrp], [rate], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004_05] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004_05')
    DROP TRIGGER [dbo].[trg_Audit_inv004_05];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004_05]
ON [dbo].[inv004_05]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_05', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_05', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_05', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv004_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv004_06')
    DROP TRIGGER [dbo].[trg_Audit_inv004_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv004_06]
ON [dbo].[inv004_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_06', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_06', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv004_06', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv100] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv100')
    DROP TRIGGER [dbo].[trg_Audit_inv100];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv100]
ON [dbo].[inv100]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv100', 'INSERT', CONVERT(nvarchar(200), i.[firm_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [batch_no], [exp_date], [mfd_date], [cftl], [Qty], [Mrp], [ID], [LinkedQty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [reserved] FROM inserted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv100', 'DELETE', CONVERT(nvarchar(200), d.[firm_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [batch_no], [exp_date], [mfd_date], [cftl], [Qty], [Mrp], [ID], [LinkedQty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [reserved] FROM deleted WHERE [firm_id] = d.[firm_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv100', 'UPDATE', CONVERT(nvarchar(200), i.[firm_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [batch_no], [exp_date], [mfd_date], [cftl], [Qty], [Mrp], [ID], [LinkedQty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [reserved] FROM deleted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [firm_id], [gwn_code], [prod_code], [batch_no], [exp_date], [mfd_date], [cftl], [Qty], [Mrp], [ID], [LinkedQty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [reserved] FROM inserted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [inv100_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_inv100_01')
    DROP TRIGGER [dbo].[trg_Audit_inv100_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_inv100_01]
ON [dbo].[inv100_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv100_01', 'INSERT', CONVERT(nvarchar(200), i.[VCH_ID]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [VCH_ID], [detl_id], [ID], [USERID], [QTY] FROM inserted WHERE [VCH_ID] = i.[VCH_ID] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv100_01', 'DELETE', CONVERT(nvarchar(200), d.[VCH_ID]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [VCH_ID], [detl_id], [ID], [USERID], [QTY] FROM deleted WHERE [VCH_ID] = d.[VCH_ID] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'inv100_01', 'UPDATE', CONVERT(nvarchar(200), i.[VCH_ID]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [VCH_ID], [detl_id], [ID], [USERID], [QTY] FROM deleted WHERE [VCH_ID] = i.[VCH_ID] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [VCH_ID], [detl_id], [ID], [USERID], [QTY] FROM inserted WHERE [VCH_ID] = i.[VCH_ID] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [misc025] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_misc025')
    DROP TRIGGER [dbo].[trg_Audit_misc025];
GO
CREATE TRIGGER [dbo].[trg_Audit_misc025]
ON [dbo].[misc025]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc025', 'INSERT', CONVERT(nvarchar(200), i.[class_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [class_id], [class_Name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [class_id] = i.[class_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc025', 'DELETE', CONVERT(nvarchar(200), d.[class_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [class_id], [class_Name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [class_id] = d.[class_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc025', 'UPDATE', CONVERT(nvarchar(200), i.[class_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [class_id], [class_Name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [class_id] = i.[class_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [class_id], [class_Name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [class_id] = i.[class_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Misc026] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Misc026')
    DROP TRIGGER [dbo].[trg_Audit_Misc026];
GO
CREATE TRIGGER [dbo].[trg_Audit_Misc026]
ON [dbo].[Misc026]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc026', 'INSERT', CONVERT(nvarchar(200), i.[POB_ID]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [POB_ID], [POB_NAME], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [POB_ID] = i.[POB_ID] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc026', 'DELETE', CONVERT(nvarchar(200), d.[POB_ID]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [POB_ID], [POB_NAME], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [POB_ID] = d.[POB_ID] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc026', 'UPDATE', CONVERT(nvarchar(200), i.[POB_ID]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [POB_ID], [POB_NAME], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [POB_ID] = i.[POB_ID] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [POB_ID], [POB_NAME], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [POB_ID] = i.[POB_ID] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Misc027] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Misc027')
    DROP TRIGGER [dbo].[trg_Audit_Misc027];
GO
CREATE TRIGGER [dbo].[trg_Audit_Misc027]
ON [dbo].[Misc027]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc027', 'INSERT', CONVERT(nvarchar(200), i.[tds_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_name], [acc_code], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [tds_id] = i.[tds_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc027', 'DELETE', CONVERT(nvarchar(200), d.[tds_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_name], [acc_code], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [tds_id] = d.[tds_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc027', 'UPDATE', CONVERT(nvarchar(200), i.[tds_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_name], [acc_code], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [tds_id] = i.[tds_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [tds_id], [tds_name], [acc_code], [tds_rate], [tds_surcharge], [tds_edu], [tds_hedu], [tds_sedu], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [tds_id] = i.[tds_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [misc028] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_misc028')
    DROP TRIGGER [dbo].[trg_Audit_misc028];
GO
CREATE TRIGGER [dbo].[trg_Audit_misc028]
ON [dbo].[misc028]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc028', 'INSERT', CONVERT(nvarchar(200), i.[firm_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [firm_id], [acc_code], [ch_no], [tag], [head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc028', 'DELETE', CONVERT(nvarchar(200), d.[firm_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [firm_id], [acc_code], [ch_no], [tag], [head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [firm_id] = d.[firm_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc028', 'UPDATE', CONVERT(nvarchar(200), i.[firm_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [firm_id], [acc_code], [ch_no], [tag], [head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [firm_id], [acc_code], [ch_no], [tag], [head_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [firm_id] = i.[firm_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [misc029] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_misc029')
    DROP TRIGGER [dbo].[trg_Audit_misc029];
GO
CREATE TRIGGER [dbo].[trg_Audit_misc029]
ON [dbo].[misc029]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc029', 'INSERT', CONVERT(nvarchar(200), i.[stax_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [stax_id], [stax_name], [eff_date], [acc_code], [stax_rate], [stax_edu], [stax_hsedu], [edu_code], [sEdu_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [stax_id] = i.[stax_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc029', 'DELETE', CONVERT(nvarchar(200), d.[stax_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [stax_id], [stax_name], [eff_date], [acc_code], [stax_rate], [stax_edu], [stax_hsedu], [edu_code], [sEdu_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [stax_id] = d.[stax_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc029', 'UPDATE', CONVERT(nvarchar(200), i.[stax_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [stax_id], [stax_name], [eff_date], [acc_code], [stax_rate], [stax_edu], [stax_hsedu], [edu_code], [sEdu_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [stax_id] = i.[stax_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [stax_id], [stax_name], [eff_date], [acc_code], [stax_rate], [stax_edu], [stax_hsedu], [edu_code], [sEdu_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [stax_id] = i.[stax_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [misc030] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_misc030')
    DROP TRIGGER [dbo].[trg_Audit_misc030];
GO
CREATE TRIGGER [dbo].[trg_Audit_misc030]
ON [dbo].[misc030]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc030', 'INSERT', CONVERT(nvarchar(200), i.[Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Id], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [Acc_code], [Group_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Id] = i.[Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc030', 'DELETE', CONVERT(nvarchar(200), d.[Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Id], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [Acc_code], [Group_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Id] = d.[Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'misc030', 'UPDATE', CONVERT(nvarchar(200), i.[Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Id], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [Acc_code], [Group_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Id] = i.[Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Id], [Black_name], [City], [Pan_no], [Tin_no], [Tel_no], [Mobile_no], [Email_id], [Acc_code], [Group_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Id] = i.[Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Misc100] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Misc100')
    DROP TRIGGER [dbo].[trg_Audit_Misc100];
GO
CREATE TRIGGER [dbo].[trg_Audit_Misc100]
ON [dbo].[Misc100]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc100', 'INSERT', CONVERT(nvarchar(200), i.[Product_key]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Product_key], [Serial_no], [Lic_Key], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Product_key] = i.[Product_key] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc100', 'DELETE', CONVERT(nvarchar(200), d.[Product_key]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Product_key], [Serial_no], [Lic_Key], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Product_key] = d.[Product_key] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Misc100', 'UPDATE', CONVERT(nvarchar(200), i.[Product_key]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Product_key], [Serial_no], [Lic_Key], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Product_key] = i.[Product_key] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Product_key], [Serial_no], [Lic_Key], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Product_key] = i.[Product_key] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt007')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt007];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt007]
ON [dbo].[Mrkt007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt007', 'INSERT', CONVERT(nvarchar(200), i.[div_off_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_off_code], [div_off_name], [mob_no], [div_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_off_code] = i.[div_off_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt007', 'DELETE', CONVERT(nvarchar(200), d.[div_off_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_off_code], [div_off_name], [mob_no], [div_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_off_code] = d.[div_off_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt007', 'UPDATE', CONVERT(nvarchar(200), i.[div_off_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_off_code], [div_off_name], [mob_no], [div_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_off_code] = i.[div_off_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_off_code], [div_off_name], [mob_no], [div_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_off_code] = i.[div_off_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt008')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt008];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt008]
ON [dbo].[Mrkt008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt008', 'INSERT', CONVERT(nvarchar(200), i.[sales_man_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sales_man_code], [sales_man_name], [div_code], [mob_no], [sales_man_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [sales_man_code] = i.[sales_man_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt008', 'DELETE', CONVERT(nvarchar(200), d.[sales_man_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [sales_man_code], [sales_man_name], [div_code], [mob_no], [sales_man_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [sales_man_code] = d.[sales_man_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt008', 'UPDATE', CONVERT(nvarchar(200), i.[sales_man_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sales_man_code], [sales_man_name], [div_code], [mob_no], [sales_man_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [sales_man_code] = i.[sales_man_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [sales_man_code], [sales_man_name], [div_code], [mob_no], [sales_man_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [sales_man_code] = i.[sales_man_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt009')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt009];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt009]
ON [dbo].[Mrkt009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt009', 'INSERT', CONVERT(nvarchar(200), i.[area_off_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [area_off_code], [area_off_name], [sales_code], [mob_no], [area_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [area_off_code] = i.[area_off_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt009', 'DELETE', CONVERT(nvarchar(200), d.[area_off_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [area_off_code], [area_off_name], [sales_code], [mob_no], [area_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [area_off_code] = d.[area_off_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt009', 'UPDATE', CONVERT(nvarchar(200), i.[area_off_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [area_off_code], [area_off_name], [sales_code], [mob_no], [area_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [area_off_code] = i.[area_off_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [area_off_code], [area_off_name], [sales_code], [mob_no], [area_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [area_off_code] = i.[area_off_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt010')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt010];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt010]
ON [dbo].[Mrkt010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt010', 'INSERT', CONVERT(nvarchar(200), i.[soff_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [soff_code], [soff_name], [area_code], [mob_no], [soff_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [soff_code] = i.[soff_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt010', 'DELETE', CONVERT(nvarchar(200), d.[soff_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [soff_code], [soff_name], [area_code], [mob_no], [soff_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [soff_code] = d.[soff_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt010', 'UPDATE', CONVERT(nvarchar(200), i.[soff_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [soff_code], [soff_name], [area_code], [mob_no], [soff_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [soff_code] = i.[soff_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [soff_code], [soff_name], [area_code], [mob_no], [soff_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [soff_code] = i.[soff_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt011')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt011];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt011]
ON [dbo].[Mrkt011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt011', 'INSERT', CONVERT(nvarchar(200), i.[field_off_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [field_off_code], [field_off_name], [soff_code], [mob_no], [field_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [field_off_code] = i.[field_off_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt011', 'DELETE', CONVERT(nvarchar(200), d.[field_off_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [field_off_code], [field_off_name], [soff_code], [mob_no], [field_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [field_off_code] = d.[field_off_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt011', 'UPDATE', CONVERT(nvarchar(200), i.[field_off_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [field_off_code], [field_off_name], [soff_code], [mob_no], [field_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [field_off_code] = i.[field_off_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [field_off_code], [field_off_name], [soff_code], [mob_no], [field_off_address], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [field_off_code] = i.[field_off_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt012')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt012];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt012]
ON [dbo].[Mrkt012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt012', 'INSERT', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [rout_name], [area_off_code], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt012', 'DELETE', CONVERT(nvarchar(200), d.[rout_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [rout_id], [rout_name], [area_off_code], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [rout_id] = d.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt012', 'UPDATE', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [rout_name], [area_off_code], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [rout_id], [rout_name], [area_off_code], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Mrkt012_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Mrkt012_01')
    DROP TRIGGER [dbo].[trg_Audit_Mrkt012_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_Mrkt012_01]
ON [dbo].[Mrkt012_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt012_01', 'INSERT', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt012_01', 'DELETE', CONVERT(nvarchar(200), d.[rout_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [rout_id] = d.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Mrkt012_01', 'UPDATE', CONVERT(nvarchar(200), i.[rout_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [rout_id], [city_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [rout_id] = i.[rout_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst002')
    DROP TRIGGER [dbo].[trg_Audit_mst002];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst002]
ON [dbo].[mst002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst002', 'INSERT', CONVERT(nvarchar(200), i.[grp_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [grp_name], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst002', 'DELETE', CONVERT(nvarchar(200), d.[grp_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [grp_name], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [grp_code] = d.[grp_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst002', 'UPDATE', CONVERT(nvarchar(200), i.[grp_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [grp_name], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [grp_code], [mg_code], [grp_name], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst003')
    DROP TRIGGER [dbo].[trg_Audit_mst003];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst003]
ON [dbo].[mst003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst003', 'INSERT', CONVERT(nvarchar(200), i.[sg_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sg_name], [sr_no], [show], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [sg_code] = i.[sg_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst003', 'DELETE', CONVERT(nvarchar(200), d.[sg_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sg_name], [sr_no], [show], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [sg_code] = d.[sg_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst003', 'UPDATE', CONVERT(nvarchar(200), i.[sg_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sg_name], [sr_no], [show], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [sg_code] = i.[sg_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [sg_code], [grp_code], [sg_name], [sr_no], [show], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [sg_code] = i.[sg_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst007')
    DROP TRIGGER [dbo].[trg_Audit_mst007];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst007]
ON [dbo].[mst007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst007', 'INSERT', CONVERT(nvarchar(200), i.[mill_type_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_type_code], [mill_type_name], [bill_alias], [bill_copies], [bill_file], [price_id], [issubcidy], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_type_code] = i.[mill_type_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst007', 'DELETE', CONVERT(nvarchar(200), d.[mill_type_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_type_code], [mill_type_name], [bill_alias], [bill_copies], [bill_file], [price_id], [issubcidy], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_type_code] = d.[mill_type_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst007', 'UPDATE', CONVERT(nvarchar(200), i.[mill_type_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_type_code], [mill_type_name], [bill_alias], [bill_copies], [bill_file], [price_id], [issubcidy], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_type_code] = i.[mill_type_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_type_code], [mill_type_name], [bill_alias], [bill_copies], [bill_file], [price_id], [issubcidy], [gwn_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_type_code] = i.[mill_type_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst008')
    DROP TRIGGER [dbo].[trg_Audit_mst008];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst008]
ON [dbo].[mst008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008', 'INSERT', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [is_brok], [mill_grp_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008', 'DELETE', CONVERT(nvarchar(200), d.[mill_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [is_brok], [mill_grp_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_code] = d.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008', 'UPDATE', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [is_brok], [mill_grp_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [stax], [edu_cess], [sec_edu_cess], [higher_edu_cess], [less_for_exmill], [is_brok], [mill_grp_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst008_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst008_01')
    DROP TRIGGER [dbo].[trg_Audit_mst008_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst008_01]
ON [dbo].[mst008_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008_01', 'INSERT', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [from_dt], [com_rate], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008_01', 'DELETE', CONVERT(nvarchar(200), d.[mill_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [from_dt], [com_rate], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_code] = d.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008_01', 'UPDATE', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [from_dt], [com_rate], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [from_dt], [com_rate], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst008_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst008_02')
    DROP TRIGGER [dbo].[trg_Audit_mst008_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst008_02]
ON [dbo].[mst008_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008_02', 'INSERT', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [accode], [broker_dt], [broker_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008_02', 'DELETE', CONVERT(nvarchar(200), d.[mill_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [accode], [broker_dt], [broker_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_code] = d.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst008_02', 'UPDATE', CONVERT(nvarchar(200), i.[mill_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [accode], [broker_dt], [broker_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mill_code], [firm_id], [accode], [broker_dt], [broker_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [mill_code] = i.[mill_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst009')
    DROP TRIGGER [dbo].[trg_Audit_mst009];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst009]
ON [dbo].[mst009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst009', 'INSERT', CONVERT(nvarchar(200), i.[yarn_type_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [yarn_type_name], [stax], [os_tax], [grp_code], [acc_code], [tech_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [lbt], [isNego], [hsn], [catid] FROM inserted WHERE [yarn_type_code] = i.[yarn_type_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst009', 'DELETE', CONVERT(nvarchar(200), d.[yarn_type_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [yarn_type_name], [stax], [os_tax], [grp_code], [acc_code], [tech_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [lbt], [isNego], [hsn], [catid] FROM deleted WHERE [yarn_type_code] = d.[yarn_type_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst009', 'UPDATE', CONVERT(nvarchar(200), i.[yarn_type_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [yarn_type_name], [stax], [os_tax], [grp_code], [acc_code], [tech_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [lbt], [isNego], [hsn], [catid] FROM deleted WHERE [yarn_type_code] = i.[yarn_type_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [yarn_type_code], [yarn_type_name], [stax], [os_tax], [grp_code], [acc_code], [tech_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [lbt], [isNego], [hsn], [catid] FROM inserted WHERE [yarn_type_code] = i.[yarn_type_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst009_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst009_01')
    DROP TRIGGER [dbo].[trg_Audit_mst009_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst009_01]
ON [dbo].[mst009_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst009_01', 'INSERT', CONVERT(nvarchar(200), i.[eff_date]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [eff_date], [GSTUR], [yarn_type_code], [stax], [os_tax], [Sch_Name], [Sch_Id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [sgst], [cgst], [taxtype] FROM inserted WHERE [eff_date] = i.[eff_date] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst009_01', 'DELETE', CONVERT(nvarchar(200), d.[eff_date]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [eff_date], [GSTUR], [yarn_type_code], [stax], [os_tax], [Sch_Name], [Sch_Id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [sgst], [cgst], [taxtype] FROM deleted WHERE [eff_date] = d.[eff_date] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst009_01', 'UPDATE', CONVERT(nvarchar(200), i.[eff_date]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [eff_date], [GSTUR], [yarn_type_code], [stax], [os_tax], [Sch_Name], [Sch_Id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [sgst], [cgst], [taxtype] FROM deleted WHERE [eff_date] = i.[eff_date] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [eff_date], [GSTUR], [yarn_type_code], [stax], [os_tax], [Sch_Name], [Sch_Id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [sgst], [cgst], [taxtype] FROM inserted WHERE [eff_date] = i.[eff_date] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst010')
    DROP TRIGGER [dbo].[trg_Audit_mst010];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst010]
ON [dbo].[mst010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010', 'INSERT', CONVERT(nvarchar(200), i.[prod_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [prod_code], [prod_alias], [yarn_type_id], [mfgr], [unit_id_pack], [pack], [Case_qty], [unit_id_stock], [stock_pack], [Order_on], [Order_Qty], [Min_res_Qty], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [status] FROM inserted WHERE [prod_code] = i.[prod_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010', 'DELETE', CONVERT(nvarchar(200), d.[prod_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [prod_code], [prod_alias], [yarn_type_id], [mfgr], [unit_id_pack], [pack], [Case_qty], [unit_id_stock], [stock_pack], [Order_on], [Order_Qty], [Min_res_Qty], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [status] FROM deleted WHERE [prod_code] = d.[prod_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010', 'UPDATE', CONVERT(nvarchar(200), i.[prod_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [prod_code], [prod_alias], [yarn_type_id], [mfgr], [unit_id_pack], [pack], [Case_qty], [unit_id_stock], [stock_pack], [Order_on], [Order_Qty], [Min_res_Qty], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [status] FROM deleted WHERE [prod_code] = i.[prod_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [prod_code], [prod_alias], [yarn_type_id], [mfgr], [unit_id_pack], [pack], [Case_qty], [unit_id_stock], [stock_pack], [Order_on], [Order_Qty], [Min_res_Qty], [wh_credit_rate], [wh_cash_rate], [RL_Credit_rate], [RL_Cash_rate], [MRP], [Pur_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [status] FROM inserted WHERE [prod_code] = i.[prod_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst010_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst010_01')
    DROP TRIGGER [dbo].[trg_Audit_mst010_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst010_01]
ON [dbo].[mst010_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010_01', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [Div_id], [bill_type], [prod_code], [gwn_code], [mfd_date], [exp_date], [batch_no], [CFTL], [case_qty], [Qty], [Rate], [Amount], [mrp], [sale_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010_01', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [Div_id], [bill_type], [prod_code], [gwn_code], [mfd_date], [exp_date], [batch_no], [CFTL], [case_qty], [Qty], [Rate], [Amount], [mrp], [sale_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010_01', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [Div_id], [bill_type], [prod_code], [gwn_code], [mfd_date], [exp_date], [batch_no], [CFTL], [case_qty], [Qty], [Rate], [Amount], [mrp], [sale_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [Div_id], [bill_type], [prod_code], [gwn_code], [mfd_date], [exp_date], [batch_no], [CFTL], [case_qty], [Qty], [Rate], [Amount], [mrp], [sale_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst010_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst010_02')
    DROP TRIGGER [dbo].[trg_Audit_mst010_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst010_02]
ON [dbo].[mst010_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010_02', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010_02', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst010_02', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011')
    DROP TRIGGER [dbo].[trg_Audit_mst011];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011]
ON [dbo].[mst011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011', 'INSERT', CONVERT(nvarchar(200), i.[accId]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [accId], [acc_code], [Acc_name], [acc_alias], [city_code], [sg_code], [active_in_due], [is_own_firm], [is_credit_limit], [credit_limit], [credit_limit_days], [division], [comm_rate], [BillWise_Pay], [BillWise_Rec], [Party_Type], [active_in_brokbill], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [w_mfms_id], [r_mfms_id], [frt_per_case], [acc_gstn], [GSTUR], [acc_hsn], [sec7ofigst], [tcsApplicable], [TDS_194Q] FROM inserted WHERE [accId] = i.[accId] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011', 'DELETE', CONVERT(nvarchar(200), d.[accId]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [accId], [acc_code], [Acc_name], [acc_alias], [city_code], [sg_code], [active_in_due], [is_own_firm], [is_credit_limit], [credit_limit], [credit_limit_days], [division], [comm_rate], [BillWise_Pay], [BillWise_Rec], [Party_Type], [active_in_brokbill], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [w_mfms_id], [r_mfms_id], [frt_per_case], [acc_gstn], [GSTUR], [acc_hsn], [sec7ofigst], [tcsApplicable], [TDS_194Q] FROM deleted WHERE [accId] = d.[accId] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011', 'UPDATE', CONVERT(nvarchar(200), i.[accId]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [accId], [acc_code], [Acc_name], [acc_alias], [city_code], [sg_code], [active_in_due], [is_own_firm], [is_credit_limit], [credit_limit], [credit_limit_days], [division], [comm_rate], [BillWise_Pay], [BillWise_Rec], [Party_Type], [active_in_brokbill], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [w_mfms_id], [r_mfms_id], [frt_per_case], [acc_gstn], [GSTUR], [acc_hsn], [sec7ofigst], [tcsApplicable], [TDS_194Q] FROM deleted WHERE [accId] = i.[accId] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [accId], [acc_code], [Acc_name], [acc_alias], [city_code], [sg_code], [active_in_due], [is_own_firm], [is_credit_limit], [credit_limit], [credit_limit_days], [division], [comm_rate], [BillWise_Pay], [BillWise_Rec], [Party_Type], [active_in_brokbill], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [w_mfms_id], [r_mfms_id], [frt_per_case], [acc_gstn], [GSTUR], [acc_hsn], [sec7ofigst], [tcsApplicable], [TDS_194Q] FROM inserted WHERE [accId] = i.[accId] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_01')
    DROP TRIGGER [dbo].[trg_Audit_mst011_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_01]
ON [dbo].[mst011_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_01', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [acc_address], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [import_lic_no], [stax_lic_no], [range], [division], [acc_city_code], [acc_address2], [acc_city_code2], [fert_lic_no], [seeds_lic_no], [pest_lic_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [fert_lic_date], [pest_lic_date], [seeds_lic_date], [accId] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_01', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [acc_address], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [import_lic_no], [stax_lic_no], [range], [division], [acc_city_code], [acc_address2], [acc_city_code2], [fert_lic_no], [seeds_lic_no], [pest_lic_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [fert_lic_date], [pest_lic_date], [seeds_lic_date], [accId] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_01', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [acc_address], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [import_lic_no], [stax_lic_no], [range], [division], [acc_city_code], [acc_address2], [acc_city_code2], [fert_lic_no], [seeds_lic_no], [pest_lic_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [fert_lic_date], [pest_lic_date], [seeds_lic_date], [accId] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [acc_address], [contact_person], [contact_designation], [off_tel_no], [off_fax_no], [mobile_no], [email_id], [website], [cst_no], [lst_no], [pan_no], [ecc_no], [export_lic_no], [import_lic_no], [stax_lic_no], [range], [division], [acc_city_code], [acc_address2], [acc_city_code2], [fert_lic_no], [seeds_lic_no], [pest_lic_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [fert_lic_date], [pest_lic_date], [seeds_lic_date], [accId] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_02')
    DROP TRIGGER [dbo].[trg_Audit_mst011_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_02]
ON [dbo].[mst011_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_02', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [dramt], [cramt], [ID], [CLAMT], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_02', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [dramt], [cramt], [ID], [CLAMT], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_02', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [dramt], [cramt], [ID], [CLAMT], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [dramt], [cramt], [ID], [CLAMT], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_03')
    DROP TRIGGER [dbo].[trg_Audit_mst011_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_03]
ON [dbo].[mst011_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_03', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [BANK_ADDRESS], [Credit_limit], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_03', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [BANK_ADDRESS], [Credit_limit], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_03', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [BANK_ADDRESS], [Credit_limit], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [bank_name], [rep_name], [bank_acc_no], [bank_phone_no], [RTGS_CODE], [BANK_BRANCH], [BANK_ADDRESS], [Credit_limit], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_04')
    DROP TRIGGER [dbo].[trg_Audit_mst011_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_04]
ON [dbo].[mst011_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_04', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [bill_type], [acc_code], [dramt], [cramt], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_04', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [bill_type], [acc_code], [dramt], [cramt], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_04', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [bill_type], [acc_code], [dramt], [cramt], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [bill_type], [acc_code], [dramt], [cramt], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_05] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_05')
    DROP TRIGGER [dbo].[trg_Audit_mst011_05];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_05]
ON [dbo].[mst011_05]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_05', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [depr_Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_05', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [depr_Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_05', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [depr_Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [depr_Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_06')
    DROP TRIGGER [dbo].[trg_Audit_mst011_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_06]
ON [dbo].[mst011_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_06', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_06', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_06', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [prod_code], [Rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [accId] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_07] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_07')
    DROP TRIGGER [dbo].[trg_Audit_mst011_07];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_07]
ON [dbo].[mst011_07]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_07', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [accID] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_07', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [accID] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_07', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [accID] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [div_id], [Balance], [accID] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_08] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_08')
    DROP TRIGGER [dbo].[trg_Audit_mst011_08];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_08]
ON [dbo].[mst011_08]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_08', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_08', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_08', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_09] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_09')
    DROP TRIGGER [dbo].[trg_Audit_mst011_09];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_09]
ON [dbo].[mst011_09]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_09', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [regDate], [regtype], [gstin], [regId] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_09', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [regDate], [regtype], [gstin], [regId] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_09', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [regDate], [regtype], [gstin], [regId] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [regDate], [regtype], [gstin], [regId] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst011_21] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst011_21')
    DROP TRIGGER [dbo].[trg_Audit_mst011_21];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst011_21]
ON [dbo].[mst011_21]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_21', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [turnover], [purTurnOver], [tds_applicable], [tcs_applicable] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_21', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [turnover], [purTurnOver], [tds_applicable], [tcs_applicable] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst011_21', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [turnover], [purTurnOver], [tds_applicable], [tcs_applicable] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [acc_code], [turnover], [purTurnOver], [tds_applicable], [tcs_applicable] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst012')
    DROP TRIGGER [dbo].[trg_Audit_mst012];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst012]
ON [dbo].[mst012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst012', 'INSERT', CONVERT(nvarchar(200), i.[unit_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [unit_code], [unit_name], [uom_code], [pack], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code], [uqc] FROM inserted WHERE [unit_code] = i.[unit_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst012', 'DELETE', CONVERT(nvarchar(200), d.[unit_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [unit_code], [unit_name], [uom_code], [pack], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code], [uqc] FROM deleted WHERE [unit_code] = d.[unit_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst012', 'UPDATE', CONVERT(nvarchar(200), i.[unit_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [unit_code], [unit_name], [uom_code], [pack], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code], [uqc] FROM deleted WHERE [unit_code] = i.[unit_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [unit_code], [unit_name], [uom_code], [pack], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code], [uqc] FROM inserted WHERE [unit_code] = i.[unit_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst013] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst013')
    DROP TRIGGER [dbo].[trg_Audit_mst013];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst013]
ON [dbo].[mst013]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst013', 'INSERT', CONVERT(nvarchar(200), i.[mfg_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mfg_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code] FROM inserted WHERE [mfg_code] = i.[mfg_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst013', 'DELETE', CONVERT(nvarchar(200), d.[mfg_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [mfg_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code] FROM deleted WHERE [mfg_code] = d.[mfg_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst013', 'UPDATE', CONVERT(nvarchar(200), i.[mfg_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [mfg_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code] FROM deleted WHERE [mfg_code] = i.[mfg_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [mfg_code], [mfg_name], [mgf_alias], [mfg_address], [mfg_phno], [mfg_email], [mfg_website], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_code] FROM inserted WHERE [mfg_code] = i.[mfg_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst014] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst014')
    DROP TRIGGER [dbo].[trg_Audit_mst014];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst014]
ON [dbo].[mst014]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst014', 'INSERT', CONVERT(nvarchar(200), i.[gwn_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_name], [gwn_place_id], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [show_for_bank], [Gwn_alias], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pinCode], [state_code], [city] FROM inserted WHERE [gwn_code] = i.[gwn_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst014', 'DELETE', CONVERT(nvarchar(200), d.[gwn_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_name], [gwn_place_id], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [show_for_bank], [Gwn_alias], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pinCode], [state_code], [city] FROM deleted WHERE [gwn_code] = d.[gwn_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst014', 'UPDATE', CONVERT(nvarchar(200), i.[gwn_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_name], [gwn_place_id], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [show_for_bank], [Gwn_alias], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pinCode], [state_code], [city] FROM deleted WHERE [gwn_code] = i.[gwn_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [gwn_code], [gwn_name], [gwn_place_id], [gwn_address], [gwn_contact_person], [gwn_phno], [gwn_mono], [show_for_bank], [Gwn_alias], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pinCode], [state_code], [city] FROM inserted WHERE [gwn_code] = i.[gwn_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst015] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst015')
    DROP TRIGGER [dbo].[trg_Audit_mst015];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst015]
ON [dbo].[mst015]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst015', 'INSERT', CONVERT(nvarchar(200), i.[count_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [count_code], [count_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [count_code] = i.[count_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst015', 'DELETE', CONVERT(nvarchar(200), d.[count_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [count_code], [count_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [count_code] = d.[count_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst015', 'UPDATE', CONVERT(nvarchar(200), i.[count_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [count_code], [count_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [count_code] = i.[count_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [count_code], [count_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [count_code] = i.[count_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst016] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst016')
    DROP TRIGGER [dbo].[trg_Audit_mst016];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst016]
ON [dbo].[mst016]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst016', 'INSERT', CONVERT(nvarchar(200), i.[trans_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [trans_code], [trans_name], [trans_address], [trans_phno], [trans_nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [trans_code] = i.[trans_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst016', 'DELETE', CONVERT(nvarchar(200), d.[trans_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [trans_code], [trans_name], [trans_address], [trans_phno], [trans_nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [trans_code] = d.[trans_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst016', 'UPDATE', CONVERT(nvarchar(200), i.[trans_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [trans_code], [trans_name], [trans_address], [trans_phno], [trans_nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [trans_code] = i.[trans_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [trans_code], [trans_name], [trans_address], [trans_phno], [trans_nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [trans_code] = i.[trans_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst017] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst017')
    DROP TRIGGER [dbo].[trg_Audit_mst017];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst017]
ON [dbo].[mst017]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst017', 'INSERT', CONVERT(nvarchar(200), i.[uom_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [uom_code], [uom_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [uom_code] = i.[uom_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst017', 'DELETE', CONVERT(nvarchar(200), d.[uom_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [uom_code], [uom_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [uom_code] = d.[uom_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst017', 'UPDATE', CONVERT(nvarchar(200), i.[uom_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [uom_code], [uom_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [uom_code] = i.[uom_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [uom_code], [uom_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [uom_code] = i.[uom_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst019] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst019')
    DROP TRIGGER [dbo].[trg_Audit_mst019];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst019]
ON [dbo].[mst019]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst019', 'INSERT', CONVERT(nvarchar(200), i.[grp_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [grp_code], [grp_name], [grp_alias], [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [cftl], [batch_no], [exp_date], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [GST], [hsn], [cmp_gst] FROM inserted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst019', 'DELETE', CONVERT(nvarchar(200), d.[grp_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [grp_code], [grp_name], [grp_alias], [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [cftl], [batch_no], [exp_date], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [GST], [hsn], [cmp_gst] FROM deleted WHERE [grp_code] = d.[grp_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst019', 'UPDATE', CONVERT(nvarchar(200), i.[grp_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [grp_code], [grp_name], [grp_alias], [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [cftl], [batch_no], [exp_date], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [GST], [hsn], [cmp_gst] FROM deleted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [grp_code], [grp_name], [grp_alias], [sl_code], [pur_code], [tsl_code], [tpur_code], [stk_code], [cftl], [batch_no], [exp_date], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [GST], [hsn], [cmp_gst] FROM inserted WHERE [grp_code] = i.[grp_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst020] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst020')
    DROP TRIGGER [dbo].[trg_Audit_mst020];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst020]
ON [dbo].[mst020]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst020', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [accode], [broker_dt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst020', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [accode], [broker_dt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst020', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [accode], [broker_dt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [accode], [broker_dt], [stax], [edu_cess], [hig_edu_cess], [sec_edu_cess], [tds], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst020_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst020_01')
    DROP TRIGGER [dbo].[trg_Audit_mst020_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst020_01]
ON [dbo].[mst020_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst020_01', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [bro_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst020_01', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [bro_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst020_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [bro_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [mill_id], [bro_rate], [brokerage_on], [rate_on], [subid], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst024] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst024')
    DROP TRIGGER [dbo].[trg_Audit_mst024];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst024]
ON [dbo].[mst024]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst024', 'INSERT', CONVERT(nvarchar(200), i.[Mill_grp_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [Mill_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Mill_grp_id] = i.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst024', 'DELETE', CONVERT(nvarchar(200), d.[Mill_grp_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [Mill_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Mill_grp_id] = d.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst024', 'UPDATE', CONVERT(nvarchar(200), i.[Mill_grp_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [Mill_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Mill_grp_id] = i.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Mill_grp_id], [Mill_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Mill_grp_id] = i.[Mill_grp_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst025] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst025')
    DROP TRIGGER [dbo].[trg_Audit_mst025];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst025]
ON [dbo].[mst025]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst025', 'INSERT', CONVERT(nvarchar(200), i.[dbtr_grp_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [dbtr_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst025', 'DELETE', CONVERT(nvarchar(200), d.[dbtr_grp_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [dbtr_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [dbtr_grp_code] = d.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst025', 'UPDATE', CONVERT(nvarchar(200), i.[dbtr_grp_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [dbtr_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [dbtr_grp_name], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst025_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst025_01')
    DROP TRIGGER [dbo].[trg_Audit_mst025_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst025_01]
ON [dbo].[mst025_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst025_01', 'INSERT', CONVERT(nvarchar(200), i.[dbtr_grp_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [acc_code], [SubId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst025_01', 'DELETE', CONVERT(nvarchar(200), d.[dbtr_grp_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [acc_code], [SubId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [dbtr_grp_code] = d.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst025_01', 'UPDATE', CONVERT(nvarchar(200), i.[dbtr_grp_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [acc_code], [SubId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [dbtr_grp_code], [acc_code], [SubId], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [dbtr_grp_code] = i.[dbtr_grp_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst026] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst026')
    DROP TRIGGER [dbo].[trg_Audit_mst026];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst026]
ON [dbo].[mst026]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst026', 'INSERT', CONVERT(nvarchar(200), i.[code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [code], [name], [hacc], [security], [vatacc], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [code] = i.[code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst026', 'DELETE', CONVERT(nvarchar(200), d.[code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [code], [name], [hacc], [security], [vatacc], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [code] = d.[code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst026', 'UPDATE', CONVERT(nvarchar(200), i.[code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [code], [name], [hacc], [security], [vatacc], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [code] = i.[code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [code], [name], [hacc], [security], [vatacc], [id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [code] = i.[code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst027] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst027')
    DROP TRIGGER [dbo].[trg_Audit_mst027];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst027]
ON [dbo].[mst027]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst027', 'INSERT', CONVERT(nvarchar(200), i.[branch_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [branch_id], [branch_name], [acc_code], [ifsc_code], [phone_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [branch_id] = i.[branch_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst027', 'DELETE', CONVERT(nvarchar(200), d.[branch_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [branch_id], [branch_name], [acc_code], [ifsc_code], [phone_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [branch_id] = d.[branch_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst027', 'UPDATE', CONVERT(nvarchar(200), i.[branch_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [branch_id], [branch_name], [acc_code], [ifsc_code], [phone_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [branch_id] = i.[branch_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [branch_id], [branch_name], [acc_code], [ifsc_code], [phone_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [branch_id] = i.[branch_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst028] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst028')
    DROP TRIGGER [dbo].[trg_Audit_mst028];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst028]
ON [dbo].[mst028]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst028', 'INSERT', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst028', 'DELETE', CONVERT(nvarchar(200), d.[acc_code]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id] FROM deleted WHERE [acc_code] = d.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst028', 'UPDATE', CONVERT(nvarchar(200), i.[acc_code]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id] FROM deleted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [acc_code], [firm_id] FROM inserted WHERE [acc_code] = i.[acc_code] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst029] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst029')
    DROP TRIGGER [dbo].[trg_Audit_mst029];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst029]
ON [dbo].[mst029]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst029', 'INSERT', CONVERT(nvarchar(200), i.[catid]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [catid], [cat_name] FROM inserted WHERE [catid] = i.[catid] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst029', 'DELETE', CONVERT(nvarchar(200), d.[catid]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [catid], [cat_name] FROM deleted WHERE [catid] = d.[catid] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst029', 'UPDATE', CONVERT(nvarchar(200), i.[catid]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [catid], [cat_name] FROM deleted WHERE [catid] = i.[catid] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [catid], [cat_name] FROM inserted WHERE [catid] = i.[catid] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [mst200] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_mst200')
    DROP TRIGGER [dbo].[trg_Audit_mst200];
GO
CREATE TRIGGER [dbo].[trg_Audit_mst200]
ON [dbo].[mst200]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst200', 'INSERT', CONVERT(nvarchar(200), i.[dt]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dt], [userid] FROM inserted WHERE [dt] = i.[dt] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst200', 'DELETE', CONVERT(nvarchar(200), d.[dt]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [dt], [userid] FROM deleted WHERE [dt] = d.[dt] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'mst200', 'UPDATE', CONVERT(nvarchar(200), i.[dt]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [dt], [userid] FROM deleted WHERE [dt] = i.[dt] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [dt], [userid] FROM inserted WHERE [dt] = i.[dt] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur001')
    DROP TRIGGER [dbo].[trg_Audit_pur001];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur001]
ON [dbo].[pur001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur001', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_date], [order_no], [order_type], [acc_Code], [acc_Order_No], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [Canceled], [Incl_Tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur001', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_date], [order_no], [order_type], [acc_Code], [acc_Order_No], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [Canceled], [Incl_Tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur001', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_date], [order_no], [order_type], [acc_Code], [acc_Order_No], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [Canceled], [Incl_Tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_date], [order_no], [order_type], [acc_Code], [acc_Order_No], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [cc_to], [Attention], [Conveyed_to], [Taxes], [Terms], [Canceled], [Incl_Tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur001_01')
    DROP TRIGGER [dbo].[trg_Audit_pur001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur001_01]
ON [dbo].[pur001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur001_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [purch_Qty], [cancel_Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pur_rate], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur001_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [purch_Qty], [cancel_Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pur_rate], [vchdetlId] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur001_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [purch_Qty], [cancel_Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pur_rate], [vchdetlId] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [purch_Qty], [cancel_Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [pur_rate], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur002')
    DROP TRIGGER [dbo].[trg_Audit_pur002];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur002]
ON [dbo].[pur002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Dc_no], [dc_Date], [acc_code], [transport], [arrival_date], [lr_no], [lr_date], [freight_amount], [octroi], [Unloading_charges], [other_charges], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Dc_no], [dc_Date], [acc_code], [transport], [arrival_date], [lr_no], [lr_date], [freight_amount], [octroi], [Unloading_charges], [other_charges], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Dc_no], [dc_Date], [acc_code], [transport], [arrival_date], [lr_no], [lr_date], [freight_amount], [octroi], [Unloading_charges], [other_charges], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Dc_no], [dc_Date], [acc_code], [transport], [arrival_date], [lr_no], [lr_date], [freight_amount], [octroi], [Unloading_charges], [other_charges], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur002_01')
    DROP TRIGGER [dbo].[trg_Audit_pur002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur002_01]
ON [dbo].[pur002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [amount], [purch_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [amount], [purch_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [amount], [purch_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [dc_detl_Id], [sale_detl_id], [amount], [purch_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur002_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur002_02')
    DROP TRIGGER [dbo].[trg_Audit_pur002_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur002_02]
ON [dbo].[pur002_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur002_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur002_03')
    DROP TRIGGER [dbo].[trg_Audit_pur002_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur002_03]
ON [dbo].[pur002_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur002_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [Case_Qty], [bn_pur_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur003')
    DROP TRIGGER [dbo].[trg_Audit_pur003];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur003]
ON [dbo].[pur003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [bill_no], [bill_date], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [withtod], [lbt_No], [catid], [taxType], [rcm], [GSTUR], [totalCess], [cash_suppl_pinCode], [cash_suppl_state], [tcsamt], [tds_assValue], [tds_rate], [tds_amt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [bill_no], [bill_date], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [withtod], [lbt_No], [catid], [taxType], [rcm], [GSTUR], [totalCess], [cash_suppl_pinCode], [cash_suppl_state], [tcsamt], [tds_assValue], [tds_rate], [tds_amt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [bill_no], [bill_date], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [withtod], [lbt_No], [catid], [taxType], [rcm], [GSTUR], [totalCess], [cash_suppl_pinCode], [cash_suppl_state], [tcsamt], [tds_assValue], [tds_rate], [tds_amt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [bill_no], [bill_date], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [withtod], [lbt_No], [catid], [taxType], [rcm], [GSTUR], [totalCess], [cash_suppl_pinCode], [cash_suppl_state], [tcsamt], [tds_assValue], [tds_rate], [tds_amt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur003_01')
    DROP TRIGGER [dbo].[trg_Audit_pur003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur003_01]
ON [dbo].[pur003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [Accepted], [order_detl_id], [in_detl_id], [sale_Detl_id], [sr_no], [rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId], [sgstrate], [cgstRate], [igstrate], [sgst], [cgst], [igst], [Cess] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [Accepted], [order_detl_id], [in_detl_id], [sale_Detl_id], [sr_no], [rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId], [sgstrate], [cgstRate], [igstrate], [sgst], [cgst], [igst], [Cess] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [Accepted], [order_detl_id], [in_detl_id], [sale_Detl_id], [sr_no], [rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId], [sgstrate], [cgstRate], [igstrate], [sgst], [cgst], [igst], [Cess] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Purch_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [Accepted], [order_detl_id], [in_detl_id], [sale_Detl_id], [sr_no], [rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [schemeColor], [schemetilldate], [vchdetlId], [sgstrate], [cgstRate], [igstrate], [sgst], [cgst], [igst], [Cess] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur003_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur003_02')
    DROP TRIGGER [dbo].[trg_Audit_pur003_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur003_02]
ON [dbo].[pur003_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur003_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur003_03')
    DROP TRIGGER [dbo].[trg_Audit_pur003_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur003_03]
ON [dbo].[pur003_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur003_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur003_04')
    DROP TRIGGER [dbo].[trg_Audit_pur003_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur003_04]
ON [dbo].[pur003_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur003_05] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur003_05')
    DROP TRIGGER [dbo].[trg_Audit_pur003_05];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur003_05]
ON [dbo].[pur003_05]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_05', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [bs_id], [taxableAmt], [sgstrate], [sgstamt], [cgstrate], [cgstamt], [igstrate], [igstamt], [TotalAmt], [bskeyId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_05', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [bs_id], [taxableAmt], [sgstrate], [sgstamt], [cgstrate], [cgstamt], [igstrate], [igstamt], [TotalAmt], [bskeyId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur003_05', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [bs_id], [taxableAmt], [sgstrate], [sgstamt], [cgstrate], [cgstamt], [igstrate], [igstamt], [TotalAmt], [bskeyId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [bs_id], [taxableAmt], [sgstrate], [sgstamt], [cgstrate], [cgstamt], [igstrate], [igstamt], [TotalAmt], [bskeyId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur004')
    DROP TRIGGER [dbo].[trg_Audit_pur004];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur004]
ON [dbo].[pur004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [DeliveryAt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [DeliveryAt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [DeliveryAt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [DeliveryAt], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [cr_note_no], [cr_note_date], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur004_01')
    DROP TRIGGER [dbo].[trg_Audit_pur004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur004_01]
ON [dbo].[pur004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur004_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur004_02')
    DROP TRIGGER [dbo].[trg_Audit_pur004_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur004_02]
ON [dbo].[pur004_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur004_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur004_03')
    DROP TRIGGER [dbo].[trg_Audit_pur004_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur004_03]
ON [dbo].[pur004_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [mrp], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [mrp], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [mrp], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [mrp], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur004_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur004_04')
    DROP TRIGGER [dbo].[trg_Audit_pur004_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur004_04]
ON [dbo].[pur004_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchGwnId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchGwnId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur004_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchGwnId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchGwnId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur007')
    DROP TRIGGER [dbo].[trg_Audit_pur007];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur007]
ON [dbo].[pur007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur007', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [bill_no], [bill_Date], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur007', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [bill_no], [bill_Date], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur007', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [bill_no], [bill_Date], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [bill_no], [bill_Date], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur007_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur007_01')
    DROP TRIGGER [dbo].[trg_Audit_pur007_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur007_01]
ON [dbo].[pur007_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur007_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur007_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur007_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchDetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur008] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur008')
    DROP TRIGGER [dbo].[trg_Audit_pur008];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur008]
ON [dbo].[pur008]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur008', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur008', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur008', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur009')
    DROP TRIGGER [dbo].[trg_Audit_pur009];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur009]
ON [dbo].[pur009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur009', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur009', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur009', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [pur999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_pur999')
    DROP TRIGGER [dbo].[trg_Audit_pur999];
GO
CREATE TRIGGER [dbo].[trg_Audit_pur999]
ON [dbo].[pur999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur999', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [bill_type], [bill_no], [acc_code], [bill_amt], [left_amt], [linked_amt], [due_date], [broker_code], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [billId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur999', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [bill_type], [bill_no], [acc_code], [bill_amt], [left_amt], [linked_amt], [due_date], [broker_code], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [billId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'pur999', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [bill_type], [bill_no], [acc_code], [bill_amt], [left_amt], [linked_amt], [due_date], [broker_code], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [billId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [bill_type], [bill_no], [acc_code], [bill_amt], [left_amt], [linked_amt], [due_date], [broker_code], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [billId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [reco999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_reco999')
    DROP TRIGGER [dbo].[trg_Audit_reco999];
GO
CREATE TRIGGER [dbo].[trg_Audit_reco999]
ON [dbo].[reco999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'reco999', 'INSERT', CONVERT(nvarchar(200), i.[vch_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [vch_id], [div_id], [vch_type], [vch_no], [vch_date], [acc_code], [nar], [Dramt], [Cramt], [ref_code], [ac_dt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [RecoId] FROM inserted WHERE [vch_id] = i.[vch_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'reco999', 'DELETE', CONVERT(nvarchar(200), d.[vch_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [vch_id], [div_id], [vch_type], [vch_no], [vch_date], [acc_code], [nar], [Dramt], [Cramt], [ref_code], [ac_dt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [RecoId] FROM deleted WHERE [vch_id] = d.[vch_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'reco999', 'UPDATE', CONVERT(nvarchar(200), i.[vch_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [vch_id], [div_id], [vch_type], [vch_no], [vch_date], [acc_code], [nar], [Dramt], [Cramt], [ref_code], [ac_dt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [RecoId] FROM deleted WHERE [vch_id] = i.[vch_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [vch_id], [div_id], [vch_type], [vch_no], [vch_date], [acc_code], [nar], [Dramt], [Cramt], [ref_code], [ac_dt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [RecoId] FROM inserted WHERE [vch_id] = i.[vch_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales001')
    DROP TRIGGER [dbo].[trg_Audit_sales001];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales001]
ON [dbo].[sales001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales001', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_no], [order_type], [order_date], [acc_Code], [acc_Order_No], [acc_order_date], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [field_off_code], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [quot_head_id], [disc_rate] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales001', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_no], [order_type], [order_date], [acc_Code], [acc_Order_No], [acc_order_date], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [field_off_code], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [quot_head_id], [disc_rate] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales001', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_no], [order_type], [order_date], [acc_Code], [acc_Order_No], [acc_order_date], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [field_off_code], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [quot_head_id], [disc_rate] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [order_no], [order_type], [order_date], [acc_Code], [acc_Order_No], [acc_order_date], [Broker_Code], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [field_off_code], [rate_tos], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [quot_head_id], [disc_rate] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales001_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales001_01')
    DROP TRIGGER [dbo].[trg_Audit_sales001_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales001_01]
ON [dbo].[sales001_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales001_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales001_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate], [vchdetlId] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales001_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate], [vchdetlId] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [disc_rate], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales002] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales002')
    DROP TRIGGER [dbo].[trg_Audit_sales002];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales002]
ON [dbo].[sales002]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [rate_tos], [acc_code], [transport], [lr_no], [lr_date], [DeliveryAt], [freight_amount], [octroi], [Loading_charges], [other_charges], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar], [Catid], [transportvehno] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [rate_tos], [acc_code], [transport], [lr_no], [lr_date], [DeliveryAt], [freight_amount], [octroi], [Loading_charges], [other_charges], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar], [Catid], [transportvehno] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [rate_tos], [acc_code], [transport], [lr_no], [lr_date], [DeliveryAt], [freight_amount], [octroi], [Loading_charges], [other_charges], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar], [Catid], [transportvehno] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [rate_tos], [acc_code], [transport], [lr_no], [lr_date], [DeliveryAt], [freight_amount], [octroi], [Loading_charges], [other_charges], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [nar], [Catid], [transportvehno] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales002_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales002_01')
    DROP TRIGGER [dbo].[trg_Audit_sales002_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales002_01]
ON [dbo].[sales002_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [in_detl_id], [pur_detl_id], [amount], [Sale_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [in_detl_id], [pur_detl_id], [amount], [Sale_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [in_detl_id], [pur_detl_id], [amount], [Sale_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [case_Qty], [prod_qty], [Rate], [Rate_per], [mrp], [cftl], [Detl_id], [sr_no], [userId], [userDt], [Accepted], [Order_detl_id], [in_detl_id], [pur_detl_id], [amount], [Sale_qty], [incl_tax], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales002_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales002_02')
    DROP TRIGGER [dbo].[trg_Audit_sales002_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales002_02]
ON [dbo].[sales002_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_sl_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales002_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales002_03')
    DROP TRIGGER [dbo].[trg_Audit_sales002_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales002_03]
ON [dbo].[sales002_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [Case_Qty], [bn_sl_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales002_03_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales002_03_01')
    DROP TRIGGER [dbo].[trg_Audit_sales002_03_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales002_03_01]
ON [dbo].[sales002_03_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_03_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [sl_qty] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_03_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [sl_qty] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales002_03_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [sl_qty] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [sl_qty] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003')
    DROP TRIGGER [dbo].[trg_Audit_sales003];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003]
ON [dbo].[sales003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_date], [vch_no], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bk_no], [ch_no], [bill_no], [rate_tos], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [to_bill_type], [catid], [taxtype], [GSTUR], [lr_no], [lr_date], [eWayBillNo], [eWayBillDate], [eWayValidDate], [transporterId], [transportDistance], [cash_suppl_pinCode], [transportvehno], [prodDescription], [irn_no], [vch_ref], [tcsamt], [tcsrate], [bill_amt], [tcsAVAlue], [shippingAddress] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_date], [vch_no], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bk_no], [ch_no], [bill_no], [rate_tos], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [to_bill_type], [catid], [taxtype], [GSTUR], [lr_no], [lr_date], [eWayBillNo], [eWayBillDate], [eWayValidDate], [transporterId], [transportDistance], [cash_suppl_pinCode], [transportvehno], [prodDescription], [irn_no], [vch_ref], [tcsamt], [tcsrate], [bill_amt], [tcsAVAlue], [shippingAddress] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_date], [vch_no], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bk_no], [ch_no], [bill_no], [rate_tos], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [to_bill_type], [catid], [taxtype], [GSTUR], [lr_no], [lr_date], [eWayBillNo], [eWayBillDate], [eWayValidDate], [transporterId], [transportDistance], [cash_suppl_pinCode], [transportvehno], [prodDescription], [irn_no], [vch_ref], [tcsamt], [tcsrate], [bill_amt], [tcsAVAlue], [shippingAddress] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [grp_code], [tos], [vch_date], [vch_no], [Party_type], [cr_days], [Acc_code], [Transport], [DeliveryAt], [Due_date], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [bk_no], [ch_no], [bill_no], [rate_tos], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [mfms_id], [to_bill_type], [catid], [taxtype], [GSTUR], [lr_no], [lr_date], [eWayBillNo], [eWayBillDate], [eWayValidDate], [transporterId], [transportDistance], [cash_suppl_pinCode], [transportvehno], [prodDescription], [irn_no], [vch_ref], [tcsamt], [tcsrate], [bill_amt], [tcsAVAlue], [shippingAddress] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_01')
    DROP TRIGGER [dbo].[trg_Audit_sales003_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_01]
ON [dbo].[sales003_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Free_qty], [Rate_per], [Rate], [net_rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [Order_detl_id], [out_detl_id], [pur_detl_id], [sr_no], [Rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [price], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [prodDescription] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Free_qty], [Rate_per], [Rate], [net_rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [Order_detl_id], [out_detl_id], [pur_detl_id], [sr_no], [Rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [price], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [prodDescription] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Free_qty], [Rate_per], [Rate], [net_rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [Order_detl_id], [out_detl_id], [pur_detl_id], [sr_no], [Rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [price], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [prodDescription] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Free_qty], [Rate_per], [Rate], [net_rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [Order_detl_id], [out_detl_id], [pur_detl_id], [sr_no], [Rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [price], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [prodDescription] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_02')
    DROP TRIGGER [dbo].[trg_Audit_sales003_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_02]
ON [dbo].[sales003_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [gwn_rtn_Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_03')
    DROP TRIGGER [dbo].[trg_Audit_sales003_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_03]
ON [dbo].[sales003_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [mrp], [Qty], [case_qty], [bn_rtn_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [cftl], [prod_code], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_03_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_03_01')
    DROP TRIGGER [dbo].[trg_Audit_sales003_03_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_03_01]
ON [dbo].[sales003_03_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_03_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [rtn_qty] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_03_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [rtn_qty] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_03_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [rtn_qty] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [batch_no], [exp_date], [mfd_date], [prod_code], [qty], [rtn_qty] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_04')
    DROP TRIGGER [dbo].[trg_Audit_sales003_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_04]
ON [dbo].[sales003_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_05] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_05')
    DROP TRIGGER [dbo].[trg_Audit_sales003_05];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_05]
ON [dbo].[sales003_05]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_05', 'INSERT', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [detl_id], [linked_amt], [inv_detl_id], [recid] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_05', 'DELETE', CONVERT(nvarchar(200), d.[Head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Head_id], [detl_id], [linked_amt], [inv_detl_id], [recid] FROM deleted WHERE [Head_id] = d.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_05', 'UPDATE', CONVERT(nvarchar(200), i.[Head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Head_id], [detl_id], [linked_amt], [inv_detl_id], [recid] FROM deleted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Head_id], [detl_id], [linked_amt], [inv_detl_id], [recid] FROM inserted WHERE [Head_id] = i.[Head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_05_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_05_01')
    DROP TRIGGER [dbo].[trg_Audit_sales003_05_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_05_01]
ON [dbo].[sales003_05_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_05_01', 'INSERT', CONVERT(nvarchar(200), i.[inv_detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [inv_detl_id], [hsn_code], [taxableamt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [detl_id], [rec_detl_id], [rcmid] FROM inserted WHERE [inv_detl_id] = i.[inv_detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_05_01', 'DELETE', CONVERT(nvarchar(200), d.[inv_detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [inv_detl_id], [hsn_code], [taxableamt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [detl_id], [rec_detl_id], [rcmid] FROM deleted WHERE [inv_detl_id] = d.[inv_detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_05_01', 'UPDATE', CONVERT(nvarchar(200), i.[inv_detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [inv_detl_id], [hsn_code], [taxableamt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [detl_id], [rec_detl_id], [rcmid] FROM deleted WHERE [inv_detl_id] = i.[inv_detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [inv_detl_id], [hsn_code], [taxableamt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [detl_id], [rec_detl_id], [rcmid] FROM inserted WHERE [inv_detl_id] = i.[inv_detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales003_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales003_06')
    DROP TRIGGER [dbo].[trg_Audit_sales003_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales003_06]
ON [dbo].[sales003_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_06', 'INSERT', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_06', 'DELETE', CONVERT(nvarchar(200), d.[irnId]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = d.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales003_06', 'UPDATE', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales004] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales004')
    DROP TRIGGER [dbo].[trg_Audit_sales004];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales004]
ON [dbo].[sales004]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_type], [vch_date], [vch_no], [Party_type], [Acc_code], [Transport], [Gross_amt], [Debit_amt], [tax_Amt], [Rebet], [pf_charges], [freight], [Rnd_amt], [Net_Amt], [linked_amt], [Against_form], [Form_no], [under_form], [under_form_no], [Broker_code], [Cash_Suppl_name], [Cash_Suppl_city], [Cash_Suppl_Tin], [nar], [field_off_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [catid], [taxtype], [GSTUR], [bill_no], [bill_date], [cash_suppl_pinCode], [cash_suppl_state], [irn_no], [vch_ref] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales004_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales004_01')
    DROP TRIGGER [dbo].[trg_Audit_sales004_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales004_01]
ON [dbo].[sales004_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [pur_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [pur_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [pur_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [mrp], [case_Qty], [prod_qty], [Rate_per], [Rate], [Gross_amt], [Disc_per], [Disc_Rate], [Disc_Amt], [spc_Disc], [Sale_Amt], [debit_Amt], [Tax_Rate], [Tax_Amt], [Rebet], [net_Amt], [Detl_id], [userId], [userDt], [Accepted], [out_detl_id], [in_detl_id], [pur_detl_id], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales004_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales004_02')
    DROP TRIGGER [dbo].[trg_Audit_sales004_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales004_02]
ON [dbo].[sales004_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_02', 'INSERT', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_02', 'DELETE', CONVERT(nvarchar(200), d.[Detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM deleted WHERE [Detl_id] = d.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_02', 'UPDATE', CONVERT(nvarchar(200), i.[Detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM deleted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Detl_id], [gwn_code], [Case_Qty], [Qty], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchGwnId] FROM inserted WHERE [Detl_id] = i.[Detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales004_03] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales004_03')
    DROP TRIGGER [dbo].[trg_Audit_sales004_03];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales004_03]
ON [dbo].[sales004_03]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_03', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_03', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_03', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [gwn_code], [sr_no], [batch_no], [exp_date], [mfd_date], [Qty], [case_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [prod_code], [cftl], [mrp], [vchBatchId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales004_04] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales004_04')
    DROP TRIGGER [dbo].[trg_Audit_sales004_04];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales004_04]
ON [dbo].[sales004_04]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_04', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_04', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_04', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [product], [Qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales004_06] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales004_06')
    DROP TRIGGER [dbo].[trg_Audit_sales004_06];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales004_06]
ON [dbo].[sales004_06]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_06', 'INSERT', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_06', 'DELETE', CONVERT(nvarchar(200), d.[irnId]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = d.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales004_06', 'UPDATE', CONVERT(nvarchar(200), i.[irnId]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM deleted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [irnId], [head_id], [irn], [cancelDt], [cancelReason], [AckNo], [AckDate], [SignedInvoice], [SignedQRCode] FROM inserted WHERE [irnId] = i.[irnId] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Sales007] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Sales007')
    DROP TRIGGER [dbo].[trg_Audit_Sales007];
GO
CREATE TRIGGER [dbo].[trg_Audit_Sales007]
ON [dbo].[Sales007]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Sales007', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [Nar], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [Discount], [GrossAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [ref_code], [rnd_off], [gstur] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Sales007', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [Nar], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [Discount], [GrossAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [ref_code], [rnd_off], [gstur] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Sales007', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [Nar], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [Discount], [GrossAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [ref_code], [rnd_off], [gstur] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [vch_Date], [vch_no], [Acc_code], [Nar], [Class_Id], [NetAmt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [Discount], [GrossAmt], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst], [ref_code], [rnd_off], [gstur] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Sales007_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Sales007_01')
    DROP TRIGGER [dbo].[trg_Audit_Sales007_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_Sales007_01]
ON [dbo].[Sales007_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Sales007_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Sales007_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Sales007_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [GrossAmt], [tax_code], [TaxableAmt], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [sr_no], [descr], [cost_id], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId], [sgstrate], [cgstrate], [igstrate], [sgst], [cgst], [igst] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales007_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales007_02')
    DROP TRIGGER [dbo].[trg_Audit_sales007_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales007_02]
ON [dbo].[sales007_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales007_02', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [DescrGoods], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [prod_code], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales007_02', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [DescrGoods], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [prod_code], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales007_02', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [DescrGoods], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [prod_code], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [DescrGoods], [goods_height], [goods_width], [goods_size], [qty], [rate], [amount], [prod_code], [sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales009] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales009')
    DROP TRIGGER [dbo].[trg_Audit_sales009];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales009]
ON [dbo].[sales009]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales009', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales009', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales009', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales010] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales010')
    DROP TRIGGER [dbo].[trg_Audit_sales010];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales010]
ON [dbo].[sales010]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales010', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales010', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales010', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [vch_no], [date], [form_type], [form_no], [acc_code], [p_form], [p_to], [pkgs], [amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales011] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales011')
    DROP TRIGGER [dbo].[trg_Audit_sales011];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales011]
ON [dbo].[sales011]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales011', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [Amount], [rec_amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales011', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [Amount], [rec_amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales011', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [Amount], [rec_amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [Amount], [rec_amt], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales011_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales011_01')
    DROP TRIGGER [dbo].[trg_Audit_sales011_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales011_01]
ON [dbo].[sales011_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales011_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [nar], [amount], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [bill_no], [bill_date], [rec_amt], [tax_code], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [vchdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales011_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [nar], [amount], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [bill_no], [bill_date], [rec_amt], [tax_code], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [vchdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales011_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [nar], [amount], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [bill_no], [bill_date], [rec_amt], [tax_code], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [vchdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [Acc_code], [nar], [amount], [Sr_no], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [bill_no], [bill_date], [rec_amt], [tax_code], [tax_amt], [eduCess_amt], [hEduCess_amt], [Total_amt], [vchdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales012] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales012')
    DROP TRIGGER [dbo].[trg_Audit_sales012];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales012]
ON [dbo].[sales012]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [vch_Date], [vch_no], [Acc_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales012_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales012_01')
    DROP TRIGGER [dbo].[trg_Audit_sales012_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales012_01]
ON [dbo].[sales012_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012_01', 'INSERT', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_no], [bill_date], [amount], [admited_amt], [dis_allowed], [pending], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012_01', 'DELETE', CONVERT(nvarchar(200), d.[detl_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_no], [bill_date], [amount], [admited_amt], [dis_allowed], [pending], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [detl_id] = d.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012_01', 'UPDATE', CONVERT(nvarchar(200), i.[detl_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_no], [bill_date], [amount], [admited_amt], [dis_allowed], [pending], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [detl_id], [head_id], [bill_div_id], [bill_no], [bill_date], [amount], [admited_amt], [dis_allowed], [pending], [nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [detl_id] = i.[detl_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales012_02] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales012_02')
    DROP TRIGGER [dbo].[trg_Audit_sales012_02];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales012_02]
ON [dbo].[sales012_02]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012_02', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012_02', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales012_02', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [sr_no], [acc_code], [ref_code], [Debit], [Credit], [Nar], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchAccId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales013] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales013')
    DROP TRIGGER [dbo].[trg_Audit_sales013];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales013]
ON [dbo].[sales013]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales013', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [quot_no], [quot_date], [acc_Code], [Indent_No], [Indent_date], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [rate_tos], [disc_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [customer_name], [customer_address] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales013', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [quot_no], [quot_date], [acc_Code], [Indent_No], [Indent_date], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [rate_tos], [disc_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [customer_name], [customer_address] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales013', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [quot_no], [quot_date], [acc_Code], [Indent_No], [Indent_date], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [rate_tos], [disc_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [customer_name], [customer_address] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [quot_no], [quot_date], [acc_Code], [Indent_No], [Indent_date], [Against], [Transporter], [Delivery_Place], [Delivery_Period], [Remark], [deliverymode], [Canceled], [Incl_Tax], [rate_tos], [disc_rate], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [customer_name], [customer_address] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales013_01] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales013_01')
    DROP TRIGGER [dbo].[trg_Audit_sales013_01];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales013_01]
ON [dbo].[sales013_01]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales013_01', 'INSERT', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [disc_rate], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales013_01', 'DELETE', CONVERT(nvarchar(200), d.[head_Id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [disc_rate], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [head_Id] = d.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales013_01', 'UPDATE', CONVERT(nvarchar(200), i.[head_Id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [disc_rate], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM deleted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_Id], [prod_code], [cftl], [CaseQty], [prod_qty], [Rate], [Rate_per], [disc_rate], [Amount], [Detl_id], [Sale_Qty], [sr_no], [Cancel_qty], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [vchdetlId] FROM inserted WHERE [head_Id] = i.[head_Id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sales999] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sales999')
    DROP TRIGGER [dbo].[trg_Audit_sales999];
GO
CREATE TRIGGER [dbo].[trg_Audit_sales999]
ON [dbo].[sales999]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales999', 'INSERT', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [bill_no], [bill_Date], [acc_code], [bill_amt], [linked_amt], [Left_amt], [due_date], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [BillId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales999', 'DELETE', CONVERT(nvarchar(200), d.[head_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [bill_no], [bill_Date], [acc_code], [bill_amt], [linked_amt], [Left_amt], [due_date], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [BillId] FROM deleted WHERE [head_id] = d.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sales999', 'UPDATE', CONVERT(nvarchar(200), i.[head_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [bill_no], [bill_Date], [acc_code], [bill_amt], [linked_amt], [Left_amt], [due_date], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [BillId] FROM deleted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [head_id], [div_id], [bill_type], [bill_no], [bill_Date], [acc_code], [bill_amt], [linked_amt], [Left_amt], [due_date], [prod_code], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [BillId] FROM inserted WHERE [head_id] = i.[head_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sys001] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sys001')
    DROP TRIGGER [dbo].[trg_Audit_sys001];
GO
CREATE TRIGGER [dbo].[trg_Audit_sys001]
ON [dbo].[sys001]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys001', 'INSERT', CONVERT(nvarchar(200), i.[id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [id], [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [clacc_type], [pur_dbNote_code], [pur_rebet_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [StockTrs_code], [rdlpath], [Trading_Type], [dr_int_rate], [cr_int_rate], [Roundingoff], [RoundingMidPoint], [show_calender], [SalesInclVat], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isNegociable], [RateNegociable], [RateIndc], [sgstcode], [cgstcode], [igstcode], [sac_code], [sac_gst], [SGSTRCMCODE], [CGSTRCMCODE], [IGSTRCMCODE], [GSTRCMCODE], [cesscode], [ItcNEligible], [tcs_reccode], [tcs_paycode], [tcsLimit], [tcsRate], [tcsRate2], [tcsOn], [tds_payable], [tdsLimit], [tdsRate] FROM inserted WHERE [id] = i.[id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys001', 'DELETE', CONVERT(nvarchar(200), d.[id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [id], [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [clacc_type], [pur_dbNote_code], [pur_rebet_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [StockTrs_code], [rdlpath], [Trading_Type], [dr_int_rate], [cr_int_rate], [Roundingoff], [RoundingMidPoint], [show_calender], [SalesInclVat], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isNegociable], [RateNegociable], [RateIndc], [sgstcode], [cgstcode], [igstcode], [sac_code], [sac_gst], [SGSTRCMCODE], [CGSTRCMCODE], [IGSTRCMCODE], [GSTRCMCODE], [cesscode], [ItcNEligible], [tcs_reccode], [tcs_paycode], [tcsLimit], [tcsRate], [tcsRate2], [tcsOn], [tds_payable], [tdsLimit], [tdsRate] FROM deleted WHERE [id] = d.[id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys001', 'UPDATE', CONVERT(nvarchar(200), i.[id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [id], [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [clacc_type], [pur_dbNote_code], [pur_rebet_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [StockTrs_code], [rdlpath], [Trading_Type], [dr_int_rate], [cr_int_rate], [Roundingoff], [RoundingMidPoint], [show_calender], [SalesInclVat], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isNegociable], [RateNegociable], [RateIndc], [sgstcode], [cgstcode], [igstcode], [sac_code], [sac_gst], [SGSTRCMCODE], [CGSTRCMCODE], [IGSTRCMCODE], [GSTRCMCODE], [cesscode], [ItcNEligible], [tcs_reccode], [tcs_paycode], [tcsLimit], [tcsRate], [tcsRate2], [tcsOn], [tds_payable], [tdsLimit], [tdsRate] FROM deleted WHERE [id] = i.[id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [id], [Local_tax_code], [cst_tax_code], [roundoff_code], [depr_code], [clacc_type], [pur_dbNote_code], [pur_rebet_code], [pur_pfc_code], [pur_freight_code], [sale_dbNote_Code], [sale_rebet_code], [sale_pfc_code], [sale_freight_code], [StockTrs_code], [rdlpath], [Trading_Type], [dr_int_rate], [cr_int_rate], [Roundingoff], [RoundingMidPoint], [show_calender], [SalesInclVat], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt], [isNegociable], [RateNegociable], [RateIndc], [sgstcode], [cgstcode], [igstcode], [sac_code], [sac_gst], [SGSTRCMCODE], [CGSTRCMCODE], [IGSTRCMCODE], [GSTRCMCODE], [cesscode], [ItcNEligible], [tcs_reccode], [tcs_paycode], [tcsLimit], [tcsRate], [tcsRate2], [tcsOn], [tds_payable], [tdsLimit], [tdsRate] FROM inserted WHERE [id] = i.[id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sys003] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sys003')
    DROP TRIGGER [dbo].[trg_Audit_sys003];
GO
CREATE TRIGGER [dbo].[trg_Audit_sys003]
ON [dbo].[sys003]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys003', 'INSERT', CONVERT(nvarchar(200), i.[tds_from_date]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [tds_from_date], [tds_to_date], [tds_id], [tds_on], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [tds_from_date] = i.[tds_from_date] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys003', 'DELETE', CONVERT(nvarchar(200), d.[tds_from_date]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [tds_from_date], [tds_to_date], [tds_id], [tds_on], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [tds_from_date] = d.[tds_from_date] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys003', 'UPDATE', CONVERT(nvarchar(200), i.[tds_from_date]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [tds_from_date], [tds_to_date], [tds_id], [tds_on], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [tds_from_date] = i.[tds_from_date] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [tds_from_date], [tds_to_date], [tds_id], [tds_on], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [tds_from_date] = i.[tds_from_date] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [sys005] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_sys005')
    DROP TRIGGER [dbo].[trg_Audit_sys005];
GO
CREATE TRIGGER [dbo].[trg_Audit_sys005]
ON [dbo].[sys005]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys005', 'INSERT', CONVERT(nvarchar(200), i.[Client_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Client_id], [bill_type], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Client_id] = i.[Client_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys005', 'DELETE', CONVERT(nvarchar(200), d.[Client_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [Client_id], [bill_type], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Client_id] = d.[Client_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'sys005', 'UPDATE', CONVERT(nvarchar(200), i.[Client_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [Client_id], [bill_type], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM deleted WHERE [Client_id] = i.[Client_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [Client_id], [bill_type], [CreatedUser], [ModifiedUser], [CreatedDt], [ModifiedDt] FROM inserted WHERE [Client_id] = i.[Client_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [Trans1] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_Trans1')
    DROP TRIGGER [dbo].[trg_Audit_Trans1];
GO
CREATE TRIGGER [dbo].[trg_Audit_Trans1]
ON [dbo].[Trans1]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Trans1', 'INSERT', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code], [qty], [Value], [ExciseAmt], [trans1ID], [julyQty], [julyValue], [julycgst], [julyigst], [AugustQty], [AugustValue], [Augustcgst], [Augustigst], [SeptemberQty], [SeptemberValue], [Septembercgst], [Septemberigst], [OctoberQty], [OctoberValue], [Octobercgst], [Octoberigst], [novemberQty], [novemberValue], [novembercgst], [novemberigst], [decemberQty], [decemberValue], [decembercgst], [decemberigst] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Trans1', 'DELETE', CONVERT(nvarchar(200), d.[div_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code], [qty], [Value], [ExciseAmt], [trans1ID], [julyQty], [julyValue], [julycgst], [julyigst], [AugustQty], [AugustValue], [Augustcgst], [Augustigst], [SeptemberQty], [SeptemberValue], [Septembercgst], [Septemberigst], [OctoberQty], [OctoberValue], [Octobercgst], [Octoberigst], [novemberQty], [novemberValue], [novembercgst], [novemberigst], [decemberQty], [decemberValue], [decembercgst], [decemberigst] FROM deleted WHERE [div_id] = d.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'Trans1', 'UPDATE', CONVERT(nvarchar(200), i.[div_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code], [qty], [Value], [ExciseAmt], [trans1ID], [julyQty], [julyValue], [julycgst], [julyigst], [AugustQty], [AugustValue], [Augustcgst], [Augustigst], [SeptemberQty], [SeptemberValue], [Septembercgst], [Septemberigst], [OctoberQty], [OctoberValue], [Octobercgst], [Octoberigst], [novemberQty], [novemberValue], [novembercgst], [novemberigst], [decemberQty], [decemberValue], [decembercgst], [decemberigst] FROM deleted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [div_id], [prod_code], [qty], [Value], [ExciseAmt], [trans1ID], [julyQty], [julyValue], [julycgst], [julyigst], [AugustQty], [AugustValue], [Augustcgst], [Augustigst], [SeptemberQty], [SeptemberValue], [Septembercgst], [Septemberigst], [OctoberQty], [OctoberValue], [Octobercgst], [Octoberigst], [novemberQty], [novemberValue], [novembercgst], [novemberigst], [decemberQty], [decemberValue], [decembercgst], [decemberigst] FROM inserted WHERE [div_id] = i.[div_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

-- ===== Audit trigger for [uqcmaster] =====
IF EXISTS (SELECT 1 FROM sys.triggers WHERE name = 'trg_Audit_uqcmaster')
    DROP TRIGGER [dbo].[trg_Audit_uqcmaster];
GO
CREATE TRIGGER [dbo].[trg_Audit_uqcmaster]
ON [dbo].[uqcmaster]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @op varchar(10);
    DECLARE @changedBy nvarchar(200);
    SET @changedBy = NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(200), CONVERT(varchar(128), CONTEXT_INFO())))), '');
    IF @changedBy IS NULL SET @changedBy = SUSER_SNAME();
    DECLARE @now datetime;
    SET @now = GETDATE();

    -- INSERTED
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'uqcmaster', 'INSERT', CONVERT(nvarchar(200), i.[uqc_id]), @changedBy, @now, NULL, x.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [uqc_id], [uqc] FROM inserted WHERE [uqc_id] = i.[uqc_id] FOR XML PATH('row'), TYPE) AS NewXml) x;
    END

    -- DELETE
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'uqcmaster', 'DELETE', CONVERT(nvarchar(200), d.[uqc_id]), @changedBy, @now, x.OldXml, NULL
        FROM deleted d
        CROSS APPLY (SELECT (SELECT [uqc_id], [uqc] FROM deleted WHERE [uqc_id] = d.[uqc_id] FOR XML PATH('row'), TYPE) AS OldXml) x;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.Audit_Log (TableName, Operation, KeyValue, ChangedBy, ChangedAt, OldValues, NewValues)
        SELECT 'uqcmaster', 'UPDATE', CONVERT(nvarchar(200), i.[uqc_id]), @changedBy, @now, xo.OldXml, xn.NewXml
        FROM inserted i
        CROSS APPLY (SELECT (SELECT [uqc_id], [uqc] FROM deleted WHERE [uqc_id] = i.[uqc_id] FOR XML PATH('row'), TYPE) AS OldXml) xo
        CROSS APPLY (SELECT (SELECT [uqc_id], [uqc] FROM inserted WHERE [uqc_id] = i.[uqc_id] FOR XML PATH('row'), TYPE) AS NewXml) xn;
    END
END
GO

/* Total tables with audit triggers: 338 */
