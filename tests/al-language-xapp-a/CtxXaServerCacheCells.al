// The tables and reads of "LT CTX Server Cache Tests" (99504): which read at company open can the server data cache answer.
// One table per cell, so that no cell sees what another cell left in the cache. The comment on a table is the name of its cell.
// Read through "LT CTX XA State" (ops PE:n = the earlier read of cell n, PL:n = the later read, PG:n = an UpdLock FindSet).
// A_NO_CN
table 197000 "LT CTX SC 001"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_IE
table 197001 "LT CTX SC 002"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_GT
table 197002 "LT CTX SC 003"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_GM
table 197003 "LT CTX SC 004"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_FF
table 197004 "LT CTX SC 005"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_FL
table 197005 "LT CTX SC 006"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_FD
table 197006 "LT CTX SC 007"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_FN
table 197007 "LT CTX SC 008"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_NO_FS
table 197008 "LT CTX SC 009"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_CN
table 197009 "LT CTX SC 010"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_IE
table 197010 "LT CTX SC 011"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_GT
table 197011 "LT CTX SC 012"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_GM
table 197012 "LT CTX SC 013"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_FF
table 197013 "LT CTX SC 014"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_FL
table 197014 "LT CTX SC 015"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_FD
table 197015 "LT CTX SC 016"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_FN
table 197016 "LT CTX SC 017"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_CN_FS
table 197017 "LT CTX SC 018"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_CN
table 197018 "LT CTX SC 019"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_IE
table 197019 "LT CTX SC 020"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_GT
table 197020 "LT CTX SC 021"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_GM
table 197021 "LT CTX SC 022"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_FF
table 197022 "LT CTX SC 023"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_FL
table 197023 "LT CTX SC 024"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_FD
table 197024 "LT CTX SC 025"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_FN
table 197025 "LT CTX SC 026"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_IE_FS
table 197026 "LT CTX SC 027"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_CN
table 197027 "LT CTX SC 028"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_IE
table 197028 "LT CTX SC 029"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_GT
table 197029 "LT CTX SC 030"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_GM
table 197030 "LT CTX SC 031"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_FF
table 197031 "LT CTX SC 032"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_FL
table 197032 "LT CTX SC 033"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_FD
table 197033 "LT CTX SC 034"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_FN
table 197034 "LT CTX SC 035"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GT_FS
table 197035 "LT CTX SC 036"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_CN
table 197036 "LT CTX SC 037"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_IE
table 197037 "LT CTX SC 038"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_GT
table 197038 "LT CTX SC 039"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_GM
table 197039 "LT CTX SC 040"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_FF
table 197040 "LT CTX SC 041"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_FL
table 197041 "LT CTX SC 042"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_FD
table 197042 "LT CTX SC 043"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_FN
table 197043 "LT CTX SC 044"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_GM_FS
table 197044 "LT CTX SC 045"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_CN
table 197045 "LT CTX SC 046"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_IE
table 197046 "LT CTX SC 047"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_GT
table 197047 "LT CTX SC 048"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_GM
table 197048 "LT CTX SC 049"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_FF
table 197049 "LT CTX SC 050"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_FL
table 197050 "LT CTX SC 051"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_FD
table 197051 "LT CTX SC 052"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_FN
table 197052 "LT CTX SC 053"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FF_FS
table 197053 "LT CTX SC 054"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_CN
table 197054 "LT CTX SC 055"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_IE
table 197055 "LT CTX SC 056"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_GT
table 197056 "LT CTX SC 057"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_GM
table 197057 "LT CTX SC 058"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_FF
table 197058 "LT CTX SC 059"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_FL
table 197059 "LT CTX SC 060"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_FD
table 197060 "LT CTX SC 061"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_FN
table 197061 "LT CTX SC 062"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FL_FS
table 197062 "LT CTX SC 063"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_CN
table 197063 "LT CTX SC 064"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_IE
table 197064 "LT CTX SC 065"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_GT
table 197065 "LT CTX SC 066"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_GM
table 197066 "LT CTX SC 067"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_FF
table 197067 "LT CTX SC 068"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_FL
table 197068 "LT CTX SC 069"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_FD
table 197069 "LT CTX SC 070"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_FN
table 197070 "LT CTX SC 071"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FD_FS
table 197071 "LT CTX SC 072"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_CN
table 197072 "LT CTX SC 073"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_IE
table 197073 "LT CTX SC 074"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_GT
table 197074 "LT CTX SC 075"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_GM
table 197075 "LT CTX SC 076"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_FF
table 197076 "LT CTX SC 077"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_FL
table 197077 "LT CTX SC 078"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_FD
table 197078 "LT CTX SC 079"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_FN
table 197079 "LT CTX SC 080"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FN_FS
table 197080 "LT CTX SC 081"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_CN
table 197081 "LT CTX SC 082"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_IE
table 197082 "LT CTX SC 083"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_GT
table 197083 "LT CTX SC 084"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_GM
table 197084 "LT CTX SC 085"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_FF
table 197085 "LT CTX SC 086"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_FL
table 197086 "LT CTX SC 087"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_FD
table 197087 "LT CTX SC 088"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_FN
table 197088 "LT CTX SC 089"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// A_FS_FS
table 197089 "LT CTX SC 090"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_KEEP_CN
table 197090 "LT CTX SC 091"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_KEEP_FF
table 197091 "LT CTX SC 092"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_KEEP_FL
table 197092 "LT CTX SC 093"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_DROP_CN
table 197093 "LT CTX SC 094"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_DROP_FF
table 197094 "LT CTX SC 095"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_DROP_FL
table 197095 "LT CTX SC 096"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_KEY2_CN
table 197096 "LT CTX SC 097"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_KEY2_FF
table 197097 "LT CTX SC 098"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_KEY2_FL
table 197098 "LT CTX SC 099"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_LOADF_CN
table 197099 "LT CTX SC 100"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_LOADF_FF
table 197100 "LT CTX SC 101"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_LOADF_FL
table 197101 "LT CTX SC 102"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_RU_CN
table 197102 "LT CTX SC 103"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_RU_FF
table 197103 "LT CTX SC 104"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_RU_FL
table 197104 "LT CTX SC 105"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_UPDL_CN
table 197105 "LT CTX SC 106"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_UPDL_FF
table 197106 "LT CTX SC 107"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_UPDL_FL
table 197107 "LT CTX SC 108"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_LOCKT_CN
table 197108 "LT CTX SC 109"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_LOCKT_FF
table 197109 "LT CTX SC 110"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_LOCKT_FL
table 197110 "LT CTX SC 111"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_MARK_CN
table 197111 "LT CTX SC 112"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_MARK_FF
table 197112 "LT CTX SC 113"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_MARK_FL
table 197113 "LT CTX SC 114"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_CC_CN
table 197114 "LT CTX SC 115"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_CC_FF
table 197115 "LT CTX SC 116"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_CC_FL
table 197116 "LT CTX SC 117"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_RREF_CN
table 197117 "LT CTX SC 118"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_RREF_FF
table 197118 "LT CTX SC 119"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_RREF_FL
table 197119 "LT CTX SC 120"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_BROWSE_CN
table 197120 "LT CTX SC 121"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_BROWSE_FF
table 197121 "LT CTX SC 122"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_BROWSE_FL
table 197122 "LT CTX SC 123"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_SNAP_CN
table 197123 "LT CTX SC 124"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_SNAP_FF
table 197124 "LT CTX SC 125"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// B_SNAP_FL
table 197125 "LT CTX SC 126"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_KEEP_CN
table 197126 "LT CTX SC 127"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_KEEP_FF
table 197127 "LT CTX SC 128"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_KEEP_FL
table 197128 "LT CTX SC 129"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_DROP_CN
table 197129 "LT CTX SC 130"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_DROP_FF
table 197130 "LT CTX SC 131"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_DROP_FL
table 197131 "LT CTX SC 132"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_KEY2_CN
table 197132 "LT CTX SC 133"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_KEY2_FF
table 197133 "LT CTX SC 134"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_KEY2_FL
table 197134 "LT CTX SC 135"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_LOADF_CN
table 197135 "LT CTX SC 136"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_LOADF_FF
table 197136 "LT CTX SC 137"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_LOADF_FL
table 197137 "LT CTX SC 138"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_RU_CN
table 197138 "LT CTX SC 139"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_RU_FF
table 197139 "LT CTX SC 140"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_RU_FL
table 197140 "LT CTX SC 141"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_UPDL_CN
table 197141 "LT CTX SC 142"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_UPDL_FF
table 197142 "LT CTX SC 143"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_UPDL_FL
table 197143 "LT CTX SC 144"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_LOCKT_CN
table 197144 "LT CTX SC 145"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_LOCKT_FF
table 197145 "LT CTX SC 146"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_LOCKT_FL
table 197146 "LT CTX SC 147"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_MARK_CN
table 197147 "LT CTX SC 148"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_MARK_FF
table 197148 "LT CTX SC 149"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_MARK_FL
table 197149 "LT CTX SC 150"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_CC_CN
table 197150 "LT CTX SC 151"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_CC_FF
table 197151 "LT CTX SC 152"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_CC_FL
table 197152 "LT CTX SC 153"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_RREF_CN
table 197153 "LT CTX SC 154"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_RREF_FF
table 197154 "LT CTX SC 155"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_RREF_FL
table 197155 "LT CTX SC 156"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_BROWSE_CN
table 197156 "LT CTX SC 157"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_BROWSE_FF
table 197157 "LT CTX SC 158"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_BROWSE_FL
table 197158 "LT CTX SC 159"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_SNAP_CN
table 197159 "LT CTX SC 160"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_SNAP_FF
table 197160 "LT CTX SC 161"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// C_SNAP_FL
table 197161 "LT CTX SC 162"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_INS_CN
table 197162 "LT CTX SC 163"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_INS_FF
table 197163 "LT CTX SC 164"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_INS_FL
table 197164 "LT CTX SC 165"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_INS_IE
table 197165 "LT CTX SC 166"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_INS_GT
table 197166 "LT CTX SC 167"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_INS_FS
table 197167 "LT CTX SC 168"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD_CN
table 197168 "LT CTX SC 169"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD_FF
table 197169 "LT CTX SC 170"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD_FL
table 197170 "LT CTX SC 171"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD_IE
table 197171 "LT CTX SC 172"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD_GT
table 197172 "LT CTX SC 173"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD_FS
table 197173 "LT CTX SC 174"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL_CN
table 197174 "LT CTX SC 175"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL_FF
table 197175 "LT CTX SC 176"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL_FL
table 197176 "LT CTX SC 177"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL_IE
table 197177 "LT CTX SC 178"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL_GT
table 197178 "LT CTX SC 179"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL_FS
table 197179 "LT CTX SC 180"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD2_GT
table 197180 "LT CTX SC 181"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_MOD2_CN
table 197181 "LT CTX SC 182"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL2_GT
table 197182 "LT CTX SC 183"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_DEL2_CN
table 197183 "LT CTX SC 184"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY1_CN
table 197184 "LT CTX SC 185"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY2_CN
table 197185 "LT CTX SC 186"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY1_FF
table 197186 "LT CTX SC 187"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY2_FF
table 197187 "LT CTX SC 188"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY1_FL
table 197188 "LT CTX SC 189"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY2_FL
table 197189 "LT CTX SC 190"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY1_IE
table 197190 "LT CTX SC 191"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY2_IE
table 197191 "LT CTX SC 192"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY1_GM
table 197192 "LT CTX SC 193"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY2_GM
table 197193 "LT CTX SC 194"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY1_FS
table 197194 "LT CTX SC 195"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// D_EMPTY2_FS
table 197195 "LT CTX SC 196"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_CN
table 197196 "LT CTX SC 197"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_FF
table 197197 "LT CTX SC 198"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_FL
table 197198 "LT CTX SC 199"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_IE
table 197199 "LT CTX SC 200"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_GT
table 197200 "LT CTX SC 201"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_FS
table 197201 "LT CTX SC 202"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_CN_FF
table 197202 "LT CTX SC 203"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_FD
table 197203 "LT CTX SC 204"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SAME_FS2
table 197204 "LT CTX SC 205"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_CN
table 197205 "LT CTX SC 206"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_FF
table 197206 "LT CTX SC 207"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_FL
table 197207 "LT CTX SC 208"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_IE
table 197208 "LT CTX SC 209"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_GT
table 197209 "LT CTX SC 210"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_FS
table 197210 "LT CTX SC 211"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_CN_FF
table 197211 "LT CTX SC 212"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_FD
table 197212 "LT CTX SC 213"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// E_SESS_FS2
table 197213 "LT CTX SC 214"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_1_CN_NO
table 197214 "LT CTX SC 215"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_1_CN_EQ
table 197215 "LT CTX SC 216"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_1_FF_NO
table 197216 "LT CTX SC 217"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_1_FF_EQ
table 197217 "LT CTX SC 218"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_2_CN_NO
table 197218 "LT CTX SC 219"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_2_CN_EQ
table 197219 "LT CTX SC 220"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_2_FF_NO
table 197220 "LT CTX SC 221"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_2_FF_EQ
table 197221 "LT CTX SC 222"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_50_CN_NO
table 197222 "LT CTX SC 223"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_50_CN_EQ
table 197223 "LT CTX SC 224"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_50_FF_NO
table 197224 "LT CTX SC 225"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_50_FF_EQ
table 197225 "LT CTX SC 226"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_1_CN_NO
table 197226 "LT CTX SC 227"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_1_CN_EQ
table 197227 "LT CTX SC 228"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_1_FF_NO
table 197228 "LT CTX SC 229"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_1_FF_EQ
table 197229 "LT CTX SC 230"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_2_CN_NO
table 197230 "LT CTX SC 231"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_2_CN_EQ
table 197231 "LT CTX SC 232"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_2_FF_NO
table 197232 "LT CTX SC 233"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_2_FF_EQ
table 197233 "LT CTX SC 234"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_50_CN_NO
table 197234 "LT CTX SC 235"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_50_CN_EQ
table 197235 "LT CTX SC 236"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_50_FF_NO
table 197236 "LT CTX SC 237"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_50_FF_EQ
table 197237 "LT CTX SC 238"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_1_CN_NO
table 197238 "LT CTX SC 239"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_1_CN_EQ
table 197239 "LT CTX SC 240"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_1_FF_NO
table 197240 "LT CTX SC 241"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_1_FF_EQ
table 197241 "LT CTX SC 242"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_2_CN_NO
table 197242 "LT CTX SC 243"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_2_CN_EQ
table 197243 "LT CTX SC 244"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_2_FF_NO
table 197244 "LT CTX SC 245"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_2_FF_EQ
table 197245 "LT CTX SC 246"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_50_CN_NO
table 197246 "LT CTX SC 247"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_50_CN_EQ
table 197247 "LT CTX SC 248"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_50_FF_NO
table 197248 "LT CTX SC 249"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_50_FF_EQ
table 197249 "LT CTX SC 250"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_UPDL
table 197250 "LT CTX SC 251"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_SNAP
table 197251 "LT CTX SC 252"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_OPEN_GM
table 197252 "LT CTX SC 253"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_UPDL
table 197253 "LT CTX SC 254"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_SNAP
table 197254 "LT CTX SC 255"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_LOGIN_GM
table 197255 "LT CTX SC 256"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_UPDL
table 197256 "LT CTX SC 257"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_SNAP
table 197257 "LT CTX SC 258"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// F_COMPL_GM
table 197258 "LT CTX SC 259"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// G_LK0
table 197259 "LT CTX SC 260"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// G_LK3
table 197260 "LT CTX SC 261"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_CN
table 197261 "LT CTX SC 262"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_IE
table 197262 "LT CTX SC 263"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_FF
table 197263 "LT CTX SC 264"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_FL
table 197264 "LT CTX SC 265"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_FD
table 197265 "LT CTX SC 266"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_FN
table 197266 "LT CTX SC 267"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_FS
table 197267 "LT CTX SC 268"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FN_GT
table 197268 "LT CTX SC 269"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FS_CN
table 197269 "LT CTX SC 270"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FS_IE
table 197270 "LT CTX SC 271"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FS_FF
table 197271 "LT CTX SC 272"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FS_FS
table 197272 "LT CTX SC 273"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FD_IE
table 197273 "LT CTX SC 274"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_2_FD_FD
table 197274 "LT CTX SC 275"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_CN
table 197275 "LT CTX SC 276"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_IE
table 197276 "LT CTX SC 277"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_FF
table 197277 "LT CTX SC 278"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_FL
table 197278 "LT CTX SC 279"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_FD
table 197279 "LT CTX SC 280"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_FN
table 197280 "LT CTX SC 281"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_FS
table 197281 "LT CTX SC 282"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FN_GT
table 197282 "LT CTX SC 283"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FS_CN
table 197283 "LT CTX SC 284"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FS_IE
table 197284 "LT CTX SC 285"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FS_FF
table 197285 "LT CTX SC 286"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FS_FS
table 197286 "LT CTX SC 287"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FD_IE
table 197287 "LT CTX SC 288"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// H_200_FD_FD
table 197288 "LT CTX SC 289"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterTwoCommits_CN
table 197289 "LT CTX SC 290"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterTwoCommits_IE
table 197290 "LT CTX SC 291"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterTwoCommits_FS
table 197291 "LT CTX SC 292"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterOneCommit_CN
table 197292 "LT CTX SC 293"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterOneCommit_IE
table 197293 "LT CTX SC 294"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterOneCommit_FS
table 197294 "LT CTX SC 295"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterLeftEmpty_CN
table 197295 "LT CTX SC 296"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterLeftEmpty_IE
table 197296 "LT CTX SC 297"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_StarterLeftEmpty_FS
table 197297 "LT CTX SC 298"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_SubscriberCommit_CN
table 197298 "LT CTX SC 299"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_SubscriberCommit_IE
table 197299 "LT CTX SC 300"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_SubscriberCommit_FS
table 197300 "LT CTX SC 301"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_SubscriberNoCommit_CN
table 197301 "LT CTX SC 302"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_SubscriberNoCommit_IE
table 197302 "LT CTX SC 303"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_SubscriberNoCommit_FS
table 197303 "LT CTX SC 304"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_Control_CN
table 197304 "LT CTX SC 305"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_Control_IE
table 197305 "LT CTX SC 306"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_Control_FS
table 197306 "LT CTX SC 307"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// InsDel_Control_NONE
table 197307 "LT CTX SC 308"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

codeunit 197399 "LT CTX XA Cache Ops"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    procedure Seed(N: Integer)
    begin
        case N of
            1:
                S001();
            2:
                S002();
            3:
                S003();
            4:
                S004();
            5:
                S005();
            6:
                S006();
            7:
                S007();
            8:
                S008();
            9:
                S009();
            10:
                S010();
            11:
                S011();
            12:
                S012();
            13:
                S013();
            14:
                S014();
            15:
                S015();
            16:
                S016();
            17:
                S017();
            18:
                S018();
            19:
                S019();
            20:
                S020();
            21:
                S021();
            22:
                S022();
            23:
                S023();
            24:
                S024();
            25:
                S025();
            26:
                S026();
            27:
                S027();
            28:
                S028();
            29:
                S029();
            30:
                S030();
            31:
                S031();
            32:
                S032();
            33:
                S033();
            34:
                S034();
            35:
                S035();
            36:
                S036();
            37:
                S037();
            38:
                S038();
            39:
                S039();
            40:
                S040();
            41:
                S041();
            42:
                S042();
            43:
                S043();
            44:
                S044();
            45:
                S045();
            46:
                S046();
            47:
                S047();
            48:
                S048();
            49:
                S049();
            50:
                S050();
            51:
                S051();
            52:
                S052();
            53:
                S053();
            54:
                S054();
            55:
                S055();
            56:
                S056();
            57:
                S057();
            58:
                S058();
            59:
                S059();
            60:
                S060();
            61:
                S061();
            62:
                S062();
            63:
                S063();
            64:
                S064();
            65:
                S065();
            66:
                S066();
            67:
                S067();
            68:
                S068();
            69:
                S069();
            70:
                S070();
            71:
                S071();
            72:
                S072();
            73:
                S073();
            74:
                S074();
            75:
                S075();
            76:
                S076();
            77:
                S077();
            78:
                S078();
            79:
                S079();
            80:
                S080();
            81:
                S081();
            82:
                S082();
            83:
                S083();
            84:
                S084();
            85:
                S085();
            86:
                S086();
            87:
                S087();
            88:
                S088();
            89:
                S089();
            90:
                S090();
            91:
                S091();
            92:
                S092();
            93:
                S093();
            94:
                S094();
            95:
                S095();
            96:
                S096();
            97:
                S097();
            98:
                S098();
            99:
                S099();
            100:
                S100();
            101:
                S101();
            102:
                S102();
            103:
                S103();
            104:
                S104();
            105:
                S105();
            106:
                S106();
            107:
                S107();
            108:
                S108();
            109:
                S109();
            110:
                S110();
            111:
                S111();
            112:
                S112();
            113:
                S113();
            114:
                S114();
            115:
                S115();
            116:
                S116();
            117:
                S117();
            118:
                S118();
            119:
                S119();
            120:
                S120();
            121:
                S121();
            122:
                S122();
            123:
                S123();
            124:
                S124();
            125:
                S125();
            126:
                S126();
            127:
                S127();
            128:
                S128();
            129:
                S129();
            130:
                S130();
            131:
                S131();
            132:
                S132();
            133:
                S133();
            134:
                S134();
            135:
                S135();
            136:
                S136();
            137:
                S137();
            138:
                S138();
            139:
                S139();
            140:
                S140();
            141:
                S141();
            142:
                S142();
            143:
                S143();
            144:
                S144();
            145:
                S145();
            146:
                S146();
            147:
                S147();
            148:
                S148();
            149:
                S149();
            150:
                S150();
            151:
                S151();
            152:
                S152();
            153:
                S153();
            154:
                S154();
            155:
                S155();
            156:
                S156();
            157:
                S157();
            158:
                S158();
            159:
                S159();
            160:
                S160();
            161:
                S161();
            162:
                S162();
            163:
                S163();
            164:
                S164();
            165:
                S165();
            166:
                S166();
            167:
                S167();
            168:
                S168();
            169:
                S169();
            170:
                S170();
            171:
                S171();
            172:
                S172();
            173:
                S173();
            174:
                S174();
            175:
                S175();
            176:
                S176();
            177:
                S177();
            178:
                S178();
            179:
                S179();
            180:
                S180();
            181:
                S181();
            182:
                S182();
            183:
                S183();
            184:
                S184();
            185:
                S185();
            186:
                S186();
            187:
                S187();
            188:
                S188();
            189:
                S189();
            190:
                S190();
            191:
                S191();
            192:
                S192();
            193:
                S193();
            194:
                S194();
            195:
                S195();
            196:
                S196();
            197:
                S197();
            198:
                S198();
            199:
                S199();
            200:
                S200();
            201:
                S201();
            202:
                S202();
            203:
                S203();
            204:
                S204();
            205:
                S205();
            206:
                S206();
            207:
                S207();
            208:
                S208();
            209:
                S209();
            210:
                S210();
            211:
                S211();
            212:
                S212();
            213:
                S213();
            214:
                S214();
            215:
                S215();
            216:
                S216();
            217:
                S217();
            218:
                S218();
            219:
                S219();
            220:
                S220();
            221:
                S221();
            222:
                S222();
            223:
                S223();
            224:
                S224();
            225:
                S225();
            226:
                S226();
            227:
                S227();
            228:
                S228();
            229:
                S229();
            230:
                S230();
            231:
                S231();
            232:
                S232();
            233:
                S233();
            234:
                S234();
            235:
                S235();
            236:
                S236();
            237:
                S237();
            238:
                S238();
            239:
                S239();
            240:
                S240();
            241:
                S241();
            242:
                S242();
            243:
                S243();
            244:
                S244();
            245:
                S245();
            246:
                S246();
            247:
                S247();
            248:
                S248();
            249:
                S249();
            250:
                S250();
            251:
                S251();
            252:
                S252();
            253:
                S253();
            254:
                S254();
            255:
                S255();
            256:
                S256();
            257:
                S257();
            258:
                S258();
            259:
                S259();
            260:
                S260();
            261:
                S261();
            262:
                S262();
            263:
                S263();
            264:
                S264();
            265:
                S265();
            266:
                S266();
            267:
                S267();
            268:
                S268();
            269:
                S269();
            270:
                S270();
            271:
                S271();
            272:
                S272();
            273:
                S273();
            274:
                S274();
            275:
                S275();
            276:
                S276();
            277:
                S277();
            278:
                S278();
            279:
                S279();
            280:
                S280();
            281:
                S281();
            282:
                S282();
            283:
                S283();
            284:
                S284();
            285:
                S285();
            286:
                S286();
            287:
                S287();
            288:
                S288();
            289:
                S289();
            290:
                S290();
            291:
                S291();
            292:
                S292();
            293:
                S293();
            294:
                S294();
            295:
                S295();
            296:
                S296();
            297:
                S297();
            298:
                S298();
            299:
                S299();
            300:
                S300();
            301:
                S301();
            302:
                S302();
            303:
                S303();
            304:
                S304();
            305:
                S305();
            306:
                S306();
            307:
                S307();
            308:
                S308();
        end;
    end;

    procedure Early(N: Integer; var Res: Text)
    begin
        case N of
            10:
                E010(Res);
            11:
                E011(Res);
            12:
                E012(Res);
            13:
                E013(Res);
            14:
                E014(Res);
            15:
                E015(Res);
            16:
                E016(Res);
            17:
                E017(Res);
            18:
                E018(Res);
            19:
                E019(Res);
            20:
                E020(Res);
            21:
                E021(Res);
            22:
                E022(Res);
            23:
                E023(Res);
            24:
                E024(Res);
            25:
                E025(Res);
            26:
                E026(Res);
            27:
                E027(Res);
            28:
                E028(Res);
            29:
                E029(Res);
            30:
                E030(Res);
            31:
                E031(Res);
            32:
                E032(Res);
            33:
                E033(Res);
            34:
                E034(Res);
            35:
                E035(Res);
            36:
                E036(Res);
            37:
                E037(Res);
            38:
                E038(Res);
            39:
                E039(Res);
            40:
                E040(Res);
            41:
                E041(Res);
            42:
                E042(Res);
            43:
                E043(Res);
            44:
                E044(Res);
            45:
                E045(Res);
            46:
                E046(Res);
            47:
                E047(Res);
            48:
                E048(Res);
            49:
                E049(Res);
            50:
                E050(Res);
            51:
                E051(Res);
            52:
                E052(Res);
            53:
                E053(Res);
            54:
                E054(Res);
            55:
                E055(Res);
            56:
                E056(Res);
            57:
                E057(Res);
            58:
                E058(Res);
            59:
                E059(Res);
            60:
                E060(Res);
            61:
                E061(Res);
            62:
                E062(Res);
            63:
                E063(Res);
            64:
                E064(Res);
            65:
                E065(Res);
            66:
                E066(Res);
            67:
                E067(Res);
            68:
                E068(Res);
            69:
                E069(Res);
            70:
                E070(Res);
            71:
                E071(Res);
            72:
                E072(Res);
            73:
                E073(Res);
            74:
                E074(Res);
            75:
                E075(Res);
            76:
                E076(Res);
            77:
                E077(Res);
            78:
                E078(Res);
            79:
                E079(Res);
            80:
                E080(Res);
            81:
                E081(Res);
            82:
                E082(Res);
            83:
                E083(Res);
            84:
                E084(Res);
            85:
                E085(Res);
            86:
                E086(Res);
            87:
                E087(Res);
            88:
                E088(Res);
            89:
                E089(Res);
            90:
                E090(Res);
            91:
                E091(Res);
            92:
                E092(Res);
            93:
                E093(Res);
            94:
                E094(Res);
            95:
                E095(Res);
            96:
                E096(Res);
            97:
                E097(Res);
            98:
                E098(Res);
            99:
                E099(Res);
            100:
                E100(Res);
            101:
                E101(Res);
            102:
                E102(Res);
            103:
                E103(Res);
            104:
                E104(Res);
            105:
                E105(Res);
            106:
                E106(Res);
            107:
                E107(Res);
            108:
                E108(Res);
            109:
                E109(Res);
            110:
                E110(Res);
            111:
                E111(Res);
            112:
                E112(Res);
            113:
                E113(Res);
            114:
                E114(Res);
            115:
                E115(Res);
            116:
                E116(Res);
            117:
                E117(Res);
            118:
                E118(Res);
            119:
                E119(Res);
            120:
                E120(Res);
            121:
                E121(Res);
            122:
                E122(Res);
            123:
                E123(Res);
            124:
                E124(Res);
            125:
                E125(Res);
            126:
                E126(Res);
            127:
                E127(Res);
            128:
                E128(Res);
            129:
                E129(Res);
            130:
                E130(Res);
            131:
                E131(Res);
            132:
                E132(Res);
            133:
                E133(Res);
            134:
                E134(Res);
            135:
                E135(Res);
            136:
                E136(Res);
            137:
                E137(Res);
            138:
                E138(Res);
            139:
                E139(Res);
            140:
                E140(Res);
            141:
                E141(Res);
            142:
                E142(Res);
            143:
                E143(Res);
            144:
                E144(Res);
            145:
                E145(Res);
            146:
                E146(Res);
            147:
                E147(Res);
            148:
                E148(Res);
            149:
                E149(Res);
            150:
                E150(Res);
            151:
                E151(Res);
            152:
                E152(Res);
            153:
                E153(Res);
            154:
                E154(Res);
            155:
                E155(Res);
            156:
                E156(Res);
            157:
                E157(Res);
            158:
                E158(Res);
            159:
                E159(Res);
            160:
                E160(Res);
            161:
                E161(Res);
            162:
                E162(Res);
            163:
                E163(Res);
            164:
                E164(Res);
            165:
                E165(Res);
            166:
                E166(Res);
            167:
                E167(Res);
            168:
                E168(Res);
            169:
                E169(Res);
            170:
                E170(Res);
            171:
                E171(Res);
            172:
                E172(Res);
            173:
                E173(Res);
            174:
                E174(Res);
            175:
                E175(Res);
            176:
                E176(Res);
            177:
                E177(Res);
            178:
                E178(Res);
            179:
                E179(Res);
            180:
                E180(Res);
            181:
                E181(Res);
            182:
                E182(Res);
            183:
                E183(Res);
            184:
                E184(Res);
            186:
                E186(Res);
            188:
                E188(Res);
            190:
                E190(Res);
            192:
                E192(Res);
            194:
                E194(Res);
            196:
                E196(Res);
            197:
                E197(Res);
            198:
                E198(Res);
            199:
                E199(Res);
            200:
                E200(Res);
            201:
                E201(Res);
            202:
                E202(Res);
            203:
                E203(Res);
            204:
                E204(Res);
            205:
                E205(Res);
            206:
                E206(Res);
            207:
                E207(Res);
            208:
                E208(Res);
            209:
                E209(Res);
            210:
                E210(Res);
            211:
                E211(Res);
            212:
                E212(Res);
            213:
                E213(Res);
            214:
                E214(Res);
            216:
                E216(Res);
            218:
                E218(Res);
            220:
                E220(Res);
            222:
                E222(Res);
            224:
                E224(Res);
            226:
                E226(Res);
            228:
                E228(Res);
            230:
                E230(Res);
            232:
                E232(Res);
            234:
                E234(Res);
            236:
                E236(Res);
            238:
                E238(Res);
            240:
                E240(Res);
            242:
                E242(Res);
            244:
                E244(Res);
            246:
                E246(Res);
            248:
                E248(Res);
            250:
                E250(Res);
            262:
                E262(Res);
            263:
                E263(Res);
            264:
                E264(Res);
            265:
                E265(Res);
            266:
                E266(Res);
            267:
                E267(Res);
            268:
                E268(Res);
            269:
                E269(Res);
            270:
                E270(Res);
            271:
                E271(Res);
            272:
                E272(Res);
            273:
                E273(Res);
            274:
                E274(Res);
            275:
                E275(Res);
            276:
                E276(Res);
            277:
                E277(Res);
            278:
                E278(Res);
            279:
                E279(Res);
            280:
                E280(Res);
            281:
                E281(Res);
            282:
                E282(Res);
            283:
                E283(Res);
            284:
                E284(Res);
            285:
                E285(Res);
            286:
                E286(Res);
            287:
                E287(Res);
            288:
                E288(Res);
            289:
                E289(Res);
        end;
    end;

    procedure Later(N: Integer; var Res: Text)
    var
        KindOps: Codeunit "LT CTX XA Kind Ops";
    begin
        if N > 308 then begin
            KindOps.Later(N, Res);
            exit;
        end;
        case N of
            1:
                L001(Res);
            2:
                L002(Res);
            3:
                L003(Res);
            4:
                L004(Res);
            5:
                L005(Res);
            6:
                L006(Res);
            7:
                L007(Res);
            8:
                L008(Res);
            9:
                L009(Res);
            10:
                L010(Res);
            11:
                L011(Res);
            12:
                L012(Res);
            13:
                L013(Res);
            14:
                L014(Res);
            15:
                L015(Res);
            16:
                L016(Res);
            17:
                L017(Res);
            18:
                L018(Res);
            19:
                L019(Res);
            20:
                L020(Res);
            21:
                L021(Res);
            22:
                L022(Res);
            23:
                L023(Res);
            24:
                L024(Res);
            25:
                L025(Res);
            26:
                L026(Res);
            27:
                L027(Res);
            28:
                L028(Res);
            29:
                L029(Res);
            30:
                L030(Res);
            31:
                L031(Res);
            32:
                L032(Res);
            33:
                L033(Res);
            34:
                L034(Res);
            35:
                L035(Res);
            36:
                L036(Res);
            37:
                L037(Res);
            38:
                L038(Res);
            39:
                L039(Res);
            40:
                L040(Res);
            41:
                L041(Res);
            42:
                L042(Res);
            43:
                L043(Res);
            44:
                L044(Res);
            45:
                L045(Res);
            46:
                L046(Res);
            47:
                L047(Res);
            48:
                L048(Res);
            49:
                L049(Res);
            50:
                L050(Res);
            51:
                L051(Res);
            52:
                L052(Res);
            53:
                L053(Res);
            54:
                L054(Res);
            55:
                L055(Res);
            56:
                L056(Res);
            57:
                L057(Res);
            58:
                L058(Res);
            59:
                L059(Res);
            60:
                L060(Res);
            61:
                L061(Res);
            62:
                L062(Res);
            63:
                L063(Res);
            64:
                L064(Res);
            65:
                L065(Res);
            66:
                L066(Res);
            67:
                L067(Res);
            68:
                L068(Res);
            69:
                L069(Res);
            70:
                L070(Res);
            71:
                L071(Res);
            72:
                L072(Res);
            73:
                L073(Res);
            74:
                L074(Res);
            75:
                L075(Res);
            76:
                L076(Res);
            77:
                L077(Res);
            78:
                L078(Res);
            79:
                L079(Res);
            80:
                L080(Res);
            81:
                L081(Res);
            82:
                L082(Res);
            83:
                L083(Res);
            84:
                L084(Res);
            85:
                L085(Res);
            86:
                L086(Res);
            87:
                L087(Res);
            88:
                L088(Res);
            89:
                L089(Res);
            90:
                L090(Res);
            91:
                L091(Res);
            92:
                L092(Res);
            93:
                L093(Res);
            94:
                L094(Res);
            95:
                L095(Res);
            96:
                L096(Res);
            97:
                L097(Res);
            98:
                L098(Res);
            99:
                L099(Res);
            100:
                L100(Res);
            101:
                L101(Res);
            102:
                L102(Res);
            103:
                L103(Res);
            104:
                L104(Res);
            105:
                L105(Res);
            106:
                L106(Res);
            107:
                L107(Res);
            108:
                L108(Res);
            109:
                L109(Res);
            110:
                L110(Res);
            111:
                L111(Res);
            112:
                L112(Res);
            113:
                L113(Res);
            114:
                L114(Res);
            115:
                L115(Res);
            116:
                L116(Res);
            117:
                L117(Res);
            118:
                L118(Res);
            119:
                L119(Res);
            120:
                L120(Res);
            121:
                L121(Res);
            122:
                L122(Res);
            123:
                L123(Res);
            124:
                L124(Res);
            125:
                L125(Res);
            126:
                L126(Res);
            127:
                L127(Res);
            128:
                L128(Res);
            129:
                L129(Res);
            130:
                L130(Res);
            131:
                L131(Res);
            132:
                L132(Res);
            133:
                L133(Res);
            134:
                L134(Res);
            135:
                L135(Res);
            136:
                L136(Res);
            137:
                L137(Res);
            138:
                L138(Res);
            139:
                L139(Res);
            140:
                L140(Res);
            141:
                L141(Res);
            142:
                L142(Res);
            143:
                L143(Res);
            144:
                L144(Res);
            145:
                L145(Res);
            146:
                L146(Res);
            147:
                L147(Res);
            148:
                L148(Res);
            149:
                L149(Res);
            150:
                L150(Res);
            151:
                L151(Res);
            152:
                L152(Res);
            153:
                L153(Res);
            154:
                L154(Res);
            155:
                L155(Res);
            156:
                L156(Res);
            157:
                L157(Res);
            158:
                L158(Res);
            159:
                L159(Res);
            160:
                L160(Res);
            161:
                L161(Res);
            162:
                L162(Res);
            163:
                L163(Res);
            164:
                L164(Res);
            165:
                L165(Res);
            166:
                L166(Res);
            167:
                L167(Res);
            168:
                L168(Res);
            169:
                L169(Res);
            170:
                L170(Res);
            171:
                L171(Res);
            172:
                L172(Res);
            173:
                L173(Res);
            174:
                L174(Res);
            175:
                L175(Res);
            176:
                L176(Res);
            177:
                L177(Res);
            178:
                L178(Res);
            179:
                L179(Res);
            180:
                L180(Res);
            181:
                L181(Res);
            182:
                L182(Res);
            183:
                L183(Res);
            184:
                L184(Res);
            185:
                L185(Res);
            186:
                L186(Res);
            187:
                L187(Res);
            188:
                L188(Res);
            189:
                L189(Res);
            190:
                L190(Res);
            191:
                L191(Res);
            192:
                L192(Res);
            193:
                L193(Res);
            194:
                L194(Res);
            195:
                L195(Res);
            196:
                L196(Res);
            197:
                L197(Res);
            198:
                L198(Res);
            199:
                L199(Res);
            200:
                L200(Res);
            201:
                L201(Res);
            202:
                L202(Res);
            203:
                L203(Res);
            204:
                L204(Res);
            205:
                L205(Res);
            206:
                L206(Res);
            207:
                L207(Res);
            208:
                L208(Res);
            209:
                L209(Res);
            210:
                L210(Res);
            211:
                L211(Res);
            212:
                L212(Res);
            213:
                L213(Res);
            214:
                L214(Res);
            215:
                L215(Res);
            216:
                L216(Res);
            217:
                L217(Res);
            218:
                L218(Res);
            219:
                L219(Res);
            220:
                L220(Res);
            221:
                L221(Res);
            222:
                L222(Res);
            223:
                L223(Res);
            224:
                L224(Res);
            225:
                L225(Res);
            226:
                L226(Res);
            227:
                L227(Res);
            228:
                L228(Res);
            229:
                L229(Res);
            230:
                L230(Res);
            231:
                L231(Res);
            232:
                L232(Res);
            233:
                L233(Res);
            234:
                L234(Res);
            235:
                L235(Res);
            236:
                L236(Res);
            237:
                L237(Res);
            238:
                L238(Res);
            239:
                L239(Res);
            240:
                L240(Res);
            241:
                L241(Res);
            242:
                L242(Res);
            243:
                L243(Res);
            244:
                L244(Res);
            245:
                L245(Res);
            246:
                L246(Res);
            247:
                L247(Res);
            248:
                L248(Res);
            249:
                L249(Res);
            250:
                L250(Res);
            251:
                L251(Res);
            252:
                L252(Res);
            253:
                L253(Res);
            254:
                L254(Res);
            255:
                L255(Res);
            256:
                L256(Res);
            257:
                L257(Res);
            258:
                L258(Res);
            259:
                L259(Res);
            260:
                G260(Res);
            261:
                G261(Res);
            262:
                L262(Res);
            263:
                L263(Res);
            264:
                L264(Res);
            265:
                L265(Res);
            266:
                L266(Res);
            267:
                L267(Res);
            268:
                L268(Res);
            269:
                L269(Res);
            270:
                L270(Res);
            271:
                L271(Res);
            272:
                L272(Res);
            273:
                L273(Res);
            274:
                L274(Res);
            275:
                L275(Res);
            276:
                L276(Res);
            277:
                L277(Res);
            278:
                L278(Res);
            279:
                L279(Res);
            280:
                L280(Res);
            281:
                L281(Res);
            282:
                L282(Res);
            283:
                L283(Res);
            284:
                L284(Res);
            285:
                L285(Res);
            286:
                L286(Res);
            287:
                L287(Res);
            288:
                L288(Res);
            289:
                L289(Res);
            290:
                L290(Res);
            291:
                L291(Res);
            292:
                L292(Res);
            293:
                L293(Res);
            294:
                L294(Res);
            295:
                L295(Res);
            296:
                L296(Res);
            297:
                L297(Res);
            298:
                L298(Res);
            299:
                L299(Res);
            300:
                L300(Res);
            301:
                L301(Res);
            302:
                L302(Res);
            303:
                L303(Res);
            304:
                L304(Res);
            305:
                L305(Res);
            306:
                L306(Res);
            307:
                L307(Res);
            308:
                L308(Res);
        end;
    end;

    procedure Between(N: Integer)
    begin
        case N of
            163:
                W163();
            164:
                W164();
            165:
                W165();
            166:
                W166();
            167:
                W167();
            168:
                W168();
            169:
                W169();
            170:
                W170();
            171:
                W171();
            172:
                W172();
            173:
                W173();
            174:
                W174();
            175:
                W175();
            176:
                W176();
            177:
                W177();
            178:
                W178();
            179:
                W179();
            180:
                W180();
            181:
                W181();
            182:
                W182();
            183:
                W183();
            184:
                W184();
        end;
    end;

    procedure LockEarly(N: Integer)
    begin
        case N of
            109:
                K109();
            110:
                K110();
            111:
                K111();
        end;
    end;

    // What the subscriber writes itself before the later read. Outside the TryFunction that runs the read.
    procedure WriteLate(N: Integer)
    begin
        case N of
            299:
                U299();
            300:
                U300();
            301:
                U301();
            302:
                U302();
            303:
                U303();
            304:
                U304();
        end;
    end;

    procedure LockLate(N: Integer)
    begin
        case N of
            145:
                K145();
            146:
                K146();
            147:
                K147();
        end;
    end;

    local procedure L001(var Res: Text)
    var
        T: Record "LT CTX SC 001";
    begin
        Res := Format(T.Count());
    end;

    local procedure S001()
    var
        T: Record "LT CTX SC 001";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L002(var Res: Text)
    var
        T: Record "LT CTX SC 002";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S002()
    var
        T: Record "LT CTX SC 002";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L003(var Res: Text)
    var
        T: Record "LT CTX SC 003";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S003()
    var
        T: Record "LT CTX SC 003";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L004(var Res: Text)
    var
        T: Record "LT CTX SC 004";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S004()
    var
        T: Record "LT CTX SC 004";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L005(var Res: Text)
    var
        T: Record "LT CTX SC 005";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S005()
    var
        T: Record "LT CTX SC 005";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L006(var Res: Text)
    var
        T: Record "LT CTX SC 006";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S006()
    var
        T: Record "LT CTX SC 006";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L007(var Res: Text)
    var
        T: Record "LT CTX SC 007";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S007()
    var
        T: Record "LT CTX SC 007";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L008(var Res: Text)
    var
        T: Record "LT CTX SC 008";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S008()
    var
        T: Record "LT CTX SC 008";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L009(var Res: Text)
    var
        T: Record "LT CTX SC 009";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S009()
    var
        T: Record "LT CTX SC 009";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E010(var Res: Text)
    var
        T: Record "LT CTX SC 010";
    begin
        Res := Format(T.Count());
    end;

    local procedure L010(var Res: Text)
    var
        T: Record "LT CTX SC 010";
    begin
        Res := Format(T.Count());
    end;

    local procedure S010()
    var
        T: Record "LT CTX SC 010";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E011(var Res: Text)
    var
        T: Record "LT CTX SC 011";
    begin
        Res := Format(T.Count());
    end;

    local procedure L011(var Res: Text)
    var
        T: Record "LT CTX SC 011";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S011()
    var
        T: Record "LT CTX SC 011";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E012(var Res: Text)
    var
        T: Record "LT CTX SC 012";
    begin
        Res := Format(T.Count());
    end;

    local procedure L012(var Res: Text)
    var
        T: Record "LT CTX SC 012";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S012()
    var
        T: Record "LT CTX SC 012";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E013(var Res: Text)
    var
        T: Record "LT CTX SC 013";
    begin
        Res := Format(T.Count());
    end;

    local procedure L013(var Res: Text)
    var
        T: Record "LT CTX SC 013";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S013()
    var
        T: Record "LT CTX SC 013";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E014(var Res: Text)
    var
        T: Record "LT CTX SC 014";
    begin
        Res := Format(T.Count());
    end;

    local procedure L014(var Res: Text)
    var
        T: Record "LT CTX SC 014";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S014()
    var
        T: Record "LT CTX SC 014";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E015(var Res: Text)
    var
        T: Record "LT CTX SC 015";
    begin
        Res := Format(T.Count());
    end;

    local procedure L015(var Res: Text)
    var
        T: Record "LT CTX SC 015";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S015()
    var
        T: Record "LT CTX SC 015";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E016(var Res: Text)
    var
        T: Record "LT CTX SC 016";
    begin
        Res := Format(T.Count());
    end;

    local procedure L016(var Res: Text)
    var
        T: Record "LT CTX SC 016";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S016()
    var
        T: Record "LT CTX SC 016";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E017(var Res: Text)
    var
        T: Record "LT CTX SC 017";
    begin
        Res := Format(T.Count());
    end;

    local procedure L017(var Res: Text)
    var
        T: Record "LT CTX SC 017";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S017()
    var
        T: Record "LT CTX SC 017";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E018(var Res: Text)
    var
        T: Record "LT CTX SC 018";
    begin
        Res := Format(T.Count());
    end;

    local procedure L018(var Res: Text)
    var
        T: Record "LT CTX SC 018";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S018()
    var
        T: Record "LT CTX SC 018";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E019(var Res: Text)
    var
        T: Record "LT CTX SC 019";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L019(var Res: Text)
    var
        T: Record "LT CTX SC 019";
    begin
        Res := Format(T.Count());
    end;

    local procedure S019()
    var
        T: Record "LT CTX SC 019";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E020(var Res: Text)
    var
        T: Record "LT CTX SC 020";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L020(var Res: Text)
    var
        T: Record "LT CTX SC 020";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S020()
    var
        T: Record "LT CTX SC 020";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E021(var Res: Text)
    var
        T: Record "LT CTX SC 021";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L021(var Res: Text)
    var
        T: Record "LT CTX SC 021";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S021()
    var
        T: Record "LT CTX SC 021";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E022(var Res: Text)
    var
        T: Record "LT CTX SC 022";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L022(var Res: Text)
    var
        T: Record "LT CTX SC 022";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S022()
    var
        T: Record "LT CTX SC 022";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E023(var Res: Text)
    var
        T: Record "LT CTX SC 023";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L023(var Res: Text)
    var
        T: Record "LT CTX SC 023";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S023()
    var
        T: Record "LT CTX SC 023";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E024(var Res: Text)
    var
        T: Record "LT CTX SC 024";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L024(var Res: Text)
    var
        T: Record "LT CTX SC 024";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S024()
    var
        T: Record "LT CTX SC 024";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E025(var Res: Text)
    var
        T: Record "LT CTX SC 025";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L025(var Res: Text)
    var
        T: Record "LT CTX SC 025";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S025()
    var
        T: Record "LT CTX SC 025";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E026(var Res: Text)
    var
        T: Record "LT CTX SC 026";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L026(var Res: Text)
    var
        T: Record "LT CTX SC 026";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S026()
    var
        T: Record "LT CTX SC 026";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E027(var Res: Text)
    var
        T: Record "LT CTX SC 027";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L027(var Res: Text)
    var
        T: Record "LT CTX SC 027";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S027()
    var
        T: Record "LT CTX SC 027";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E028(var Res: Text)
    var
        T: Record "LT CTX SC 028";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L028(var Res: Text)
    var
        T: Record "LT CTX SC 028";
    begin
        Res := Format(T.Count());
    end;

    local procedure S028()
    var
        T: Record "LT CTX SC 028";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E029(var Res: Text)
    var
        T: Record "LT CTX SC 029";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L029(var Res: Text)
    var
        T: Record "LT CTX SC 029";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S029()
    var
        T: Record "LT CTX SC 029";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E030(var Res: Text)
    var
        T: Record "LT CTX SC 030";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L030(var Res: Text)
    var
        T: Record "LT CTX SC 030";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S030()
    var
        T: Record "LT CTX SC 030";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E031(var Res: Text)
    var
        T: Record "LT CTX SC 031";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L031(var Res: Text)
    var
        T: Record "LT CTX SC 031";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S031()
    var
        T: Record "LT CTX SC 031";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E032(var Res: Text)
    var
        T: Record "LT CTX SC 032";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L032(var Res: Text)
    var
        T: Record "LT CTX SC 032";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S032()
    var
        T: Record "LT CTX SC 032";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E033(var Res: Text)
    var
        T: Record "LT CTX SC 033";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L033(var Res: Text)
    var
        T: Record "LT CTX SC 033";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S033()
    var
        T: Record "LT CTX SC 033";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E034(var Res: Text)
    var
        T: Record "LT CTX SC 034";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L034(var Res: Text)
    var
        T: Record "LT CTX SC 034";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S034()
    var
        T: Record "LT CTX SC 034";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E035(var Res: Text)
    var
        T: Record "LT CTX SC 035";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L035(var Res: Text)
    var
        T: Record "LT CTX SC 035";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S035()
    var
        T: Record "LT CTX SC 035";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E036(var Res: Text)
    var
        T: Record "LT CTX SC 036";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L036(var Res: Text)
    var
        T: Record "LT CTX SC 036";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S036()
    var
        T: Record "LT CTX SC 036";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E037(var Res: Text)
    var
        T: Record "LT CTX SC 037";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L037(var Res: Text)
    var
        T: Record "LT CTX SC 037";
    begin
        Res := Format(T.Count());
    end;

    local procedure S037()
    var
        T: Record "LT CTX SC 037";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E038(var Res: Text)
    var
        T: Record "LT CTX SC 038";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L038(var Res: Text)
    var
        T: Record "LT CTX SC 038";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S038()
    var
        T: Record "LT CTX SC 038";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E039(var Res: Text)
    var
        T: Record "LT CTX SC 039";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L039(var Res: Text)
    var
        T: Record "LT CTX SC 039";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S039()
    var
        T: Record "LT CTX SC 039";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E040(var Res: Text)
    var
        T: Record "LT CTX SC 040";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L040(var Res: Text)
    var
        T: Record "LT CTX SC 040";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S040()
    var
        T: Record "LT CTX SC 040";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E041(var Res: Text)
    var
        T: Record "LT CTX SC 041";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L041(var Res: Text)
    var
        T: Record "LT CTX SC 041";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S041()
    var
        T: Record "LT CTX SC 041";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E042(var Res: Text)
    var
        T: Record "LT CTX SC 042";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L042(var Res: Text)
    var
        T: Record "LT CTX SC 042";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S042()
    var
        T: Record "LT CTX SC 042";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E043(var Res: Text)
    var
        T: Record "LT CTX SC 043";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L043(var Res: Text)
    var
        T: Record "LT CTX SC 043";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S043()
    var
        T: Record "LT CTX SC 043";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E044(var Res: Text)
    var
        T: Record "LT CTX SC 044";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L044(var Res: Text)
    var
        T: Record "LT CTX SC 044";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S044()
    var
        T: Record "LT CTX SC 044";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E045(var Res: Text)
    var
        T: Record "LT CTX SC 045";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L045(var Res: Text)
    var
        T: Record "LT CTX SC 045";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S045()
    var
        T: Record "LT CTX SC 045";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E046(var Res: Text)
    var
        T: Record "LT CTX SC 046";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L046(var Res: Text)
    var
        T: Record "LT CTX SC 046";
    begin
        Res := Format(T.Count());
    end;

    local procedure S046()
    var
        T: Record "LT CTX SC 046";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E047(var Res: Text)
    var
        T: Record "LT CTX SC 047";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L047(var Res: Text)
    var
        T: Record "LT CTX SC 047";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S047()
    var
        T: Record "LT CTX SC 047";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E048(var Res: Text)
    var
        T: Record "LT CTX SC 048";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L048(var Res: Text)
    var
        T: Record "LT CTX SC 048";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S048()
    var
        T: Record "LT CTX SC 048";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E049(var Res: Text)
    var
        T: Record "LT CTX SC 049";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L049(var Res: Text)
    var
        T: Record "LT CTX SC 049";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S049()
    var
        T: Record "LT CTX SC 049";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E050(var Res: Text)
    var
        T: Record "LT CTX SC 050";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L050(var Res: Text)
    var
        T: Record "LT CTX SC 050";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S050()
    var
        T: Record "LT CTX SC 050";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E051(var Res: Text)
    var
        T: Record "LT CTX SC 051";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L051(var Res: Text)
    var
        T: Record "LT CTX SC 051";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S051()
    var
        T: Record "LT CTX SC 051";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E052(var Res: Text)
    var
        T: Record "LT CTX SC 052";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L052(var Res: Text)
    var
        T: Record "LT CTX SC 052";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S052()
    var
        T: Record "LT CTX SC 052";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E053(var Res: Text)
    var
        T: Record "LT CTX SC 053";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L053(var Res: Text)
    var
        T: Record "LT CTX SC 053";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S053()
    var
        T: Record "LT CTX SC 053";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E054(var Res: Text)
    var
        T: Record "LT CTX SC 054";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L054(var Res: Text)
    var
        T: Record "LT CTX SC 054";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S054()
    var
        T: Record "LT CTX SC 054";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E055(var Res: Text)
    var
        T: Record "LT CTX SC 055";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L055(var Res: Text)
    var
        T: Record "LT CTX SC 055";
    begin
        Res := Format(T.Count());
    end;

    local procedure S055()
    var
        T: Record "LT CTX SC 055";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E056(var Res: Text)
    var
        T: Record "LT CTX SC 056";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L056(var Res: Text)
    var
        T: Record "LT CTX SC 056";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S056()
    var
        T: Record "LT CTX SC 056";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E057(var Res: Text)
    var
        T: Record "LT CTX SC 057";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L057(var Res: Text)
    var
        T: Record "LT CTX SC 057";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S057()
    var
        T: Record "LT CTX SC 057";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E058(var Res: Text)
    var
        T: Record "LT CTX SC 058";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L058(var Res: Text)
    var
        T: Record "LT CTX SC 058";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S058()
    var
        T: Record "LT CTX SC 058";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E059(var Res: Text)
    var
        T: Record "LT CTX SC 059";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L059(var Res: Text)
    var
        T: Record "LT CTX SC 059";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S059()
    var
        T: Record "LT CTX SC 059";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E060(var Res: Text)
    var
        T: Record "LT CTX SC 060";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L060(var Res: Text)
    var
        T: Record "LT CTX SC 060";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S060()
    var
        T: Record "LT CTX SC 060";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E061(var Res: Text)
    var
        T: Record "LT CTX SC 061";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L061(var Res: Text)
    var
        T: Record "LT CTX SC 061";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S061()
    var
        T: Record "LT CTX SC 061";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E062(var Res: Text)
    var
        T: Record "LT CTX SC 062";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L062(var Res: Text)
    var
        T: Record "LT CTX SC 062";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S062()
    var
        T: Record "LT CTX SC 062";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E063(var Res: Text)
    var
        T: Record "LT CTX SC 063";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L063(var Res: Text)
    var
        T: Record "LT CTX SC 063";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S063()
    var
        T: Record "LT CTX SC 063";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E064(var Res: Text)
    var
        T: Record "LT CTX SC 064";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L064(var Res: Text)
    var
        T: Record "LT CTX SC 064";
    begin
        Res := Format(T.Count());
    end;

    local procedure S064()
    var
        T: Record "LT CTX SC 064";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E065(var Res: Text)
    var
        T: Record "LT CTX SC 065";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L065(var Res: Text)
    var
        T: Record "LT CTX SC 065";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S065()
    var
        T: Record "LT CTX SC 065";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E066(var Res: Text)
    var
        T: Record "LT CTX SC 066";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L066(var Res: Text)
    var
        T: Record "LT CTX SC 066";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S066()
    var
        T: Record "LT CTX SC 066";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E067(var Res: Text)
    var
        T: Record "LT CTX SC 067";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L067(var Res: Text)
    var
        T: Record "LT CTX SC 067";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S067()
    var
        T: Record "LT CTX SC 067";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E068(var Res: Text)
    var
        T: Record "LT CTX SC 068";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L068(var Res: Text)
    var
        T: Record "LT CTX SC 068";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S068()
    var
        T: Record "LT CTX SC 068";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E069(var Res: Text)
    var
        T: Record "LT CTX SC 069";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L069(var Res: Text)
    var
        T: Record "LT CTX SC 069";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S069()
    var
        T: Record "LT CTX SC 069";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E070(var Res: Text)
    var
        T: Record "LT CTX SC 070";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L070(var Res: Text)
    var
        T: Record "LT CTX SC 070";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S070()
    var
        T: Record "LT CTX SC 070";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E071(var Res: Text)
    var
        T: Record "LT CTX SC 071";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L071(var Res: Text)
    var
        T: Record "LT CTX SC 071";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S071()
    var
        T: Record "LT CTX SC 071";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E072(var Res: Text)
    var
        T: Record "LT CTX SC 072";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L072(var Res: Text)
    var
        T: Record "LT CTX SC 072";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S072()
    var
        T: Record "LT CTX SC 072";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E073(var Res: Text)
    var
        T: Record "LT CTX SC 073";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L073(var Res: Text)
    var
        T: Record "LT CTX SC 073";
    begin
        Res := Format(T.Count());
    end;

    local procedure S073()
    var
        T: Record "LT CTX SC 073";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E074(var Res: Text)
    var
        T: Record "LT CTX SC 074";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L074(var Res: Text)
    var
        T: Record "LT CTX SC 074";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S074()
    var
        T: Record "LT CTX SC 074";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E075(var Res: Text)
    var
        T: Record "LT CTX SC 075";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L075(var Res: Text)
    var
        T: Record "LT CTX SC 075";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S075()
    var
        T: Record "LT CTX SC 075";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E076(var Res: Text)
    var
        T: Record "LT CTX SC 076";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L076(var Res: Text)
    var
        T: Record "LT CTX SC 076";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S076()
    var
        T: Record "LT CTX SC 076";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E077(var Res: Text)
    var
        T: Record "LT CTX SC 077";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L077(var Res: Text)
    var
        T: Record "LT CTX SC 077";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S077()
    var
        T: Record "LT CTX SC 077";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E078(var Res: Text)
    var
        T: Record "LT CTX SC 078";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L078(var Res: Text)
    var
        T: Record "LT CTX SC 078";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S078()
    var
        T: Record "LT CTX SC 078";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E079(var Res: Text)
    var
        T: Record "LT CTX SC 079";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L079(var Res: Text)
    var
        T: Record "LT CTX SC 079";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S079()
    var
        T: Record "LT CTX SC 079";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E080(var Res: Text)
    var
        T: Record "LT CTX SC 080";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L080(var Res: Text)
    var
        T: Record "LT CTX SC 080";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S080()
    var
        T: Record "LT CTX SC 080";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E081(var Res: Text)
    var
        T: Record "LT CTX SC 081";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L081(var Res: Text)
    var
        T: Record "LT CTX SC 081";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S081()
    var
        T: Record "LT CTX SC 081";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E082(var Res: Text)
    var
        T: Record "LT CTX SC 082";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L082(var Res: Text)
    var
        T: Record "LT CTX SC 082";
    begin
        Res := Format(T.Count());
    end;

    local procedure S082()
    var
        T: Record "LT CTX SC 082";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E083(var Res: Text)
    var
        T: Record "LT CTX SC 083";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L083(var Res: Text)
    var
        T: Record "LT CTX SC 083";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S083()
    var
        T: Record "LT CTX SC 083";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E084(var Res: Text)
    var
        T: Record "LT CTX SC 084";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L084(var Res: Text)
    var
        T: Record "LT CTX SC 084";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S084()
    var
        T: Record "LT CTX SC 084";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E085(var Res: Text)
    var
        T: Record "LT CTX SC 085";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L085(var Res: Text)
    var
        T: Record "LT CTX SC 085";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S085()
    var
        T: Record "LT CTX SC 085";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E086(var Res: Text)
    var
        T: Record "LT CTX SC 086";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L086(var Res: Text)
    var
        T: Record "LT CTX SC 086";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S086()
    var
        T: Record "LT CTX SC 086";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E087(var Res: Text)
    var
        T: Record "LT CTX SC 087";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L087(var Res: Text)
    var
        T: Record "LT CTX SC 087";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S087()
    var
        T: Record "LT CTX SC 087";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E088(var Res: Text)
    var
        T: Record "LT CTX SC 088";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L088(var Res: Text)
    var
        T: Record "LT CTX SC 088";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S088()
    var
        T: Record "LT CTX SC 088";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E089(var Res: Text)
    var
        T: Record "LT CTX SC 089";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L089(var Res: Text)
    var
        T: Record "LT CTX SC 089";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S089()
    var
        T: Record "LT CTX SC 089";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E090(var Res: Text)
    var
        T: Record "LT CTX SC 090";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L090(var Res: Text)
    var
        T: Record "LT CTX SC 090";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S090()
    var
        T: Record "LT CTX SC 090";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E091(var Res: Text)
    var
        T: Record "LT CTX SC 091";
    begin
        T.SetRange(PK, 1); Res := Format(T.Count());
    end;

    local procedure L091(var Res: Text)
    var
        T: Record "LT CTX SC 091";
    begin
        Res := Format(T.Count());
    end;

    local procedure S091()
    var
        T: Record "LT CTX SC 091";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E092(var Res: Text)
    var
        T: Record "LT CTX SC 092";
    begin
        T.SetRange(PK, 1); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L092(var Res: Text)
    var
        T: Record "LT CTX SC 092";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S092()
    var
        T: Record "LT CTX SC 092";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E093(var Res: Text)
    var
        T: Record "LT CTX SC 093";
    begin
        T.SetRange(PK, 1); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L093(var Res: Text)
    var
        T: Record "LT CTX SC 093";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S093()
    var
        T: Record "LT CTX SC 093";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E094(var Res: Text)
    var
        T: Record "LT CTX SC 094";
    begin
        T.SetRange(PK, 99); Res := Format(T.Count());
    end;

    local procedure L094(var Res: Text)
    var
        T: Record "LT CTX SC 094";
    begin
        Res := Format(T.Count());
    end;

    local procedure S094()
    var
        T: Record "LT CTX SC 094";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E095(var Res: Text)
    var
        T: Record "LT CTX SC 095";
    begin
        T.SetRange(PK, 99); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L095(var Res: Text)
    var
        T: Record "LT CTX SC 095";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S095()
    var
        T: Record "LT CTX SC 095";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E096(var Res: Text)
    var
        T: Record "LT CTX SC 096";
    begin
        T.SetRange(PK, 99); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L096(var Res: Text)
    var
        T: Record "LT CTX SC 096";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S096()
    var
        T: Record "LT CTX SC 096";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E097(var Res: Text)
    var
        T: Record "LT CTX SC 097";
    begin
        T.SetCurrentKey(V); Res := Format(T.Count());
    end;

    local procedure L097(var Res: Text)
    var
        T: Record "LT CTX SC 097";
    begin
        Res := Format(T.Count());
    end;

    local procedure S097()
    var
        T: Record "LT CTX SC 097";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E098(var Res: Text)
    var
        T: Record "LT CTX SC 098";
    begin
        T.SetCurrentKey(V); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L098(var Res: Text)
    var
        T: Record "LT CTX SC 098";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S098()
    var
        T: Record "LT CTX SC 098";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E099(var Res: Text)
    var
        T: Record "LT CTX SC 099";
    begin
        T.SetCurrentKey(V); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L099(var Res: Text)
    var
        T: Record "LT CTX SC 099";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S099()
    var
        T: Record "LT CTX SC 099";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E100(var Res: Text)
    var
        T: Record "LT CTX SC 100";
    begin
        T.SetLoadFields(V); Res := Format(T.Count());
    end;

    local procedure L100(var Res: Text)
    var
        T: Record "LT CTX SC 100";
    begin
        Res := Format(T.Count());
    end;

    local procedure S100()
    var
        T: Record "LT CTX SC 100";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E101(var Res: Text)
    var
        T: Record "LT CTX SC 101";
    begin
        T.SetLoadFields(V); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L101(var Res: Text)
    var
        T: Record "LT CTX SC 101";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S101()
    var
        T: Record "LT CTX SC 101";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E102(var Res: Text)
    var
        T: Record "LT CTX SC 102";
    begin
        T.SetLoadFields(V); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L102(var Res: Text)
    var
        T: Record "LT CTX SC 102";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S102()
    var
        T: Record "LT CTX SC 102";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E103(var Res: Text)
    var
        T: Record "LT CTX SC 103";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted; Res := Format(T.Count());
    end;

    local procedure L103(var Res: Text)
    var
        T: Record "LT CTX SC 103";
    begin
        Res := Format(T.Count());
    end;

    local procedure S103()
    var
        T: Record "LT CTX SC 103";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E104(var Res: Text)
    var
        T: Record "LT CTX SC 104";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L104(var Res: Text)
    var
        T: Record "LT CTX SC 104";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S104()
    var
        T: Record "LT CTX SC 104";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E105(var Res: Text)
    var
        T: Record "LT CTX SC 105";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted; Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L105(var Res: Text)
    var
        T: Record "LT CTX SC 105";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S105()
    var
        T: Record "LT CTX SC 105";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E106(var Res: Text)
    var
        T: Record "LT CTX SC 106";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.Count());
    end;

    local procedure L106(var Res: Text)
    var
        T: Record "LT CTX SC 106";
    begin
        Res := Format(T.Count());
    end;

    local procedure S106()
    var
        T: Record "LT CTX SC 106";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E107(var Res: Text)
    var
        T: Record "LT CTX SC 107";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L107(var Res: Text)
    var
        T: Record "LT CTX SC 107";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S107()
    var
        T: Record "LT CTX SC 107";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E108(var Res: Text)
    var
        T: Record "LT CTX SC 108";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L108(var Res: Text)
    var
        T: Record "LT CTX SC 108";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S108()
    var
        T: Record "LT CTX SC 108";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure K109()
    var
        T: Record "LT CTX SC 109";
    begin
        T.LockTable();
    end;

    local procedure E109(var Res: Text)
    var
        T: Record "LT CTX SC 109";
    begin
        Res := Format(T.Count());
    end;

    local procedure L109(var Res: Text)
    var
        T: Record "LT CTX SC 109";
    begin
        Res := Format(T.Count());
    end;

    local procedure S109()
    var
        T: Record "LT CTX SC 109";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure K110()
    var
        T: Record "LT CTX SC 110";
    begin
        T.LockTable();
    end;

    local procedure E110(var Res: Text)
    var
        T: Record "LT CTX SC 110";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L110(var Res: Text)
    var
        T: Record "LT CTX SC 110";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S110()
    var
        T: Record "LT CTX SC 110";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure K111()
    var
        T: Record "LT CTX SC 111";
    begin
        T.LockTable();
    end;

    local procedure E111(var Res: Text)
    var
        T: Record "LT CTX SC 111";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L111(var Res: Text)
    var
        T: Record "LT CTX SC 111";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S111()
    var
        T: Record "LT CTX SC 111";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E112(var Res: Text)
    var
        T: Record "LT CTX SC 112";
    begin
        T.PK := 1; T.Mark(true); T.MarkedOnly(true); Res := Format(T.Count());
    end;

    local procedure L112(var Res: Text)
    var
        T: Record "LT CTX SC 112";
    begin
        Res := Format(T.Count());
    end;

    local procedure S112()
    var
        T: Record "LT CTX SC 112";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E113(var Res: Text)
    var
        T: Record "LT CTX SC 113";
    begin
        T.PK := 1; T.Mark(true); T.MarkedOnly(true); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L113(var Res: Text)
    var
        T: Record "LT CTX SC 113";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S113()
    var
        T: Record "LT CTX SC 113";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E114(var Res: Text)
    var
        T: Record "LT CTX SC 114";
    begin
        T.PK := 1; T.Mark(true); T.MarkedOnly(true); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L114(var Res: Text)
    var
        T: Record "LT CTX SC 114";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S114()
    var
        T: Record "LT CTX SC 114";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E115(var Res: Text)
    var
        T: Record "LT CTX SC 115";
    begin
        T.ChangeCompany(CompanyName()); Res := Format(T.Count());
    end;

    local procedure L115(var Res: Text)
    var
        T: Record "LT CTX SC 115";
    begin
        Res := Format(T.Count());
    end;

    local procedure S115()
    var
        T: Record "LT CTX SC 115";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E116(var Res: Text)
    var
        T: Record "LT CTX SC 116";
    begin
        T.ChangeCompany(CompanyName()); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L116(var Res: Text)
    var
        T: Record "LT CTX SC 116";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S116()
    var
        T: Record "LT CTX SC 116";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E117(var Res: Text)
    var
        T: Record "LT CTX SC 117";
    begin
        T.ChangeCompany(CompanyName()); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L117(var Res: Text)
    var
        T: Record "LT CTX SC 117";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S117()
    var
        T: Record "LT CTX SC 117";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E118(var Res: Text)
    var
        T: Record "LT CTX SC 118";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT CTX SC 118"); Res := Format(RR.Count()); RR.Close();
    end;

    local procedure L118(var Res: Text)
    var
        T: Record "LT CTX SC 118";
    begin
        Res := Format(T.Count());
    end;

    local procedure S118()
    var
        T: Record "LT CTX SC 118";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E119(var Res: Text)
    var
        T: Record "LT CTX SC 119";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT CTX SC 119"); Res := Format(RR.FindFirst(), 0, 9); RR.Close();
    end;

    local procedure L119(var Res: Text)
    var
        T: Record "LT CTX SC 119";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S119()
    var
        T: Record "LT CTX SC 119";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E120(var Res: Text)
    var
        T: Record "LT CTX SC 120";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT CTX SC 120"); Res := Format(RR.FindLast(), 0, 9); RR.Close();
    end;

    local procedure L120(var Res: Text)
    var
        T: Record "LT CTX SC 120";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S120()
    var
        T: Record "LT CTX SC 120";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E121(var Res: Text)
    var
        T: Record "LT CTX SC 121";
    begin
        CurrentTransactionType(TransactionType::Browse); Res := Format(T.Count());
    end;

    local procedure L121(var Res: Text)
    var
        T: Record "LT CTX SC 121";
    begin
        Res := Format(T.Count());
    end;

    local procedure S121()
    var
        T: Record "LT CTX SC 121";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E122(var Res: Text)
    var
        T: Record "LT CTX SC 122";
    begin
        CurrentTransactionType(TransactionType::Browse); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L122(var Res: Text)
    var
        T: Record "LT CTX SC 122";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S122()
    var
        T: Record "LT CTX SC 122";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E123(var Res: Text)
    var
        T: Record "LT CTX SC 123";
    begin
        CurrentTransactionType(TransactionType::Browse); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L123(var Res: Text)
    var
        T: Record "LT CTX SC 123";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S123()
    var
        T: Record "LT CTX SC 123";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E124(var Res: Text)
    var
        T: Record "LT CTX SC 124";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.Count());
    end;

    local procedure L124(var Res: Text)
    var
        T: Record "LT CTX SC 124";
    begin
        Res := Format(T.Count());
    end;

    local procedure S124()
    var
        T: Record "LT CTX SC 124";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E125(var Res: Text)
    var
        T: Record "LT CTX SC 125";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L125(var Res: Text)
    var
        T: Record "LT CTX SC 125";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S125()
    var
        T: Record "LT CTX SC 125";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E126(var Res: Text)
    var
        T: Record "LT CTX SC 126";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L126(var Res: Text)
    var
        T: Record "LT CTX SC 126";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S126()
    var
        T: Record "LT CTX SC 126";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E127(var Res: Text)
    var
        T: Record "LT CTX SC 127";
    begin
        Res := Format(T.Count());
    end;

    local procedure L127(var Res: Text)
    var
        T: Record "LT CTX SC 127";
    begin
        T.SetRange(PK, 1); Res := Format(T.Count());
    end;

    local procedure S127()
    var
        T: Record "LT CTX SC 127";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E128(var Res: Text)
    var
        T: Record "LT CTX SC 128";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L128(var Res: Text)
    var
        T: Record "LT CTX SC 128";
    begin
        T.SetRange(PK, 1); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S128()
    var
        T: Record "LT CTX SC 128";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E129(var Res: Text)
    var
        T: Record "LT CTX SC 129";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L129(var Res: Text)
    var
        T: Record "LT CTX SC 129";
    begin
        T.SetRange(PK, 1); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S129()
    var
        T: Record "LT CTX SC 129";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E130(var Res: Text)
    var
        T: Record "LT CTX SC 130";
    begin
        Res := Format(T.Count());
    end;

    local procedure L130(var Res: Text)
    var
        T: Record "LT CTX SC 130";
    begin
        T.SetRange(PK, 99); Res := Format(T.Count());
    end;

    local procedure S130()
    var
        T: Record "LT CTX SC 130";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E131(var Res: Text)
    var
        T: Record "LT CTX SC 131";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L131(var Res: Text)
    var
        T: Record "LT CTX SC 131";
    begin
        T.SetRange(PK, 99); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S131()
    var
        T: Record "LT CTX SC 131";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E132(var Res: Text)
    var
        T: Record "LT CTX SC 132";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L132(var Res: Text)
    var
        T: Record "LT CTX SC 132";
    begin
        T.SetRange(PK, 99); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S132()
    var
        T: Record "LT CTX SC 132";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E133(var Res: Text)
    var
        T: Record "LT CTX SC 133";
    begin
        Res := Format(T.Count());
    end;

    local procedure L133(var Res: Text)
    var
        T: Record "LT CTX SC 133";
    begin
        T.SetCurrentKey(V); Res := Format(T.Count());
    end;

    local procedure S133()
    var
        T: Record "LT CTX SC 133";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E134(var Res: Text)
    var
        T: Record "LT CTX SC 134";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L134(var Res: Text)
    var
        T: Record "LT CTX SC 134";
    begin
        T.SetCurrentKey(V); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S134()
    var
        T: Record "LT CTX SC 134";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E135(var Res: Text)
    var
        T: Record "LT CTX SC 135";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L135(var Res: Text)
    var
        T: Record "LT CTX SC 135";
    begin
        T.SetCurrentKey(V); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S135()
    var
        T: Record "LT CTX SC 135";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E136(var Res: Text)
    var
        T: Record "LT CTX SC 136";
    begin
        Res := Format(T.Count());
    end;

    local procedure L136(var Res: Text)
    var
        T: Record "LT CTX SC 136";
    begin
        T.SetLoadFields(V); Res := Format(T.Count());
    end;

    local procedure S136()
    var
        T: Record "LT CTX SC 136";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E137(var Res: Text)
    var
        T: Record "LT CTX SC 137";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L137(var Res: Text)
    var
        T: Record "LT CTX SC 137";
    begin
        T.SetLoadFields(V); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S137()
    var
        T: Record "LT CTX SC 137";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E138(var Res: Text)
    var
        T: Record "LT CTX SC 138";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L138(var Res: Text)
    var
        T: Record "LT CTX SC 138";
    begin
        T.SetLoadFields(V); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S138()
    var
        T: Record "LT CTX SC 138";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E139(var Res: Text)
    var
        T: Record "LT CTX SC 139";
    begin
        Res := Format(T.Count());
    end;

    local procedure L139(var Res: Text)
    var
        T: Record "LT CTX SC 139";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted; Res := Format(T.Count());
    end;

    local procedure S139()
    var
        T: Record "LT CTX SC 139";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E140(var Res: Text)
    var
        T: Record "LT CTX SC 140";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L140(var Res: Text)
    var
        T: Record "LT CTX SC 140";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S140()
    var
        T: Record "LT CTX SC 140";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E141(var Res: Text)
    var
        T: Record "LT CTX SC 141";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L141(var Res: Text)
    var
        T: Record "LT CTX SC 141";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted; Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S141()
    var
        T: Record "LT CTX SC 141";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E142(var Res: Text)
    var
        T: Record "LT CTX SC 142";
    begin
        Res := Format(T.Count());
    end;

    local procedure L142(var Res: Text)
    var
        T: Record "LT CTX SC 142";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.Count());
    end;

    local procedure S142()
    var
        T: Record "LT CTX SC 142";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E143(var Res: Text)
    var
        T: Record "LT CTX SC 143";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L143(var Res: Text)
    var
        T: Record "LT CTX SC 143";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S143()
    var
        T: Record "LT CTX SC 143";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E144(var Res: Text)
    var
        T: Record "LT CTX SC 144";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L144(var Res: Text)
    var
        T: Record "LT CTX SC 144";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S144()
    var
        T: Record "LT CTX SC 144";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E145(var Res: Text)
    var
        T: Record "LT CTX SC 145";
    begin
        Res := Format(T.Count());
    end;

    local procedure K145()
    var
        T: Record "LT CTX SC 145";
    begin
        T.LockTable();
    end;

    local procedure L145(var Res: Text)
    var
        T: Record "LT CTX SC 145";
    begin
        Res := Format(T.Count());
    end;

    local procedure S145()
    var
        T: Record "LT CTX SC 145";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E146(var Res: Text)
    var
        T: Record "LT CTX SC 146";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure K146()
    var
        T: Record "LT CTX SC 146";
    begin
        T.LockTable();
    end;

    local procedure L146(var Res: Text)
    var
        T: Record "LT CTX SC 146";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S146()
    var
        T: Record "LT CTX SC 146";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E147(var Res: Text)
    var
        T: Record "LT CTX SC 147";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure K147()
    var
        T: Record "LT CTX SC 147";
    begin
        T.LockTable();
    end;

    local procedure L147(var Res: Text)
    var
        T: Record "LT CTX SC 147";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S147()
    var
        T: Record "LT CTX SC 147";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E148(var Res: Text)
    var
        T: Record "LT CTX SC 148";
    begin
        Res := Format(T.Count());
    end;

    local procedure L148(var Res: Text)
    var
        T: Record "LT CTX SC 148";
    begin
        T.PK := 1; T.Mark(true); T.MarkedOnly(true); Res := Format(T.Count());
    end;

    local procedure S148()
    var
        T: Record "LT CTX SC 148";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E149(var Res: Text)
    var
        T: Record "LT CTX SC 149";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L149(var Res: Text)
    var
        T: Record "LT CTX SC 149";
    begin
        T.PK := 1; T.Mark(true); T.MarkedOnly(true); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S149()
    var
        T: Record "LT CTX SC 149";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E150(var Res: Text)
    var
        T: Record "LT CTX SC 150";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L150(var Res: Text)
    var
        T: Record "LT CTX SC 150";
    begin
        T.PK := 1; T.Mark(true); T.MarkedOnly(true); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S150()
    var
        T: Record "LT CTX SC 150";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E151(var Res: Text)
    var
        T: Record "LT CTX SC 151";
    begin
        Res := Format(T.Count());
    end;

    local procedure L151(var Res: Text)
    var
        T: Record "LT CTX SC 151";
    begin
        T.ChangeCompany(CompanyName()); Res := Format(T.Count());
    end;

    local procedure S151()
    var
        T: Record "LT CTX SC 151";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E152(var Res: Text)
    var
        T: Record "LT CTX SC 152";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L152(var Res: Text)
    var
        T: Record "LT CTX SC 152";
    begin
        T.ChangeCompany(CompanyName()); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S152()
    var
        T: Record "LT CTX SC 152";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E153(var Res: Text)
    var
        T: Record "LT CTX SC 153";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L153(var Res: Text)
    var
        T: Record "LT CTX SC 153";
    begin
        T.ChangeCompany(CompanyName()); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S153()
    var
        T: Record "LT CTX SC 153";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E154(var Res: Text)
    var
        T: Record "LT CTX SC 154";
    begin
        Res := Format(T.Count());
    end;

    local procedure L154(var Res: Text)
    var
        T: Record "LT CTX SC 154";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT CTX SC 154"); Res := Format(RR.Count()); RR.Close();
    end;

    local procedure S154()
    var
        T: Record "LT CTX SC 154";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E155(var Res: Text)
    var
        T: Record "LT CTX SC 155";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L155(var Res: Text)
    var
        T: Record "LT CTX SC 155";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT CTX SC 155"); Res := Format(RR.FindFirst(), 0, 9); RR.Close();
    end;

    local procedure S155()
    var
        T: Record "LT CTX SC 155";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E156(var Res: Text)
    var
        T: Record "LT CTX SC 156";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L156(var Res: Text)
    var
        T: Record "LT CTX SC 156";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT CTX SC 156"); Res := Format(RR.FindLast(), 0, 9); RR.Close();
    end;

    local procedure S156()
    var
        T: Record "LT CTX SC 156";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E157(var Res: Text)
    var
        T: Record "LT CTX SC 157";
    begin
        Res := Format(T.Count());
    end;

    local procedure L157(var Res: Text)
    var
        T: Record "LT CTX SC 157";
    begin
        CurrentTransactionType(TransactionType::Browse); Res := Format(T.Count());
    end;

    local procedure S157()
    var
        T: Record "LT CTX SC 157";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E158(var Res: Text)
    var
        T: Record "LT CTX SC 158";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L158(var Res: Text)
    var
        T: Record "LT CTX SC 158";
    begin
        CurrentTransactionType(TransactionType::Browse); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S158()
    var
        T: Record "LT CTX SC 158";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E159(var Res: Text)
    var
        T: Record "LT CTX SC 159";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L159(var Res: Text)
    var
        T: Record "LT CTX SC 159";
    begin
        CurrentTransactionType(TransactionType::Browse); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S159()
    var
        T: Record "LT CTX SC 159";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E160(var Res: Text)
    var
        T: Record "LT CTX SC 160";
    begin
        Res := Format(T.Count());
    end;

    local procedure L160(var Res: Text)
    var
        T: Record "LT CTX SC 160";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.Count());
    end;

    local procedure S160()
    var
        T: Record "LT CTX SC 160";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E161(var Res: Text)
    var
        T: Record "LT CTX SC 161";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L161(var Res: Text)
    var
        T: Record "LT CTX SC 161";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S161()
    var
        T: Record "LT CTX SC 161";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E162(var Res: Text)
    var
        T: Record "LT CTX SC 162";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L162(var Res: Text)
    var
        T: Record "LT CTX SC 162";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S162()
    var
        T: Record "LT CTX SC 162";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E163(var Res: Text)
    var
        T: Record "LT CTX SC 163";
    begin
        Res := Format(T.Count());
    end;

    local procedure L163(var Res: Text)
    var
        T: Record "LT CTX SC 163";
    begin
        Res := Format(T.Count());
    end;

    local procedure S163()
    var
        T: Record "LT CTX SC 163";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W163()
    var
        T: Record "LT CTX SC 163";
    begin
        T.Init(); T.PK := 2; T.Insert();
    end;

    local procedure E164(var Res: Text)
    var
        T: Record "LT CTX SC 164";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L164(var Res: Text)
    var
        T: Record "LT CTX SC 164";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S164()
    var
        T: Record "LT CTX SC 164";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W164()
    var
        T: Record "LT CTX SC 164";
    begin
        T.Init(); T.PK := 2; T.Insert();
    end;

    local procedure E165(var Res: Text)
    var
        T: Record "LT CTX SC 165";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L165(var Res: Text)
    var
        T: Record "LT CTX SC 165";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S165()
    var
        T: Record "LT CTX SC 165";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W165()
    var
        T: Record "LT CTX SC 165";
    begin
        T.Init(); T.PK := 2; T.Insert();
    end;

    local procedure E166(var Res: Text)
    var
        T: Record "LT CTX SC 166";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L166(var Res: Text)
    var
        T: Record "LT CTX SC 166";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S166()
    var
        T: Record "LT CTX SC 166";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W166()
    var
        T: Record "LT CTX SC 166";
    begin
        T.Init(); T.PK := 2; T.Insert();
    end;

    local procedure E167(var Res: Text)
    var
        T: Record "LT CTX SC 167";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L167(var Res: Text)
    var
        T: Record "LT CTX SC 167";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S167()
    var
        T: Record "LT CTX SC 167";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W167()
    var
        T: Record "LT CTX SC 167";
    begin
        T.Init(); T.PK := 2; T.Insert();
    end;

    local procedure E168(var Res: Text)
    var
        T: Record "LT CTX SC 168";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L168(var Res: Text)
    var
        T: Record "LT CTX SC 168";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S168()
    var
        T: Record "LT CTX SC 168";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W168()
    var
        T: Record "LT CTX SC 168";
    begin
        T.Init(); T.PK := 2; T.Insert();
    end;

    local procedure E169(var Res: Text)
    var
        T: Record "LT CTX SC 169";
    begin
        Res := Format(T.Count());
    end;

    local procedure L169(var Res: Text)
    var
        T: Record "LT CTX SC 169";
    begin
        Res := Format(T.Count());
    end;

    local procedure S169()
    var
        T: Record "LT CTX SC 169";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W169()
    var
        T: Record "LT CTX SC 169";
    begin
        T.PK := 1; T.V := 7; T.Modify();
    end;

    local procedure E170(var Res: Text)
    var
        T: Record "LT CTX SC 170";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L170(var Res: Text)
    var
        T: Record "LT CTX SC 170";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S170()
    var
        T: Record "LT CTX SC 170";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W170()
    var
        T: Record "LT CTX SC 170";
    begin
        T.PK := 1; T.V := 7; T.Modify();
    end;

    local procedure E171(var Res: Text)
    var
        T: Record "LT CTX SC 171";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L171(var Res: Text)
    var
        T: Record "LT CTX SC 171";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S171()
    var
        T: Record "LT CTX SC 171";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W171()
    var
        T: Record "LT CTX SC 171";
    begin
        T.PK := 1; T.V := 7; T.Modify();
    end;

    local procedure E172(var Res: Text)
    var
        T: Record "LT CTX SC 172";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L172(var Res: Text)
    var
        T: Record "LT CTX SC 172";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S172()
    var
        T: Record "LT CTX SC 172";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W172()
    var
        T: Record "LT CTX SC 172";
    begin
        T.PK := 1; T.V := 7; T.Modify();
    end;

    local procedure E173(var Res: Text)
    var
        T: Record "LT CTX SC 173";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L173(var Res: Text)
    var
        T: Record "LT CTX SC 173";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S173()
    var
        T: Record "LT CTX SC 173";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W173()
    var
        T: Record "LT CTX SC 173";
    begin
        T.PK := 1; T.V := 7; T.Modify();
    end;

    local procedure E174(var Res: Text)
    var
        T: Record "LT CTX SC 174";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L174(var Res: Text)
    var
        T: Record "LT CTX SC 174";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S174()
    var
        T: Record "LT CTX SC 174";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W174()
    var
        T: Record "LT CTX SC 174";
    begin
        T.PK := 1; T.V := 7; T.Modify();
    end;

    local procedure E175(var Res: Text)
    var
        T: Record "LT CTX SC 175";
    begin
        Res := Format(T.Count());
    end;

    local procedure L175(var Res: Text)
    var
        T: Record "LT CTX SC 175";
    begin
        Res := Format(T.Count());
    end;

    local procedure S175()
    var
        T: Record "LT CTX SC 175";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W175()
    var
        T: Record "LT CTX SC 175";
    begin
        T.PK := 1; T.Delete();
    end;

    local procedure E176(var Res: Text)
    var
        T: Record "LT CTX SC 176";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L176(var Res: Text)
    var
        T: Record "LT CTX SC 176";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S176()
    var
        T: Record "LT CTX SC 176";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W176()
    var
        T: Record "LT CTX SC 176";
    begin
        T.PK := 1; T.Delete();
    end;

    local procedure E177(var Res: Text)
    var
        T: Record "LT CTX SC 177";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L177(var Res: Text)
    var
        T: Record "LT CTX SC 177";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S177()
    var
        T: Record "LT CTX SC 177";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W177()
    var
        T: Record "LT CTX SC 177";
    begin
        T.PK := 1; T.Delete();
    end;

    local procedure E178(var Res: Text)
    var
        T: Record "LT CTX SC 178";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L178(var Res: Text)
    var
        T: Record "LT CTX SC 178";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S178()
    var
        T: Record "LT CTX SC 178";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W178()
    var
        T: Record "LT CTX SC 178";
    begin
        T.PK := 1; T.Delete();
    end;

    local procedure E179(var Res: Text)
    var
        T: Record "LT CTX SC 179";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L179(var Res: Text)
    var
        T: Record "LT CTX SC 179";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S179()
    var
        T: Record "LT CTX SC 179";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W179()
    var
        T: Record "LT CTX SC 179";
    begin
        T.PK := 1; T.Delete();
    end;

    local procedure E180(var Res: Text)
    var
        T: Record "LT CTX SC 180";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L180(var Res: Text)
    var
        T: Record "LT CTX SC 180";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S180()
    var
        T: Record "LT CTX SC 180";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure W180()
    var
        T: Record "LT CTX SC 180";
    begin
        T.PK := 1; T.Delete();
    end;

    local procedure E181(var Res: Text)
    var
        T: Record "LT CTX SC 181";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L181(var Res: Text)
    var
        T: Record "LT CTX SC 181";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S181()
    var
        T: Record "LT CTX SC 181";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure W181()
    var
        T: Record "LT CTX SC 181";
    begin
        T.PK := 2; T.V := 7; T.Modify();
    end;

    local procedure E182(var Res: Text)
    var
        T: Record "LT CTX SC 182";
    begin
        Res := Format(T.Count());
    end;

    local procedure L182(var Res: Text)
    var
        T: Record "LT CTX SC 182";
    begin
        Res := Format(T.Count());
    end;

    local procedure S182()
    var
        T: Record "LT CTX SC 182";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure W182()
    var
        T: Record "LT CTX SC 182";
    begin
        T.PK := 2; T.V := 7; T.Modify();
    end;

    local procedure E183(var Res: Text)
    var
        T: Record "LT CTX SC 183";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L183(var Res: Text)
    var
        T: Record "LT CTX SC 183";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S183()
    var
        T: Record "LT CTX SC 183";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure W183()
    var
        T: Record "LT CTX SC 183";
    begin
        T.PK := 2; T.Delete();
    end;

    local procedure E184(var Res: Text)
    var
        T: Record "LT CTX SC 184";
    begin
        Res := Format(T.Count());
    end;

    local procedure L184(var Res: Text)
    var
        T: Record "LT CTX SC 184";
    begin
        Res := Format(T.Count());
    end;

    local procedure S184()
    var
        T: Record "LT CTX SC 184";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure W184()
    var
        T: Record "LT CTX SC 184";
    begin
        T.PK := 2; T.Delete();
    end;

    local procedure L185(var Res: Text)
    var
        T: Record "LT CTX SC 185";
    begin
        Res := Format(T.Count());
    end;

    local procedure S185()
    var
        T: Record "LT CTX SC 185";
    begin
        T.DeleteAll();
    end;

    local procedure E186(var Res: Text)
    var
        T: Record "LT CTX SC 186";
    begin
        Res := Format(T.Count());
    end;

    local procedure L186(var Res: Text)
    var
        T: Record "LT CTX SC 186";
    begin
        Res := Format(T.Count());
    end;

    local procedure S186()
    var
        T: Record "LT CTX SC 186";
    begin
        T.DeleteAll();
    end;

    local procedure L187(var Res: Text)
    var
        T: Record "LT CTX SC 187";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S187()
    var
        T: Record "LT CTX SC 187";
    begin
        T.DeleteAll();
    end;

    local procedure E188(var Res: Text)
    var
        T: Record "LT CTX SC 188";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L188(var Res: Text)
    var
        T: Record "LT CTX SC 188";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S188()
    var
        T: Record "LT CTX SC 188";
    begin
        T.DeleteAll();
    end;

    local procedure L189(var Res: Text)
    var
        T: Record "LT CTX SC 189";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S189()
    var
        T: Record "LT CTX SC 189";
    begin
        T.DeleteAll();
    end;

    local procedure E190(var Res: Text)
    var
        T: Record "LT CTX SC 190";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L190(var Res: Text)
    var
        T: Record "LT CTX SC 190";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S190()
    var
        T: Record "LT CTX SC 190";
    begin
        T.DeleteAll();
    end;

    local procedure L191(var Res: Text)
    var
        T: Record "LT CTX SC 191";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S191()
    var
        T: Record "LT CTX SC 191";
    begin
        T.DeleteAll();
    end;

    local procedure E192(var Res: Text)
    var
        T: Record "LT CTX SC 192";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L192(var Res: Text)
    var
        T: Record "LT CTX SC 192";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S192()
    var
        T: Record "LT CTX SC 192";
    begin
        T.DeleteAll();
    end;

    local procedure L193(var Res: Text)
    var
        T: Record "LT CTX SC 193";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S193()
    var
        T: Record "LT CTX SC 193";
    begin
        T.DeleteAll();
    end;

    local procedure E194(var Res: Text)
    var
        T: Record "LT CTX SC 194";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure L194(var Res: Text)
    var
        T: Record "LT CTX SC 194";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S194()
    var
        T: Record "LT CTX SC 194";
    begin
        T.DeleteAll();
    end;

    local procedure L195(var Res: Text)
    var
        T: Record "LT CTX SC 195";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S195()
    var
        T: Record "LT CTX SC 195";
    begin
        T.DeleteAll();
    end;

    local procedure E196(var Res: Text)
    var
        T: Record "LT CTX SC 196";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L196(var Res: Text)
    var
        T: Record "LT CTX SC 196";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S196()
    var
        T: Record "LT CTX SC 196";
    begin
        T.DeleteAll();
    end;

    local procedure E197(var Res: Text)
    var
        T: Record "LT CTX SC 197";
    begin
        Res := Format(T.Count());
    end;

    local procedure L197(var Res: Text)
    var
        T: Record "LT CTX SC 197";
    begin
        Res := Format(T.Count());
    end;

    local procedure S197()
    var
        T: Record "LT CTX SC 197";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E198(var Res: Text)
    var
        T: Record "LT CTX SC 198";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L198(var Res: Text)
    var
        T: Record "LT CTX SC 198";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S198()
    var
        T: Record "LT CTX SC 198";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E199(var Res: Text)
    var
        T: Record "LT CTX SC 199";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L199(var Res: Text)
    var
        T: Record "LT CTX SC 199";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S199()
    var
        T: Record "LT CTX SC 199";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E200(var Res: Text)
    var
        T: Record "LT CTX SC 200";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L200(var Res: Text)
    var
        T: Record "LT CTX SC 200";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S200()
    var
        T: Record "LT CTX SC 200";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E201(var Res: Text)
    var
        T: Record "LT CTX SC 201";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L201(var Res: Text)
    var
        T: Record "LT CTX SC 201";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S201()
    var
        T: Record "LT CTX SC 201";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E202(var Res: Text)
    var
        T: Record "LT CTX SC 202";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L202(var Res: Text)
    var
        T: Record "LT CTX SC 202";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S202()
    var
        T: Record "LT CTX SC 202";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E203(var Res: Text)
    var
        T: Record "LT CTX SC 203";
    begin
        Res := Format(T.Count());
    end;

    local procedure L203(var Res: Text)
    var
        T: Record "LT CTX SC 203";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S203()
    var
        T: Record "LT CTX SC 203";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E204(var Res: Text)
    var
        T: Record "LT CTX SC 204";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L204(var Res: Text)
    var
        T: Record "LT CTX SC 204";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S204()
    var
        T: Record "LT CTX SC 204";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E205(var Res: Text)
    var
        T: Record "LT CTX SC 205";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L205(var Res: Text)
    var
        T: Record "LT CTX SC 205";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S205()
    var
        T: Record "LT CTX SC 205";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E206(var Res: Text)
    var
        T: Record "LT CTX SC 206";
    begin
        Res := Format(T.Count());
    end;

    local procedure L206(var Res: Text)
    var
        T: Record "LT CTX SC 206";
    begin
        Res := Format(T.Count());
    end;

    local procedure S206()
    var
        T: Record "LT CTX SC 206";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E207(var Res: Text)
    var
        T: Record "LT CTX SC 207";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L207(var Res: Text)
    var
        T: Record "LT CTX SC 207";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S207()
    var
        T: Record "LT CTX SC 207";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E208(var Res: Text)
    var
        T: Record "LT CTX SC 208";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L208(var Res: Text)
    var
        T: Record "LT CTX SC 208";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S208()
    var
        T: Record "LT CTX SC 208";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E209(var Res: Text)
    var
        T: Record "LT CTX SC 209";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L209(var Res: Text)
    var
        T: Record "LT CTX SC 209";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S209()
    var
        T: Record "LT CTX SC 209";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E210(var Res: Text)
    var
        T: Record "LT CTX SC 210";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L210(var Res: Text)
    var
        T: Record "LT CTX SC 210";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S210()
    var
        T: Record "LT CTX SC 210";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E211(var Res: Text)
    var
        T: Record "LT CTX SC 211";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L211(var Res: Text)
    var
        T: Record "LT CTX SC 211";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S211()
    var
        T: Record "LT CTX SC 211";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E212(var Res: Text)
    var
        T: Record "LT CTX SC 212";
    begin
        Res := Format(T.Count());
    end;

    local procedure L212(var Res: Text)
    var
        T: Record "LT CTX SC 212";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S212()
    var
        T: Record "LT CTX SC 212";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E213(var Res: Text)
    var
        T: Record "LT CTX SC 213";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L213(var Res: Text)
    var
        T: Record "LT CTX SC 213";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S213()
    var
        T: Record "LT CTX SC 213";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E214(var Res: Text)
    var
        T: Record "LT CTX SC 214";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L214(var Res: Text)
    var
        T: Record "LT CTX SC 214";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S214()
    var
        T: Record "LT CTX SC 214";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L215(var Res: Text)
    var
        T: Record "LT CTX SC 215";
    begin
        Res := Format(T.Count());
    end;

    local procedure S215()
    var
        T: Record "LT CTX SC 215";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E216(var Res: Text)
    var
        T: Record "LT CTX SC 216";
    begin
        Res := Format(T.Count());
    end;

    local procedure L216(var Res: Text)
    var
        T: Record "LT CTX SC 216";
    begin
        Res := Format(T.Count());
    end;

    local procedure S216()
    var
        T: Record "LT CTX SC 216";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L217(var Res: Text)
    var
        T: Record "LT CTX SC 217";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S217()
    var
        T: Record "LT CTX SC 217";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E218(var Res: Text)
    var
        T: Record "LT CTX SC 218";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L218(var Res: Text)
    var
        T: Record "LT CTX SC 218";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S218()
    var
        T: Record "LT CTX SC 218";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L219(var Res: Text)
    var
        T: Record "LT CTX SC 219";
    begin
        Res := Format(T.Count());
    end;

    local procedure S219()
    var
        T: Record "LT CTX SC 219";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E220(var Res: Text)
    var
        T: Record "LT CTX SC 220";
    begin
        Res := Format(T.Count());
    end;

    local procedure L220(var Res: Text)
    var
        T: Record "LT CTX SC 220";
    begin
        Res := Format(T.Count());
    end;

    local procedure S220()
    var
        T: Record "LT CTX SC 220";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L221(var Res: Text)
    var
        T: Record "LT CTX SC 221";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S221()
    var
        T: Record "LT CTX SC 221";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E222(var Res: Text)
    var
        T: Record "LT CTX SC 222";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L222(var Res: Text)
    var
        T: Record "LT CTX SC 222";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S222()
    var
        T: Record "LT CTX SC 222";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L223(var Res: Text)
    var
        T: Record "LT CTX SC 223";
    begin
        Res := Format(T.Count());
    end;

    local procedure S223()
    var
        T: Record "LT CTX SC 223";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E224(var Res: Text)
    var
        T: Record "LT CTX SC 224";
    begin
        Res := Format(T.Count());
    end;

    local procedure L224(var Res: Text)
    var
        T: Record "LT CTX SC 224";
    begin
        Res := Format(T.Count());
    end;

    local procedure S224()
    var
        T: Record "LT CTX SC 224";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L225(var Res: Text)
    var
        T: Record "LT CTX SC 225";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S225()
    var
        T: Record "LT CTX SC 225";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E226(var Res: Text)
    var
        T: Record "LT CTX SC 226";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L226(var Res: Text)
    var
        T: Record "LT CTX SC 226";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S226()
    var
        T: Record "LT CTX SC 226";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L227(var Res: Text)
    var
        T: Record "LT CTX SC 227";
    begin
        Res := Format(T.Count());
    end;

    local procedure S227()
    var
        T: Record "LT CTX SC 227";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E228(var Res: Text)
    var
        T: Record "LT CTX SC 228";
    begin
        Res := Format(T.Count());
    end;

    local procedure L228(var Res: Text)
    var
        T: Record "LT CTX SC 228";
    begin
        Res := Format(T.Count());
    end;

    local procedure S228()
    var
        T: Record "LT CTX SC 228";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L229(var Res: Text)
    var
        T: Record "LT CTX SC 229";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S229()
    var
        T: Record "LT CTX SC 229";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E230(var Res: Text)
    var
        T: Record "LT CTX SC 230";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L230(var Res: Text)
    var
        T: Record "LT CTX SC 230";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S230()
    var
        T: Record "LT CTX SC 230";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L231(var Res: Text)
    var
        T: Record "LT CTX SC 231";
    begin
        Res := Format(T.Count());
    end;

    local procedure S231()
    var
        T: Record "LT CTX SC 231";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E232(var Res: Text)
    var
        T: Record "LT CTX SC 232";
    begin
        Res := Format(T.Count());
    end;

    local procedure L232(var Res: Text)
    var
        T: Record "LT CTX SC 232";
    begin
        Res := Format(T.Count());
    end;

    local procedure S232()
    var
        T: Record "LT CTX SC 232";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L233(var Res: Text)
    var
        T: Record "LT CTX SC 233";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S233()
    var
        T: Record "LT CTX SC 233";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E234(var Res: Text)
    var
        T: Record "LT CTX SC 234";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L234(var Res: Text)
    var
        T: Record "LT CTX SC 234";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S234()
    var
        T: Record "LT CTX SC 234";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L235(var Res: Text)
    var
        T: Record "LT CTX SC 235";
    begin
        Res := Format(T.Count());
    end;

    local procedure S235()
    var
        T: Record "LT CTX SC 235";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E236(var Res: Text)
    var
        T: Record "LT CTX SC 236";
    begin
        Res := Format(T.Count());
    end;

    local procedure L236(var Res: Text)
    var
        T: Record "LT CTX SC 236";
    begin
        Res := Format(T.Count());
    end;

    local procedure S236()
    var
        T: Record "LT CTX SC 236";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L237(var Res: Text)
    var
        T: Record "LT CTX SC 237";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S237()
    var
        T: Record "LT CTX SC 237";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E238(var Res: Text)
    var
        T: Record "LT CTX SC 238";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L238(var Res: Text)
    var
        T: Record "LT CTX SC 238";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S238()
    var
        T: Record "LT CTX SC 238";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L239(var Res: Text)
    var
        T: Record "LT CTX SC 239";
    begin
        Res := Format(T.Count());
    end;

    local procedure S239()
    var
        T: Record "LT CTX SC 239";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E240(var Res: Text)
    var
        T: Record "LT CTX SC 240";
    begin
        Res := Format(T.Count());
    end;

    local procedure L240(var Res: Text)
    var
        T: Record "LT CTX SC 240";
    begin
        Res := Format(T.Count());
    end;

    local procedure S240()
    var
        T: Record "LT CTX SC 240";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L241(var Res: Text)
    var
        T: Record "LT CTX SC 241";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S241()
    var
        T: Record "LT CTX SC 241";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E242(var Res: Text)
    var
        T: Record "LT CTX SC 242";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L242(var Res: Text)
    var
        T: Record "LT CTX SC 242";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S242()
    var
        T: Record "LT CTX SC 242";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L243(var Res: Text)
    var
        T: Record "LT CTX SC 243";
    begin
        Res := Format(T.Count());
    end;

    local procedure S243()
    var
        T: Record "LT CTX SC 243";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E244(var Res: Text)
    var
        T: Record "LT CTX SC 244";
    begin
        Res := Format(T.Count());
    end;

    local procedure L244(var Res: Text)
    var
        T: Record "LT CTX SC 244";
    begin
        Res := Format(T.Count());
    end;

    local procedure S244()
    var
        T: Record "LT CTX SC 244";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L245(var Res: Text)
    var
        T: Record "LT CTX SC 245";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S245()
    var
        T: Record "LT CTX SC 245";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E246(var Res: Text)
    var
        T: Record "LT CTX SC 246";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L246(var Res: Text)
    var
        T: Record "LT CTX SC 246";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S246()
    var
        T: Record "LT CTX SC 246";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L247(var Res: Text)
    var
        T: Record "LT CTX SC 247";
    begin
        Res := Format(T.Count());
    end;

    local procedure S247()
    var
        T: Record "LT CTX SC 247";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E248(var Res: Text)
    var
        T: Record "LT CTX SC 248";
    begin
        Res := Format(T.Count());
    end;

    local procedure L248(var Res: Text)
    var
        T: Record "LT CTX SC 248";
    begin
        Res := Format(T.Count());
    end;

    local procedure S248()
    var
        T: Record "LT CTX SC 248";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L249(var Res: Text)
    var
        T: Record "LT CTX SC 249";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S249()
    var
        T: Record "LT CTX SC 249";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E250(var Res: Text)
    var
        T: Record "LT CTX SC 250";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L250(var Res: Text)
    var
        T: Record "LT CTX SC 250";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S250()
    var
        T: Record "LT CTX SC 250";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 50 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure L251(var Res: Text)
    var
        T: Record "LT CTX SC 251";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S251()
    var
        T: Record "LT CTX SC 251";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L252(var Res: Text)
    var
        T: Record "LT CTX SC 252";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.Count());
    end;

    local procedure S252()
    var
        T: Record "LT CTX SC 252";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L253(var Res: Text)
    var
        T: Record "LT CTX SC 253";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S253()
    var
        T: Record "LT CTX SC 253";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L254(var Res: Text)
    var
        T: Record "LT CTX SC 254";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S254()
    var
        T: Record "LT CTX SC 254";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L255(var Res: Text)
    var
        T: Record "LT CTX SC 255";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.Count());
    end;

    local procedure S255()
    var
        T: Record "LT CTX SC 255";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L256(var Res: Text)
    var
        T: Record "LT CTX SC 256";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S256()
    var
        T: Record "LT CTX SC 256";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L257(var Res: Text)
    var
        T: Record "LT CTX SC 257";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock; Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S257()
    var
        T: Record "LT CTX SC 257";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L258(var Res: Text)
    var
        T: Record "LT CTX SC 258";
    begin
        CurrentTransactionType(TransactionType::Snapshot); Res := Format(T.Count());
    end;

    local procedure S258()
    var
        T: Record "LT CTX SC 258";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L259(var Res: Text)
    var
        T: Record "LT CTX SC 259";
    begin
        Res := Format(T.Get(99), 0, 9);
    end;

    local procedure S259()
    var
        T: Record "LT CTX SC 259";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure G260(var Res: Text)
    var
        T: Record "LT CTX SC 260";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S260()
    var
        T: Record "LT CTX SC 260";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
    end;

    local procedure G261(var Res: Text)
    var
        T: Record "LT CTX SC 261";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S261()
    var
        T: Record "LT CTX SC 261";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
    end;

    local procedure E262(var Res: Text)
    var
        T: Record "LT CTX SC 262";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L262(var Res: Text)
    var
        T: Record "LT CTX SC 262";
    begin
        Res := Format(T.Count());
    end;

    local procedure S262()
    var
        T: Record "LT CTX SC 262";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E263(var Res: Text)
    var
        T: Record "LT CTX SC 263";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L263(var Res: Text)
    var
        T: Record "LT CTX SC 263";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S263()
    var
        T: Record "LT CTX SC 263";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E264(var Res: Text)
    var
        T: Record "LT CTX SC 264";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L264(var Res: Text)
    var
        T: Record "LT CTX SC 264";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S264()
    var
        T: Record "LT CTX SC 264";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E265(var Res: Text)
    var
        T: Record "LT CTX SC 265";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L265(var Res: Text)
    var
        T: Record "LT CTX SC 265";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S265()
    var
        T: Record "LT CTX SC 265";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E266(var Res: Text)
    var
        T: Record "LT CTX SC 266";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L266(var Res: Text)
    var
        T: Record "LT CTX SC 266";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S266()
    var
        T: Record "LT CTX SC 266";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E267(var Res: Text)
    var
        T: Record "LT CTX SC 267";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L267(var Res: Text)
    var
        T: Record "LT CTX SC 267";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S267()
    var
        T: Record "LT CTX SC 267";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E268(var Res: Text)
    var
        T: Record "LT CTX SC 268";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L268(var Res: Text)
    var
        T: Record "LT CTX SC 268";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S268()
    var
        T: Record "LT CTX SC 268";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E269(var Res: Text)
    var
        T: Record "LT CTX SC 269";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L269(var Res: Text)
    var
        T: Record "LT CTX SC 269";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S269()
    var
        T: Record "LT CTX SC 269";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E270(var Res: Text)
    var
        T: Record "LT CTX SC 270";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L270(var Res: Text)
    var
        T: Record "LT CTX SC 270";
    begin
        Res := Format(T.Count());
    end;

    local procedure S270()
    var
        T: Record "LT CTX SC 270";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E271(var Res: Text)
    var
        T: Record "LT CTX SC 271";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L271(var Res: Text)
    var
        T: Record "LT CTX SC 271";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S271()
    var
        T: Record "LT CTX SC 271";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E272(var Res: Text)
    var
        T: Record "LT CTX SC 272";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L272(var Res: Text)
    var
        T: Record "LT CTX SC 272";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S272()
    var
        T: Record "LT CTX SC 272";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E273(var Res: Text)
    var
        T: Record "LT CTX SC 273";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L273(var Res: Text)
    var
        T: Record "LT CTX SC 273";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S273()
    var
        T: Record "LT CTX SC 273";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E274(var Res: Text)
    var
        T: Record "LT CTX SC 274";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L274(var Res: Text)
    var
        T: Record "LT CTX SC 274";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S274()
    var
        T: Record "LT CTX SC 274";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E275(var Res: Text)
    var
        T: Record "LT CTX SC 275";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L275(var Res: Text)
    var
        T: Record "LT CTX SC 275";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S275()
    var
        T: Record "LT CTX SC 275";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 2 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E276(var Res: Text)
    var
        T: Record "LT CTX SC 276";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L276(var Res: Text)
    var
        T: Record "LT CTX SC 276";
    begin
        Res := Format(T.Count());
    end;

    local procedure S276()
    var
        T: Record "LT CTX SC 276";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E277(var Res: Text)
    var
        T: Record "LT CTX SC 277";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L277(var Res: Text)
    var
        T: Record "LT CTX SC 277";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S277()
    var
        T: Record "LT CTX SC 277";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E278(var Res: Text)
    var
        T: Record "LT CTX SC 278";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L278(var Res: Text)
    var
        T: Record "LT CTX SC 278";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S278()
    var
        T: Record "LT CTX SC 278";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E279(var Res: Text)
    var
        T: Record "LT CTX SC 279";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L279(var Res: Text)
    var
        T: Record "LT CTX SC 279";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S279()
    var
        T: Record "LT CTX SC 279";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E280(var Res: Text)
    var
        T: Record "LT CTX SC 280";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L280(var Res: Text)
    var
        T: Record "LT CTX SC 280";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S280()
    var
        T: Record "LT CTX SC 280";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E281(var Res: Text)
    var
        T: Record "LT CTX SC 281";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L281(var Res: Text)
    var
        T: Record "LT CTX SC 281";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S281()
    var
        T: Record "LT CTX SC 281";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E282(var Res: Text)
    var
        T: Record "LT CTX SC 282";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L282(var Res: Text)
    var
        T: Record "LT CTX SC 282";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S282()
    var
        T: Record "LT CTX SC 282";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E283(var Res: Text)
    var
        T: Record "LT CTX SC 283";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L283(var Res: Text)
    var
        T: Record "LT CTX SC 283";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S283()
    var
        T: Record "LT CTX SC 283";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E284(var Res: Text)
    var
        T: Record "LT CTX SC 284";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L284(var Res: Text)
    var
        T: Record "LT CTX SC 284";
    begin
        Res := Format(T.Count());
    end;

    local procedure S284()
    var
        T: Record "LT CTX SC 284";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E285(var Res: Text)
    var
        T: Record "LT CTX SC 285";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L285(var Res: Text)
    var
        T: Record "LT CTX SC 285";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S285()
    var
        T: Record "LT CTX SC 285";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E286(var Res: Text)
    var
        T: Record "LT CTX SC 286";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L286(var Res: Text)
    var
        T: Record "LT CTX SC 286";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S286()
    var
        T: Record "LT CTX SC 286";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E287(var Res: Text)
    var
        T: Record "LT CTX SC 287";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L287(var Res: Text)
    var
        T: Record "LT CTX SC 287";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S287()
    var
        T: Record "LT CTX SC 287";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E288(var Res: Text)
    var
        T: Record "LT CTX SC 288";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L288(var Res: Text)
    var
        T: Record "LT CTX SC 288";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S288()
    var
        T: Record "LT CTX SC 288";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure E289(var Res: Text)
    var
        T: Record "LT CTX SC 289";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L289(var Res: Text)
    var
        T: Record "LT CTX SC 289";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S289()
    var
        T: Record "LT CTX SC 289";
        K: Integer;
    begin
        T.DeleteAll();
        for K := 1 to 200 do begin
            T.PK := K;
            T.V := K;
            T.Insert();
        end;
    end;

    local procedure S290()
    var
        T: Record "LT CTX SC 290";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L290(var Res: Text)
    var
        T: Record "LT CTX SC 290";
    begin
        Res := Format(T.Count());
    end;

    local procedure S291()
    var
        T: Record "LT CTX SC 291";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L291(var Res: Text)
    var
        T: Record "LT CTX SC 291";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S292()
    var
        T: Record "LT CTX SC 292";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L292(var Res: Text)
    var
        T: Record "LT CTX SC 292";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S293()
    var
        T: Record "LT CTX SC 293";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L293(var Res: Text)
    var
        T: Record "LT CTX SC 293";
    begin
        Res := Format(T.Count());
    end;

    local procedure S294()
    var
        T: Record "LT CTX SC 294";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L294(var Res: Text)
    var
        T: Record "LT CTX SC 294";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S295()
    var
        T: Record "LT CTX SC 295";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L295(var Res: Text)
    var
        T: Record "LT CTX SC 295";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S296()
    var
        T: Record "LT CTX SC 296";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
    end;

    local procedure L296(var Res: Text)
    var
        T: Record "LT CTX SC 296";
    begin
        Res := Format(T.Count());
    end;

    local procedure S297()
    var
        T: Record "LT CTX SC 297";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
    end;

    local procedure L297(var Res: Text)
    var
        T: Record "LT CTX SC 297";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S298()
    var
        T: Record "LT CTX SC 298";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
    end;

    local procedure L298(var Res: Text)
    var
        T: Record "LT CTX SC 298";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure U299()
    var
        T: Record "LT CTX SC 299";
    begin
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
    end;

    local procedure S299()
    begin
    end;

    local procedure L299(var Res: Text)
    var
        T: Record "LT CTX SC 299";
    begin
        Res := Format(T.Count());
    end;

    local procedure U300()
    var
        T: Record "LT CTX SC 300";
    begin
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
    end;

    local procedure S300()
    begin
    end;

    local procedure L300(var Res: Text)
    var
        T: Record "LT CTX SC 300";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure U301()
    var
        T: Record "LT CTX SC 301";
    begin
        T.PK := 1;
        T.Insert();
        T.Delete();
        Commit();
    end;

    local procedure S301()
    begin
    end;

    local procedure L301(var Res: Text)
    var
        T: Record "LT CTX SC 301";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure U302()
    var
        T: Record "LT CTX SC 302";
    begin
        T.PK := 1;
        T.Insert();
        T.Delete();
    end;

    local procedure S302()
    begin
    end;

    local procedure L302(var Res: Text)
    var
        T: Record "LT CTX SC 302";
    begin
        Res := Format(T.Count());
    end;

    local procedure U303()
    var
        T: Record "LT CTX SC 303";
    begin
        T.PK := 1;
        T.Insert();
        T.Delete();
    end;

    local procedure S303()
    begin
    end;

    local procedure L303(var Res: Text)
    var
        T: Record "LT CTX SC 303";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure U304()
    var
        T: Record "LT CTX SC 304";
    begin
        T.PK := 1;
        T.Insert();
        T.Delete();
    end;

    local procedure S304()
    begin
    end;

    local procedure L304(var Res: Text)
    var
        T: Record "LT CTX SC 304";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S305()
    var
        T: Record "LT CTX SC 305";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L305(var Res: Text)
    var
        T: Record "LT CTX SC 305";
    begin
        Res := Format(T.Count());
    end;

    local procedure S306()
    var
        T: Record "LT CTX SC 306";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L306(var Res: Text)
    var
        T: Record "LT CTX SC 306";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S307()
    var
        T: Record "LT CTX SC 307";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L307(var Res: Text)
    var
        T: Record "LT CTX SC 307";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S308()
    var
        T: Record "LT CTX SC 308";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.Insert();
        Commit();
    end;

    local procedure L308(var Res: Text)
    begin
        Res := 'set';
    end;
}
