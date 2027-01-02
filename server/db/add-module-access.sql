-- BizNex ERP — Top-Level Module Access Control (Per User / Role)
CREATE TABLE IF NOT EXISTS "UserModuleAccess" (
    "AccessID"     SERIAL PRIMARY KEY,
    "RoleID"       INTEGER REFERENCES "Roles"("RoleID") ON DELETE SET NULL,
    "UserID"       INTEGER NOT NULL REFERENCES "Users"("UserID") ON DELETE CASCADE,
    "ModuleKey"    VARCHAR(30) NOT NULL,
    "HasAccess"    BOOLEAN NOT NULL DEFAULT TRUE,
    "ModifiedDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    CONSTRAINT "UQ_UserModuleAccess_User_Module" UNIQUE ("UserID", "ModuleKey")
);
