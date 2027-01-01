// The tables and reads of "LT CTX Table Kind Tests" (99506): kinds of tables, large results and OnAfterInitialization.
// One table per cell, so that no cell sees what another cell left in the server data cache. The "LT CTX Rows" tables are the exception:
// they are filled once per test codeunit, and each cell reads them with a filter of its own (V <> -cell), so it has a query of its own.
// Cells on virtual and platform tables need no table. Later reads are called from "LT CTX XA State" (op PL:n).
table 197900 "LT CTX Rows 1000"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

table 197901 "LT CTX Rows 1024"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

table 197902 "LT CTX Rows 1025"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

table 197903 "LT CTX Rows 5000"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

table 197904 "LT CTX Rows W1024"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F1; Text[100]) { }
        field(4; F2; Text[100]) { }
        field(5; F3; Text[100]) { }
        field(6; F4; Text[100]) { }
        field(7; F5; Text[100]) { }
        field(8; F6; Text[100]) { }
        field(9; F7; Text[100]) { }
        field(10; F8; Text[100]) { }
        field(11; F9; Text[100]) { }
        field(12; F10; Text[100]) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

table 197905 "LT CTX Rows W2000"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F1; Text[100]) { }
        field(4; F2; Text[100]) { }
        field(5; F3; Text[100]) { }
        field(6; F4; Text[100]) { }
        field(7; F5; Text[100]) { }
        field(8; F6; Text[100]) { }
        field(9; F7; Text[100]) { }
        field(10; F8; Text[100]) { }
        field(11; F9; Text[100]) { }
        field(12; F10; Text[100]) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_CN
table 197308 "LT CTX SC 309"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_FF
table 197309 "LT CTX SC 310"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_IE
table 197310 "LT CTX SC 311"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_GT
table 197311 "LT CTX SC 312"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_CN_AGAIN
table 197312 "LT CTX SC 313"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_FF_AGAIN
table 197313 "LT CTX SC 314"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_IE_AGAIN
table 197314 "LT CTX SC 315"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_GT_AGAIN
table 197315 "LT CTX SC 316"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_CN_FILT
table 197316 "LT CTX SC 317"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_FF_FILT
table 197317 "LT CTX SC 318"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_IE_FILT
table 197318 "LT CTX SC 319"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// AUTO_GT_FILT
table 197319 "LT CTX SC 320"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { AutoIncrement = true; }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_CN
table 197320 "LT CTX SC 321"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_FF
table 197321 "LT CTX SC 322"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_IE
table 197322 "LT CTX SC 323"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_GT
table 197323 "LT CTX SC 324"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_CN_AGAIN
table 197324 "LT CTX SC 325"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_FF_AGAIN
table 197325 "LT CTX SC 326"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_IE_AGAIN
table 197326 "LT CTX SC 327"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_GT_AGAIN
table 197327 "LT CTX SC 328"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_CN_FILT
table 197328 "LT CTX SC 329"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_FF_FILT
table 197329 "LT CTX SC 330"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_IE_FILT
table 197330 "LT CTX SC 331"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// DPC_GT_FILT
table 197331 "LT CTX SC 332"
{
    DataPerCompany = true;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// EXT_CN
table 197332 "LT CTX SC 333"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197332 "LT CTX SC 333 X" extends "LT CTX SC 333"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_FF
table 197333 "LT CTX SC 334"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197333 "LT CTX SC 334 X" extends "LT CTX SC 334"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_IE
table 197334 "LT CTX SC 335"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197334 "LT CTX SC 335 X" extends "LT CTX SC 335"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_GT
table 197335 "LT CTX SC 336"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197335 "LT CTX SC 336 X" extends "LT CTX SC 336"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_CN_AGAIN
table 197336 "LT CTX SC 337"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197336 "LT CTX SC 337 X" extends "LT CTX SC 337"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_FF_AGAIN
table 197337 "LT CTX SC 338"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197337 "LT CTX SC 338 X" extends "LT CTX SC 338"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_IE_AGAIN
table 197338 "LT CTX SC 339"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197338 "LT CTX SC 339 X" extends "LT CTX SC 339"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_GT_AGAIN
table 197339 "LT CTX SC 340"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197339 "LT CTX SC 340 X" extends "LT CTX SC 340"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_CN_FILT
table 197340 "LT CTX SC 341"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197340 "LT CTX SC 341 X" extends "LT CTX SC 341"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_FF_FILT
table 197341 "LT CTX SC 342"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197341 "LT CTX SC 342 X" extends "LT CTX SC 342"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_IE_FILT
table 197342 "LT CTX SC 343"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197342 "LT CTX SC 343 X" extends "LT CTX SC 343"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// EXT_GT_FILT
table 197343 "LT CTX SC 344"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

tableextension 197343 "LT CTX SC 344 X" extends "LT CTX SC 344"
{
    fields
    {
        field(197000; X; Integer) { DataClassification = CustomerContent; }
    }
}

// FLOW_CN
table 197344 "LT CTX SC 345"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_FF
table 197345 "LT CTX SC 346"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_IE
table 197346 "LT CTX SC 347"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_GT
table 197347 "LT CTX SC 348"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_CN_AGAIN
table 197348 "LT CTX SC 349"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_FF_AGAIN
table 197349 "LT CTX SC 350"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_IE_AGAIN
table 197350 "LT CTX SC 351"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_GT_AGAIN
table 197351 "LT CTX SC 352"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_CN_FILT
table 197352 "LT CTX SC 353"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_FF_FILT
table 197353 "LT CTX SC 354"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_IE_FILT
table 197354 "LT CTX SC 355"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FLOW_GT_FILT
table 197355 "LT CTX SC 356"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_CN
table 197356 "LT CTX SC 357"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_FF
table 197357 "LT CTX SC 358"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_IE
table 197358 "LT CTX SC 359"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_GT
table 197359 "LT CTX SC 360"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_CN_AGAIN
table 197360 "LT CTX SC 361"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_FF_AGAIN
table 197361 "LT CTX SC 362"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_IE_AGAIN
table 197362 "LT CTX SC 363"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_GT_AGAIN
table 197363 "LT CTX SC 364"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_CN_FILT
table 197364 "LT CTX SC 365"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_FF_FILT
table 197365 "LT CTX SC 366"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_IE_FILT
table 197366 "LT CTX SC 367"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// BLOB_GT_FILT
table 197367 "LT CTX SC 368"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
        field(3; B; Blob) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_CN
table 197368 "LT CTX SC 369"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_FF
table 197369 "LT CTX SC 370"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_IE
table 197370 "LT CTX SC 371"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_GT
table 197371 "LT CTX SC 372"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_CN_AGAIN
table 197372 "LT CTX SC 373"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_FF_AGAIN
table 197373 "LT CTX SC 374"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_IE_AGAIN
table 197374 "LT CTX SC 375"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_GT_AGAIN
table 197375 "LT CTX SC 376"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_CN_FILT
table 197376 "LT CTX SC 377"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_FF_FILT
table 197377 "LT CTX SC 378"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_IE_FILT
table 197378 "LT CTX SC 379"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// TEMP_GT_FILT
table 197379 "LT CTX SC 380"
{
    TableType = Temporary;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SIFT_CN
table 197380 "LT CTX SC 381"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_FF
table 197381 "LT CTX SC 382"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_IE
table 197382 "LT CTX SC 383"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_GT
table 197383 "LT CTX SC 384"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_CN_AGAIN
table 197384 "LT CTX SC 385"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_FF_AGAIN
table 197385 "LT CTX SC 386"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_IE_AGAIN
table 197386 "LT CTX SC 387"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_GT_AGAIN
table 197387 "LT CTX SC 388"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_CN_FILT
table 197388 "LT CTX SC 389"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_FF_FILT
table 197389 "LT CTX SC 390"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_IE_FILT
table 197390 "LT CTX SC 391"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// SIFT_GT_FILT
table 197391 "LT CTX SC 392"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V, PK) { SumIndexFields = V; MaintainSiftIndex = true; }
    }
}

// END50_CN
table 197602 "LT CTX SC 603"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END50_FF
table 197603 "LT CTX SC 604"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END50_FD
table 197604 "LT CTX SC 605"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END50_FS
table 197605 "LT CTX SC 606"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END50_IE
table 197606 "LT CTX SC 607"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END100_CN
table 197607 "LT CTX SC 608"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END100_FF
table 197608 "LT CTX SC 609"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END100_FD
table 197609 "LT CTX SC 610"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END100_FS
table 197610 "LT CTX SC 611"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END100_IE
table 197611 "LT CTX SC 612"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FF_KEEP
table 197627 "LT CTX SC 628"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FF_MARK
table 197628 "LT CTX SC 629"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FF_RU
table 197629 "LT CTX SC 630"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FF_UPDL
table 197630 "LT CTX SC 631"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FF_KEY2
table 197631 "LT CTX SC 632"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FL_KEEP
table 197632 "LT CTX SC 633"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FL_MARK
table 197633 "LT CTX SC 634"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FL_RU
table 197634 "LT CTX SC 635"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FL_UPDL
table 197635 "LT CTX SC 636"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_FL_KEY2
table 197636 "LT CTX SC 637"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_IE_KEEP
table 197637 "LT CTX SC 638"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_IE_MARK
table 197638 "LT CTX SC 639"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_IE_RU
table 197639 "LT CTX SC 640"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_IE_UPDL
table 197640 "LT CTX SC 641"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_IE_KEY2
table 197641 "LT CTX SC 642"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_GT_KEEP
table 197642 "LT CTX SC 643"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_GT_MARK
table 197643 "LT CTX SC 644"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_GT_RU
table 197644 "LT CTX SC 645"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_GT_UPDL
table 197645 "LT CTX SC 646"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// CN_GT_KEY2
table 197646 "LT CTX SC 647"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_CN_KEEP
table 197647 "LT CTX SC 648"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_CN_MARK
table 197648 "LT CTX SC 649"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_CN_RU
table 197649 "LT CTX SC 650"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_CN_UPDL
table 197650 "LT CTX SC 651"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_CN_KEY2
table 197651 "LT CTX SC 652"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_FL_KEEP
table 197652 "LT CTX SC 653"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_FL_MARK
table 197653 "LT CTX SC 654"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_FL_RU
table 197654 "LT CTX SC 655"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_FL_UPDL
table 197655 "LT CTX SC 656"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_FL_KEY2
table 197656 "LT CTX SC 657"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_IE_KEEP
table 197657 "LT CTX SC 658"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_IE_MARK
table 197658 "LT CTX SC 659"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_IE_RU
table 197659 "LT CTX SC 660"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_IE_UPDL
table 197660 "LT CTX SC 661"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_IE_KEY2
table 197661 "LT CTX SC 662"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_GT_KEEP
table 197662 "LT CTX SC 663"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_GT_MARK
table 197663 "LT CTX SC 664"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_GT_RU
table 197664 "LT CTX SC 665"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_GT_UPDL
table 197665 "LT CTX SC 666"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FF_GT_KEY2
table 197666 "LT CTX SC 667"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_CN_KEEP
table 197667 "LT CTX SC 668"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_CN_MARK
table 197668 "LT CTX SC 669"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_CN_RU
table 197669 "LT CTX SC 670"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_CN_UPDL
table 197670 "LT CTX SC 671"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_CN_KEY2
table 197671 "LT CTX SC 672"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_FF_KEEP
table 197672 "LT CTX SC 673"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_FF_MARK
table 197673 "LT CTX SC 674"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_FF_RU
table 197674 "LT CTX SC 675"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_FF_UPDL
table 197675 "LT CTX SC 676"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_FF_KEY2
table 197676 "LT CTX SC 677"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_IE_KEEP
table 197677 "LT CTX SC 678"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_IE_MARK
table 197678 "LT CTX SC 679"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_IE_RU
table 197679 "LT CTX SC 680"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_IE_UPDL
table 197680 "LT CTX SC 681"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_IE_KEY2
table 197681 "LT CTX SC 682"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_GT_KEEP
table 197682 "LT CTX SC 683"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_GT_MARK
table 197683 "LT CTX SC 684"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_GT_RU
table 197684 "LT CTX SC 685"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_GT_UPDL
table 197685 "LT CTX SC 686"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FL_GT_KEY2
table 197686 "LT CTX SC 687"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_CN_KEEP
table 197687 "LT CTX SC 688"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_CN_MARK
table 197688 "LT CTX SC 689"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_CN_RU
table 197689 "LT CTX SC 690"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_CN_UPDL
table 197690 "LT CTX SC 691"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_CN_KEY2
table 197691 "LT CTX SC 692"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FF_KEEP
table 197692 "LT CTX SC 693"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FF_MARK
table 197693 "LT CTX SC 694"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FF_RU
table 197694 "LT CTX SC 695"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FF_UPDL
table 197695 "LT CTX SC 696"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FF_KEY2
table 197696 "LT CTX SC 697"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FL_KEEP
table 197697 "LT CTX SC 698"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FL_MARK
table 197698 "LT CTX SC 699"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FL_RU
table 197699 "LT CTX SC 700"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FL_UPDL
table 197700 "LT CTX SC 701"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_FL_KEY2
table 197701 "LT CTX SC 702"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_IE_KEEP
table 197702 "LT CTX SC 703"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_IE_MARK
table 197703 "LT CTX SC 704"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_IE_RU
table 197704 "LT CTX SC 705"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_IE_UPDL
table 197705 "LT CTX SC 706"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_IE_KEY2
table 197706 "LT CTX SC 707"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_GT_KEEP
table 197707 "LT CTX SC 708"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_GT_MARK
table 197708 "LT CTX SC 709"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_GT_RU
table 197709 "LT CTX SC 710"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_GT_UPDL
table 197710 "LT CTX SC 711"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// GT_GT_KEY2
table 197711 "LT CTX SC 712"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_CN_KEEP
table 197712 "LT CTX SC 713"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_CN_MARK
table 197713 "LT CTX SC 714"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_CN_RU
table 197714 "LT CTX SC 715"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_CN_UPDL
table 197715 "LT CTX SC 716"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_CN_KEY2
table 197716 "LT CTX SC 717"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FF_KEEP
table 197717 "LT CTX SC 718"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FF_MARK
table 197718 "LT CTX SC 719"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FF_RU
table 197719 "LT CTX SC 720"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FF_UPDL
table 197720 "LT CTX SC 721"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FF_KEY2
table 197721 "LT CTX SC 722"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FL_KEEP
table 197722 "LT CTX SC 723"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FL_MARK
table 197723 "LT CTX SC 724"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FL_RU
table 197724 "LT CTX SC 725"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FL_UPDL
table 197725 "LT CTX SC 726"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_FL_KEY2
table 197726 "LT CTX SC 727"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_IE_KEEP
table 197727 "LT CTX SC 728"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_IE_MARK
table 197728 "LT CTX SC 729"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_IE_RU
table 197729 "LT CTX SC 730"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_IE_UPDL
table 197730 "LT CTX SC 731"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_IE_KEY2
table 197731 "LT CTX SC 732"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_GT_KEEP
table 197732 "LT CTX SC 733"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_GT_MARK
table 197733 "LT CTX SC 734"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_GT_RU
table 197734 "LT CTX SC 735"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_GT_UPDL
table 197735 "LT CTX SC 736"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// FN_GT_KEY2
table 197736 "LT CTX SC 737"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_NONE
table 197737 "LT CTX SC 738"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_CN
table 197738 "LT CTX SC 739"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_CN_AGAIN
table 197739 "LT CTX SC 740"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_CN_TWICE
table 197740 "LT CTX SC 741"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FF
table 197741 "LT CTX SC 742"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FF_AGAIN
table 197742 "LT CTX SC 743"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FF_TWICE
table 197743 "LT CTX SC 744"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FS
table 197744 "LT CTX SC 745"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FS_AGAIN
table 197745 "LT CTX SC 746"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FS_TWICE
table 197746 "LT CTX SC 747"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FN
table 197747 "LT CTX SC 748"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FN_AGAIN
table 197748 "LT CTX SC 749"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// SAMEEVENT_FN_TWICE
table 197749 "LT CTX SC 750"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_NONE
table 197750 "LT CTX SC 751"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_CN
table 197751 "LT CTX SC 752"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_CN_AGAIN
table 197752 "LT CTX SC 753"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_CN_TWICE
table 197753 "LT CTX SC 754"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FF
table 197754 "LT CTX SC 755"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FF_AGAIN
table 197755 "LT CTX SC 756"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FF_TWICE
table 197756 "LT CTX SC 757"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FS
table 197757 "LT CTX SC 758"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FS_AGAIN
table 197758 "LT CTX SC 759"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FS_TWICE
table 197759 "LT CTX SC 760"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FN
table 197760 "LT CTX SC 761"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FN_AGAIN
table 197761 "LT CTX SC 762"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// COMPANYOPEN_FN_TWICE
table 197762 "LT CTX SC 763"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// OPEN_FUNC_NONE
table 197763 "LT CTX SC 764"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// OPEN_FUNC_CN
table 197764 "LT CTX SC 765"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// OPEN_STMT_NONE
table 197765 "LT CTX SC 766"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// OPEN_STMT_CN
table 197766 "LT CTX SC 767"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// INIT_FUNC_NONE
table 197767 "LT CTX SC 768"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// INIT_FUNC_CN
table 197768 "LT CTX SC 769"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// INIT_STMT_NONE
table 197769 "LT CTX SC 770"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// INIT_STMT_CN
table 197770 "LT CTX SC 771"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// HALF1000_GT1
table 197832 "LT CTX SC 833"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// HALF1000_GT500
table 197833 "LT CTX SC 834"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// HALF1000_GT900
table 197834 "LT CTX SC 835"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END5000_GT1
table 197836 "LT CTX SC 837"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END5000_GT3000
table 197837 "LT CTX SC 838"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END1000_GT1
table 197839 "LT CTX SC 840"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

// END1000_GT900
table 197840 "LT CTX SC 841"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; V; Integer) { }
    }
    keys
    {
        key(K; PK) { }
        key(K2; V) { }
    }
}

codeunit 197398 "LT CTX XA Kind Ops"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    var
        Filled: List of [Integer];

    procedure Seed(N: Integer)
    begin
        case N of
            309:
                S309();
            310:
                S310();
            311:
                S311();
            312:
                S312();
            313:
                S313();
            314:
                S314();
            315:
                S315();
            316:
                S316();
            317:
                S317();
            318:
                S318();
            319:
                S319();
            320:
                S320();
            321:
                S321();
            322:
                S322();
            323:
                S323();
            324:
                S324();
            325:
                S325();
            326:
                S326();
            327:
                S327();
            328:
                S328();
            329:
                S329();
            330:
                S330();
            331:
                S331();
            332:
                S332();
            333:
                S333();
            334:
                S334();
            335:
                S335();
            336:
                S336();
            337:
                S337();
            338:
                S338();
            339:
                S339();
            340:
                S340();
            341:
                S341();
            342:
                S342();
            343:
                S343();
            344:
                S344();
            345:
                S345();
            346:
                S346();
            347:
                S347();
            348:
                S348();
            349:
                S349();
            350:
                S350();
            351:
                S351();
            352:
                S352();
            353:
                S353();
            354:
                S354();
            355:
                S355();
            356:
                S356();
            357:
                S357();
            358:
                S358();
            359:
                S359();
            360:
                S360();
            361:
                S361();
            362:
                S362();
            363:
                S363();
            364:
                S364();
            365:
                S365();
            366:
                S366();
            367:
                S367();
            368:
                S368();
            381:
                S381();
            382:
                S382();
            383:
                S383();
            384:
                S384();
            385:
                S385();
            386:
                S386();
            387:
                S387();
            388:
                S388();
            389:
                S389();
            390:
                S390();
            391:
                S391();
            392:
                S392();
            603:
                S603();
            604:
                S604();
            605:
                S605();
            606:
                S606();
            607:
                S607();
            608:
                S608();
            609:
                S609();
            610:
                S610();
            611:
                S611();
            612:
                S612();
            628:
                S628();
            629:
                S629();
            630:
                S630();
            631:
                S631();
            632:
                S632();
            633:
                S633();
            634:
                S634();
            635:
                S635();
            636:
                S636();
            637:
                S637();
            638:
                S638();
            639:
                S639();
            640:
                S640();
            641:
                S641();
            642:
                S642();
            643:
                S643();
            644:
                S644();
            645:
                S645();
            646:
                S646();
            647:
                S647();
            648:
                S648();
            649:
                S649();
            650:
                S650();
            651:
                S651();
            652:
                S652();
            653:
                S653();
            654:
                S654();
            655:
                S655();
            656:
                S656();
            657:
                S657();
            658:
                S658();
            659:
                S659();
            660:
                S660();
            661:
                S661();
            662:
                S662();
            663:
                S663();
            664:
                S664();
            665:
                S665();
            666:
                S666();
            667:
                S667();
            668:
                S668();
            669:
                S669();
            670:
                S670();
            671:
                S671();
            672:
                S672();
            673:
                S673();
            674:
                S674();
            675:
                S675();
            676:
                S676();
            677:
                S677();
            678:
                S678();
            679:
                S679();
            680:
                S680();
            681:
                S681();
            682:
                S682();
            683:
                S683();
            684:
                S684();
            685:
                S685();
            686:
                S686();
            687:
                S687();
            688:
                S688();
            689:
                S689();
            690:
                S690();
            691:
                S691();
            692:
                S692();
            693:
                S693();
            694:
                S694();
            695:
                S695();
            696:
                S696();
            697:
                S697();
            698:
                S698();
            699:
                S699();
            700:
                S700();
            701:
                S701();
            702:
                S702();
            703:
                S703();
            704:
                S704();
            705:
                S705();
            706:
                S706();
            707:
                S707();
            708:
                S708();
            709:
                S709();
            710:
                S710();
            711:
                S711();
            712:
                S712();
            713:
                S713();
            714:
                S714();
            715:
                S715();
            716:
                S716();
            717:
                S717();
            718:
                S718();
            719:
                S719();
            720:
                S720();
            721:
                S721();
            722:
                S722();
            723:
                S723();
            724:
                S724();
            725:
                S725();
            726:
                S726();
            727:
                S727();
            728:
                S728();
            729:
                S729();
            730:
                S730();
            731:
                S731();
            732:
                S732();
            733:
                S733();
            734:
                S734();
            735:
                S735();
            736:
                S736();
            737:
                S737();
            738:
                S738();
            739:
                S739();
            740:
                S740();
            741:
                S741();
            742:
                S742();
            743:
                S743();
            744:
                S744();
            745:
                S745();
            746:
                S746();
            747:
                S747();
            748:
                S748();
            749:
                S749();
            750:
                S750();
            751:
                S751();
            752:
                S752();
            753:
                S753();
            754:
                S754();
            755:
                S755();
            756:
                S756();
            757:
                S757();
            758:
                S758();
            759:
                S759();
            760:
                S760();
            761:
                S761();
            762:
                S762();
            763:
                S763();
            764:
                S764();
            765:
                S765();
            766:
                S766();
            767:
                S767();
            768:
                S768();
            769:
                S769();
            770:
                S770();
            771:
                S771();
            804:
                Rows1000();
            805:
                Rows1000();
            806:
                Rows1000();
            807:
                Rows1000();
            808:
                Rows1000();
            809:
                Rows5000();
            810:
                Rows5000();
            811:
                Rows5000();
            812:
                Rows5000();
            813:
                Rows5000();
            814:
                Rows1000();
            815:
                Rows1000();
            816:
                Rows1000();
            817:
                Rows1000();
            818:
                Rows1000();
            819:
                Rows1024();
            820:
                Rows1024();
            821:
                Rows1024();
            822:
                Rows1025();
            823:
                Rows1025();
            824:
                Rows1025();
            825:
                RowsW1024();
            826:
                RowsW1024();
            827:
                RowsW1024();
            828:
                RowsW2000();
            829:
                RowsW2000();
            830:
                RowsW2000();
            831:
                Rows5000();
            832:
                Rows1000();
            833:
                S833();
            834:
                S834();
            835:
                S835();
            836:
                Rows5000();
            837:
                S837();
            838:
                S838();
            839:
                Rows1000();
            840:
                S840();
            841:
                S841();
        end;
    end;

    procedure Early(N: Integer; var Res: Text)
    begin
        case N of
            313:
                E313(Res);
            314:
                E314(Res);
            315:
                E315(Res);
            316:
                E316(Res);
            317:
                E317(Res);
            318:
                E318(Res);
            319:
                E319(Res);
            320:
                E320(Res);
            325:
                E325(Res);
            326:
                E326(Res);
            327:
                E327(Res);
            328:
                E328(Res);
            329:
                E329(Res);
            330:
                E330(Res);
            331:
                E331(Res);
            332:
                E332(Res);
            337:
                E337(Res);
            338:
                E338(Res);
            339:
                E339(Res);
            340:
                E340(Res);
            341:
                E341(Res);
            342:
                E342(Res);
            343:
                E343(Res);
            344:
                E344(Res);
            349:
                E349(Res);
            350:
                E350(Res);
            351:
                E351(Res);
            352:
                E352(Res);
            353:
                E353(Res);
            354:
                E354(Res);
            355:
                E355(Res);
            356:
                E356(Res);
            361:
                E361(Res);
            362:
                E362(Res);
            363:
                E363(Res);
            364:
                E364(Res);
            365:
                E365(Res);
            366:
                E366(Res);
            367:
                E367(Res);
            368:
                E368(Res);
            373:
                E373(Res);
            374:
                E374(Res);
            375:
                E375(Res);
            376:
                E376(Res);
            377:
                E377(Res);
            378:
                E378(Res);
            379:
                E379(Res);
            380:
                E380(Res);
            385:
                E385(Res);
            386:
                E386(Res);
            387:
                E387(Res);
            388:
                E388(Res);
            389:
                E389(Res);
            390:
                E390(Res);
            391:
                E391(Res);
            392:
                E392(Res);
            394:
                E394(Res);
            395:
                E395(Res);
            397:
                E397(Res);
            398:
                E398(Res);
            400:
                E400(Res);
            401:
                E401(Res);
            403:
                E403(Res);
            404:
                E404(Res);
            406:
                E406(Res);
            407:
                E407(Res);
            409:
                E409(Res);
            410:
                E410(Res);
            412:
                E412(Res);
            413:
                E413(Res);
            415:
                E415(Res);
            416:
                E416(Res);
            418:
                E418(Res);
            419:
                E419(Res);
            421:
                E421(Res);
            422:
                E422(Res);
            424:
                E424(Res);
            425:
                E425(Res);
            427:
                E427(Res);
            428:
                E428(Res);
            430:
                E430(Res);
            431:
                E431(Res);
            433:
                E433(Res);
            434:
                E434(Res);
            436:
                E436(Res);
            437:
                E437(Res);
            439:
                E439(Res);
            440:
                E440(Res);
            442:
                E442(Res);
            443:
                E443(Res);
            445:
                E445(Res);
            446:
                E446(Res);
            448:
                E448(Res);
            449:
                E449(Res);
            451:
                E451(Res);
            452:
                E452(Res);
            454:
                E454(Res);
            455:
                E455(Res);
            457:
                E457(Res);
            458:
                E458(Res);
            460:
                E460(Res);
            461:
                E461(Res);
            463:
                E463(Res);
            464:
                E464(Res);
            466:
                E466(Res);
            467:
                E467(Res);
            469:
                E469(Res);
            470:
                E470(Res);
            472:
                E472(Res);
            473:
                E473(Res);
            475:
                E475(Res);
            476:
                E476(Res);
            478:
                E478(Res);
            479:
                E479(Res);
            481:
                E481(Res);
            482:
                E482(Res);
            496:
                E496(Res);
            497:
                E497(Res);
            499:
                E499(Res);
            500:
                E500(Res);
            502:
                E502(Res);
            503:
                E503(Res);
            505:
                E505(Res);
            506:
                E506(Res);
            520:
                E520(Res);
            521:
                E521(Res);
            523:
                E523(Res);
            524:
                E524(Res);
            526:
                E526(Res);
            527:
                E527(Res);
            529:
                E529(Res);
            530:
                E530(Res);
            544:
                E544(Res);
            545:
                E545(Res);
            547:
                E547(Res);
            548:
                E548(Res);
            550:
                E550(Res);
            551:
                E551(Res);
            553:
                E553(Res);
            554:
                E554(Res);
            556:
                E556(Res);
            557:
                E557(Res);
            559:
                E559(Res);
            560:
                E560(Res);
            562:
                E562(Res);
            563:
                E563(Res);
            565:
                E565(Res);
            566:
                E566(Res);
            568:
                E568(Res);
            569:
                E569(Res);
            571:
                E571(Res);
            572:
                E572(Res);
            574:
                E574(Res);
            575:
                E575(Res);
            577:
                E577(Res);
            578:
                E578(Res);
            592:
                E592(Res);
            593:
                E593(Res);
            595:
                E595(Res);
            596:
                E596(Res);
            598:
                E598(Res);
            599:
                E599(Res);
            601:
                E601(Res);
            602:
                E602(Res);
            603:
                E603(Res);
            604:
                E604(Res);
            605:
                E605(Res);
            606:
                E606(Res);
            607:
                E607(Res);
            608:
                E608(Res);
            609:
                E609(Res);
            610:
                E610(Res);
            611:
                E611(Res);
            612:
                E612(Res);
            628:
                E628(Res);
            629:
                E629(Res);
            630:
                E630(Res);
            631:
                E631(Res);
            632:
                E632(Res);
            633:
                E633(Res);
            634:
                E634(Res);
            635:
                E635(Res);
            636:
                E636(Res);
            637:
                E637(Res);
            638:
                E638(Res);
            639:
                E639(Res);
            640:
                E640(Res);
            641:
                E641(Res);
            642:
                E642(Res);
            643:
                E643(Res);
            644:
                E644(Res);
            645:
                E645(Res);
            646:
                E646(Res);
            647:
                E647(Res);
            648:
                E648(Res);
            649:
                E649(Res);
            650:
                E650(Res);
            651:
                E651(Res);
            652:
                E652(Res);
            653:
                E653(Res);
            654:
                E654(Res);
            655:
                E655(Res);
            656:
                E656(Res);
            657:
                E657(Res);
            658:
                E658(Res);
            659:
                E659(Res);
            660:
                E660(Res);
            661:
                E661(Res);
            662:
                E662(Res);
            663:
                E663(Res);
            664:
                E664(Res);
            665:
                E665(Res);
            666:
                E666(Res);
            667:
                E667(Res);
            668:
                E668(Res);
            669:
                E669(Res);
            670:
                E670(Res);
            671:
                E671(Res);
            672:
                E672(Res);
            673:
                E673(Res);
            674:
                E674(Res);
            675:
                E675(Res);
            676:
                E676(Res);
            677:
                E677(Res);
            678:
                E678(Res);
            679:
                E679(Res);
            680:
                E680(Res);
            681:
                E681(Res);
            682:
                E682(Res);
            683:
                E683(Res);
            684:
                E684(Res);
            685:
                E685(Res);
            686:
                E686(Res);
            687:
                E687(Res);
            688:
                E688(Res);
            689:
                E689(Res);
            690:
                E690(Res);
            691:
                E691(Res);
            692:
                E692(Res);
            693:
                E693(Res);
            694:
                E694(Res);
            695:
                E695(Res);
            696:
                E696(Res);
            697:
                E697(Res);
            698:
                E698(Res);
            699:
                E699(Res);
            700:
                E700(Res);
            701:
                E701(Res);
            702:
                E702(Res);
            703:
                E703(Res);
            704:
                E704(Res);
            705:
                E705(Res);
            706:
                E706(Res);
            707:
                E707(Res);
            708:
                E708(Res);
            709:
                E709(Res);
            710:
                E710(Res);
            711:
                E711(Res);
            712:
                E712(Res);
            713:
                E713(Res);
            714:
                E714(Res);
            715:
                E715(Res);
            716:
                E716(Res);
            717:
                E717(Res);
            718:
                E718(Res);
            719:
                E719(Res);
            720:
                E720(Res);
            721:
                E721(Res);
            722:
                E722(Res);
            723:
                E723(Res);
            724:
                E724(Res);
            725:
                E725(Res);
            726:
                E726(Res);
            727:
                E727(Res);
            728:
                E728(Res);
            729:
                E729(Res);
            730:
                E730(Res);
            731:
                E731(Res);
            732:
                E732(Res);
            733:
                E733(Res);
            734:
                E734(Res);
            735:
                E735(Res);
            736:
                E736(Res);
            737:
                E737(Res);
            740:
                E740(Res);
            743:
                E743(Res);
            746:
                E746(Res);
            749:
                E749(Res);
            753:
                E753(Res);
            756:
                E756(Res);
            759:
                E759(Res);
            762:
                E762(Res);
            773:
                E773(Res);
            775:
                E775(Res);
            777:
                E777(Res);
            779:
                E779(Res);
            781:
                E781(Res);
            783:
                E783(Res);
            785:
                E785(Res);
            787:
                E787(Res);
            789:
                E789(Res);
            791:
                E791(Res);
            793:
                E793(Res);
            795:
                E795(Res);
            797:
                E797(Res);
            799:
                E799(Res);
            801:
                E801(Res);
            803:
                E803(Res);
            804:
                E804(Res);
            805:
                E805(Res);
            806:
                E806(Res);
            807:
                E807(Res);
            808:
                E808(Res);
            809:
                E809(Res);
            810:
                E810(Res);
            811:
                E811(Res);
            812:
                E812(Res);
            813:
                E813(Res);
            814:
                E814(Res);
            815:
                E815(Res);
            816:
                E816(Res);
            817:
                E817(Res);
            818:
                E818(Res);
            819:
                E819(Res);
            820:
                E820(Res);
            821:
                E821(Res);
            822:
                E822(Res);
            823:
                E823(Res);
            824:
                E824(Res);
            825:
                E825(Res);
            826:
                E826(Res);
            827:
                E827(Res);
            828:
                E828(Res);
            829:
                E829(Res);
            830:
                E830(Res);
            831:
                E831(Res);
            832:
                E832(Res);
            833:
                E833(Res);
            834:
                E834(Res);
            835:
                E835(Res);
            836:
                E836(Res);
            837:
                E837(Res);
            838:
                E838(Res);
            839:
                E839(Res);
            840:
                E840(Res);
            841:
                E841(Res);
        end;
    end;

    procedure Later(N: Integer; var Res: Text)
    begin
        case N of
            309:
                L309(Res);
            310:
                L310(Res);
            311:
                L311(Res);
            312:
                L312(Res);
            313:
                L313(Res);
            314:
                L314(Res);
            315:
                L315(Res);
            316:
                L316(Res);
            317:
                L317(Res);
            318:
                L318(Res);
            319:
                L319(Res);
            320:
                L320(Res);
            321:
                L321(Res);
            322:
                L322(Res);
            323:
                L323(Res);
            324:
                L324(Res);
            325:
                L325(Res);
            326:
                L326(Res);
            327:
                L327(Res);
            328:
                L328(Res);
            329:
                L329(Res);
            330:
                L330(Res);
            331:
                L331(Res);
            332:
                L332(Res);
            333:
                L333(Res);
            334:
                L334(Res);
            335:
                L335(Res);
            336:
                L336(Res);
            337:
                L337(Res);
            338:
                L338(Res);
            339:
                L339(Res);
            340:
                L340(Res);
            341:
                L341(Res);
            342:
                L342(Res);
            343:
                L343(Res);
            344:
                L344(Res);
            345:
                L345(Res);
            346:
                L346(Res);
            347:
                L347(Res);
            348:
                L348(Res);
            349:
                L349(Res);
            350:
                L350(Res);
            351:
                L351(Res);
            352:
                L352(Res);
            353:
                L353(Res);
            354:
                L354(Res);
            355:
                L355(Res);
            356:
                L356(Res);
            357:
                L357(Res);
            358:
                L358(Res);
            359:
                L359(Res);
            360:
                L360(Res);
            361:
                L361(Res);
            362:
                L362(Res);
            363:
                L363(Res);
            364:
                L364(Res);
            365:
                L365(Res);
            366:
                L366(Res);
            367:
                L367(Res);
            368:
                L368(Res);
            369:
                L369(Res);
            370:
                L370(Res);
            371:
                L371(Res);
            372:
                L372(Res);
            373:
                L373(Res);
            374:
                L374(Res);
            375:
                L375(Res);
            376:
                L376(Res);
            377:
                L377(Res);
            378:
                L378(Res);
            379:
                L379(Res);
            380:
                L380(Res);
            381:
                L381(Res);
            382:
                L382(Res);
            383:
                L383(Res);
            384:
                L384(Res);
            385:
                L385(Res);
            386:
                L386(Res);
            387:
                L387(Res);
            388:
                L388(Res);
            389:
                L389(Res);
            390:
                L390(Res);
            391:
                L391(Res);
            392:
                L392(Res);
            393:
                L393(Res);
            394:
                L394(Res);
            395:
                L395(Res);
            396:
                L396(Res);
            397:
                L397(Res);
            398:
                L398(Res);
            399:
                L399(Res);
            400:
                L400(Res);
            401:
                L401(Res);
            402:
                L402(Res);
            403:
                L403(Res);
            404:
                L404(Res);
            405:
                L405(Res);
            406:
                L406(Res);
            407:
                L407(Res);
            408:
                L408(Res);
            409:
                L409(Res);
            410:
                L410(Res);
            411:
                L411(Res);
            412:
                L412(Res);
            413:
                L413(Res);
            414:
                L414(Res);
            415:
                L415(Res);
            416:
                L416(Res);
            417:
                L417(Res);
            418:
                L418(Res);
            419:
                L419(Res);
            420:
                L420(Res);
            421:
                L421(Res);
            422:
                L422(Res);
            423:
                L423(Res);
            424:
                L424(Res);
            425:
                L425(Res);
            426:
                L426(Res);
            427:
                L427(Res);
            428:
                L428(Res);
            429:
                L429(Res);
            430:
                L430(Res);
            431:
                L431(Res);
            432:
                L432(Res);
            433:
                L433(Res);
            434:
                L434(Res);
            435:
                L435(Res);
            436:
                L436(Res);
            437:
                L437(Res);
            438:
                L438(Res);
            439:
                L439(Res);
            440:
                L440(Res);
            441:
                L441(Res);
            442:
                L442(Res);
            443:
                L443(Res);
            444:
                L444(Res);
            445:
                L445(Res);
            446:
                L446(Res);
            447:
                L447(Res);
            448:
                L448(Res);
            449:
                L449(Res);
            450:
                L450(Res);
            451:
                L451(Res);
            452:
                L452(Res);
            453:
                L453(Res);
            454:
                L454(Res);
            455:
                L455(Res);
            456:
                L456(Res);
            457:
                L457(Res);
            458:
                L458(Res);
            459:
                L459(Res);
            460:
                L460(Res);
            461:
                L461(Res);
            462:
                L462(Res);
            463:
                L463(Res);
            464:
                L464(Res);
            465:
                L465(Res);
            466:
                L466(Res);
            467:
                L467(Res);
            468:
                L468(Res);
            469:
                L469(Res);
            470:
                L470(Res);
            471:
                L471(Res);
            472:
                L472(Res);
            473:
                L473(Res);
            474:
                L474(Res);
            475:
                L475(Res);
            476:
                L476(Res);
            477:
                L477(Res);
            478:
                L478(Res);
            479:
                L479(Res);
            480:
                L480(Res);
            481:
                L481(Res);
            482:
                L482(Res);
            495:
                L495(Res);
            496:
                L496(Res);
            497:
                L497(Res);
            498:
                L498(Res);
            499:
                L499(Res);
            500:
                L500(Res);
            501:
                L501(Res);
            502:
                L502(Res);
            503:
                L503(Res);
            504:
                L504(Res);
            505:
                L505(Res);
            506:
                L506(Res);
            519:
                L519(Res);
            520:
                L520(Res);
            521:
                L521(Res);
            522:
                L522(Res);
            523:
                L523(Res);
            524:
                L524(Res);
            525:
                L525(Res);
            526:
                L526(Res);
            527:
                L527(Res);
            528:
                L528(Res);
            529:
                L529(Res);
            530:
                L530(Res);
            543:
                L543(Res);
            544:
                L544(Res);
            545:
                L545(Res);
            546:
                L546(Res);
            547:
                L547(Res);
            548:
                L548(Res);
            549:
                L549(Res);
            550:
                L550(Res);
            551:
                L551(Res);
            552:
                L552(Res);
            553:
                L553(Res);
            554:
                L554(Res);
            555:
                L555(Res);
            556:
                L556(Res);
            557:
                L557(Res);
            558:
                L558(Res);
            559:
                L559(Res);
            560:
                L560(Res);
            561:
                L561(Res);
            562:
                L562(Res);
            563:
                L563(Res);
            564:
                L564(Res);
            565:
                L565(Res);
            566:
                L566(Res);
            567:
                L567(Res);
            568:
                L568(Res);
            569:
                L569(Res);
            570:
                L570(Res);
            571:
                L571(Res);
            572:
                L572(Res);
            573:
                L573(Res);
            574:
                L574(Res);
            575:
                L575(Res);
            576:
                L576(Res);
            577:
                L577(Res);
            578:
                L578(Res);
            591:
                L591(Res);
            592:
                L592(Res);
            593:
                L593(Res);
            594:
                L594(Res);
            595:
                L595(Res);
            596:
                L596(Res);
            597:
                L597(Res);
            598:
                L598(Res);
            599:
                L599(Res);
            600:
                L600(Res);
            601:
                L601(Res);
            602:
                L602(Res);
            603:
                L603(Res);
            604:
                L604(Res);
            605:
                L605(Res);
            606:
                L606(Res);
            607:
                L607(Res);
            608:
                L608(Res);
            609:
                L609(Res);
            610:
                L610(Res);
            611:
                L611(Res);
            612:
                L612(Res);
            628:
                L628(Res);
            629:
                L629(Res);
            630:
                L630(Res);
            631:
                L631(Res);
            632:
                L632(Res);
            633:
                L633(Res);
            634:
                L634(Res);
            635:
                L635(Res);
            636:
                L636(Res);
            637:
                L637(Res);
            638:
                L638(Res);
            639:
                L639(Res);
            640:
                L640(Res);
            641:
                L641(Res);
            642:
                L642(Res);
            643:
                L643(Res);
            644:
                L644(Res);
            645:
                L645(Res);
            646:
                L646(Res);
            647:
                L647(Res);
            648:
                L648(Res);
            649:
                L649(Res);
            650:
                L650(Res);
            651:
                L651(Res);
            652:
                L652(Res);
            653:
                L653(Res);
            654:
                L654(Res);
            655:
                L655(Res);
            656:
                L656(Res);
            657:
                L657(Res);
            658:
                L658(Res);
            659:
                L659(Res);
            660:
                L660(Res);
            661:
                L661(Res);
            662:
                L662(Res);
            663:
                L663(Res);
            664:
                L664(Res);
            665:
                L665(Res);
            666:
                L666(Res);
            667:
                L667(Res);
            668:
                L668(Res);
            669:
                L669(Res);
            670:
                L670(Res);
            671:
                L671(Res);
            672:
                L672(Res);
            673:
                L673(Res);
            674:
                L674(Res);
            675:
                L675(Res);
            676:
                L676(Res);
            677:
                L677(Res);
            678:
                L678(Res);
            679:
                L679(Res);
            680:
                L680(Res);
            681:
                L681(Res);
            682:
                L682(Res);
            683:
                L683(Res);
            684:
                L684(Res);
            685:
                L685(Res);
            686:
                L686(Res);
            687:
                L687(Res);
            688:
                L688(Res);
            689:
                L689(Res);
            690:
                L690(Res);
            691:
                L691(Res);
            692:
                L692(Res);
            693:
                L693(Res);
            694:
                L694(Res);
            695:
                L695(Res);
            696:
                L696(Res);
            697:
                L697(Res);
            698:
                L698(Res);
            699:
                L699(Res);
            700:
                L700(Res);
            701:
                L701(Res);
            702:
                L702(Res);
            703:
                L703(Res);
            704:
                L704(Res);
            705:
                L705(Res);
            706:
                L706(Res);
            707:
                L707(Res);
            708:
                L708(Res);
            709:
                L709(Res);
            710:
                L710(Res);
            711:
                L711(Res);
            712:
                L712(Res);
            713:
                L713(Res);
            714:
                L714(Res);
            715:
                L715(Res);
            716:
                L716(Res);
            717:
                L717(Res);
            718:
                L718(Res);
            719:
                L719(Res);
            720:
                L720(Res);
            721:
                L721(Res);
            722:
                L722(Res);
            723:
                L723(Res);
            724:
                L724(Res);
            725:
                L725(Res);
            726:
                L726(Res);
            727:
                L727(Res);
            728:
                L728(Res);
            729:
                L729(Res);
            730:
                L730(Res);
            731:
                L731(Res);
            732:
                L732(Res);
            733:
                L733(Res);
            734:
                L734(Res);
            735:
                L735(Res);
            736:
                L736(Res);
            737:
                L737(Res);
            738:
                L738(Res);
            739:
                L739(Res);
            740:
                L740(Res);
            741:
                L741(Res);
            742:
                L742(Res);
            743:
                L743(Res);
            744:
                L744(Res);
            745:
                L745(Res);
            746:
                L746(Res);
            747:
                L747(Res);
            748:
                L748(Res);
            749:
                L749(Res);
            750:
                L750(Res);
            751:
                L751(Res);
            752:
                L752(Res);
            753:
                L753(Res);
            754:
                L754(Res);
            755:
                L755(Res);
            756:
                L756(Res);
            757:
                L757(Res);
            758:
                L758(Res);
            759:
                L759(Res);
            760:
                L760(Res);
            761:
                L761(Res);
            762:
                L762(Res);
            763:
                L763(Res);
            764:
                L764(Res);
            765:
                L765(Res);
            766:
                L766(Res);
            767:
                L767(Res);
            768:
                L768(Res);
            769:
                L769(Res);
            770:
                L770(Res);
            771:
                L771(Res);
            772:
                L772(Res);
            773:
                L773(Res);
            774:
                L774(Res);
            775:
                L775(Res);
            776:
                L776(Res);
            777:
                L777(Res);
            778:
                L778(Res);
            779:
                L779(Res);
            780:
                L780(Res);
            781:
                L781(Res);
            782:
                L782(Res);
            783:
                L783(Res);
            784:
                L784(Res);
            785:
                L785(Res);
            786:
                L786(Res);
            787:
                L787(Res);
            788:
                L788(Res);
            789:
                L789(Res);
            790:
                L790(Res);
            791:
                L791(Res);
            792:
                L792(Res);
            793:
                L793(Res);
            794:
                L794(Res);
            795:
                L795(Res);
            796:
                L796(Res);
            797:
                L797(Res);
            798:
                L798(Res);
            799:
                L799(Res);
            800:
                L800(Res);
            801:
                L801(Res);
            802:
                L802(Res);
            803:
                L803(Res);
            804:
                L804(Res);
            805:
                L805(Res);
            806:
                L806(Res);
            807:
                L807(Res);
            808:
                L808(Res);
            809:
                L809(Res);
            810:
                L810(Res);
            811:
                L811(Res);
            812:
                L812(Res);
            813:
                L813(Res);
            814:
                L814(Res);
            815:
                L815(Res);
            816:
                L816(Res);
            817:
                L817(Res);
            818:
                L818(Res);
            819:
                L819(Res);
            820:
                L820(Res);
            821:
                L821(Res);
            822:
                L822(Res);
            823:
                L823(Res);
            824:
                L824(Res);
            825:
                L825(Res);
            826:
                L826(Res);
            827:
                L827(Res);
            828:
                L828(Res);
            829:
                L829(Res);
            830:
                L830(Res);
            831:
                L831(Res);
            832:
                L832(Res);
            833:
                L833(Res);
            834:
                L834(Res);
            835:
                L835(Res);
            836:
                L836(Res);
            837:
                L837(Res);
            838:
                L838(Res);
            839:
                L839(Res);
            840:
                L840(Res);
            841:
                L841(Res);
        end;
    end;

    local procedure S309()
    var
        T: Record "LT CTX SC 309";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure L309(var Res: Text)
    var
        T: Record "LT CTX SC 309";
    begin
        Res := Format(T.Count());
    end;

    local procedure S310()
    var
        T: Record "LT CTX SC 310";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure L310(var Res: Text)
    var
        T: Record "LT CTX SC 310";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S311()
    var
        T: Record "LT CTX SC 311";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure L311(var Res: Text)
    var
        T: Record "LT CTX SC 311";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S312()
    var
        T: Record "LT CTX SC 312";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure L312(var Res: Text)
    var
        T: Record "LT CTX SC 312";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S313()
    var
        T: Record "LT CTX SC 313";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E313(var Res: Text)
    var
        T: Record "LT CTX SC 313";
    begin
        Res := Format(T.Count());
    end;

    local procedure L313(var Res: Text)
    var
        T: Record "LT CTX SC 313";
    begin
        Res := Format(T.Count());
    end;

    local procedure S314()
    var
        T: Record "LT CTX SC 314";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E314(var Res: Text)
    var
        T: Record "LT CTX SC 314";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L314(var Res: Text)
    var
        T: Record "LT CTX SC 314";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S315()
    var
        T: Record "LT CTX SC 315";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E315(var Res: Text)
    var
        T: Record "LT CTX SC 315";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L315(var Res: Text)
    var
        T: Record "LT CTX SC 315";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S316()
    var
        T: Record "LT CTX SC 316";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E316(var Res: Text)
    var
        T: Record "LT CTX SC 316";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L316(var Res: Text)
    var
        T: Record "LT CTX SC 316";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S317()
    var
        T: Record "LT CTX SC 317";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E317(var Res: Text)
    var
        T: Record "LT CTX SC 317";
    begin
        Res := Format(T.Count());
    end;

    local procedure L317(var Res: Text)
    var
        T: Record "LT CTX SC 317";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S318()
    var
        T: Record "LT CTX SC 318";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E318(var Res: Text)
    var
        T: Record "LT CTX SC 318";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L318(var Res: Text)
    var
        T: Record "LT CTX SC 318";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S319()
    var
        T: Record "LT CTX SC 319";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E319(var Res: Text)
    var
        T: Record "LT CTX SC 319";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L319(var Res: Text)
    var
        T: Record "LT CTX SC 319";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S320()
    var
        T: Record "LT CTX SC 320";
    begin
        T.DeleteAll();
        T.V := 1;
        T.Insert(true);
    end;

    local procedure E320(var Res: Text)
    var
        T: Record "LT CTX SC 320";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L320(var Res: Text)
    var
        T: Record "LT CTX SC 320";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S321()
    var
        T: Record "LT CTX SC 321";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L321(var Res: Text)
    var
        T: Record "LT CTX SC 321";
    begin
        Res := Format(T.Count());
    end;

    local procedure S322()
    var
        T: Record "LT CTX SC 322";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L322(var Res: Text)
    var
        T: Record "LT CTX SC 322";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S323()
    var
        T: Record "LT CTX SC 323";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L323(var Res: Text)
    var
        T: Record "LT CTX SC 323";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S324()
    var
        T: Record "LT CTX SC 324";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L324(var Res: Text)
    var
        T: Record "LT CTX SC 324";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S325()
    var
        T: Record "LT CTX SC 325";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E325(var Res: Text)
    var
        T: Record "LT CTX SC 325";
    begin
        Res := Format(T.Count());
    end;

    local procedure L325(var Res: Text)
    var
        T: Record "LT CTX SC 325";
    begin
        Res := Format(T.Count());
    end;

    local procedure S326()
    var
        T: Record "LT CTX SC 326";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E326(var Res: Text)
    var
        T: Record "LT CTX SC 326";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L326(var Res: Text)
    var
        T: Record "LT CTX SC 326";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S327()
    var
        T: Record "LT CTX SC 327";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E327(var Res: Text)
    var
        T: Record "LT CTX SC 327";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L327(var Res: Text)
    var
        T: Record "LT CTX SC 327";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S328()
    var
        T: Record "LT CTX SC 328";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E328(var Res: Text)
    var
        T: Record "LT CTX SC 328";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L328(var Res: Text)
    var
        T: Record "LT CTX SC 328";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S329()
    var
        T: Record "LT CTX SC 329";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E329(var Res: Text)
    var
        T: Record "LT CTX SC 329";
    begin
        Res := Format(T.Count());
    end;

    local procedure L329(var Res: Text)
    var
        T: Record "LT CTX SC 329";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S330()
    var
        T: Record "LT CTX SC 330";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E330(var Res: Text)
    var
        T: Record "LT CTX SC 330";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L330(var Res: Text)
    var
        T: Record "LT CTX SC 330";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S331()
    var
        T: Record "LT CTX SC 331";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E331(var Res: Text)
    var
        T: Record "LT CTX SC 331";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L331(var Res: Text)
    var
        T: Record "LT CTX SC 331";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S332()
    var
        T: Record "LT CTX SC 332";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E332(var Res: Text)
    var
        T: Record "LT CTX SC 332";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L332(var Res: Text)
    var
        T: Record "LT CTX SC 332";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S333()
    var
        T: Record "LT CTX SC 333";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L333(var Res: Text)
    var
        T: Record "LT CTX SC 333";
    begin
        Res := Format(T.Count());
    end;

    local procedure S334()
    var
        T: Record "LT CTX SC 334";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L334(var Res: Text)
    var
        T: Record "LT CTX SC 334";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S335()
    var
        T: Record "LT CTX SC 335";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L335(var Res: Text)
    var
        T: Record "LT CTX SC 335";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S336()
    var
        T: Record "LT CTX SC 336";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L336(var Res: Text)
    var
        T: Record "LT CTX SC 336";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S337()
    var
        T: Record "LT CTX SC 337";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E337(var Res: Text)
    var
        T: Record "LT CTX SC 337";
    begin
        Res := Format(T.Count());
    end;

    local procedure L337(var Res: Text)
    var
        T: Record "LT CTX SC 337";
    begin
        Res := Format(T.Count());
    end;

    local procedure S338()
    var
        T: Record "LT CTX SC 338";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E338(var Res: Text)
    var
        T: Record "LT CTX SC 338";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L338(var Res: Text)
    var
        T: Record "LT CTX SC 338";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S339()
    var
        T: Record "LT CTX SC 339";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E339(var Res: Text)
    var
        T: Record "LT CTX SC 339";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L339(var Res: Text)
    var
        T: Record "LT CTX SC 339";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S340()
    var
        T: Record "LT CTX SC 340";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E340(var Res: Text)
    var
        T: Record "LT CTX SC 340";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L340(var Res: Text)
    var
        T: Record "LT CTX SC 340";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S341()
    var
        T: Record "LT CTX SC 341";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E341(var Res: Text)
    var
        T: Record "LT CTX SC 341";
    begin
        Res := Format(T.Count());
    end;

    local procedure L341(var Res: Text)
    var
        T: Record "LT CTX SC 341";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S342()
    var
        T: Record "LT CTX SC 342";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E342(var Res: Text)
    var
        T: Record "LT CTX SC 342";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L342(var Res: Text)
    var
        T: Record "LT CTX SC 342";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S343()
    var
        T: Record "LT CTX SC 343";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E343(var Res: Text)
    var
        T: Record "LT CTX SC 343";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L343(var Res: Text)
    var
        T: Record "LT CTX SC 343";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S344()
    var
        T: Record "LT CTX SC 344";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E344(var Res: Text)
    var
        T: Record "LT CTX SC 344";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L344(var Res: Text)
    var
        T: Record "LT CTX SC 344";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S345()
    var
        T: Record "LT CTX SC 345";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L345(var Res: Text)
    var
        T: Record "LT CTX SC 345";
    begin
        Res := Format(T.Count());
    end;

    local procedure S346()
    var
        T: Record "LT CTX SC 346";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L346(var Res: Text)
    var
        T: Record "LT CTX SC 346";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S347()
    var
        T: Record "LT CTX SC 347";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L347(var Res: Text)
    var
        T: Record "LT CTX SC 347";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S348()
    var
        T: Record "LT CTX SC 348";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L348(var Res: Text)
    var
        T: Record "LT CTX SC 348";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S349()
    var
        T: Record "LT CTX SC 349";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E349(var Res: Text)
    var
        T: Record "LT CTX SC 349";
    begin
        Res := Format(T.Count());
    end;

    local procedure L349(var Res: Text)
    var
        T: Record "LT CTX SC 349";
    begin
        Res := Format(T.Count());
    end;

    local procedure S350()
    var
        T: Record "LT CTX SC 350";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E350(var Res: Text)
    var
        T: Record "LT CTX SC 350";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L350(var Res: Text)
    var
        T: Record "LT CTX SC 350";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S351()
    var
        T: Record "LT CTX SC 351";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E351(var Res: Text)
    var
        T: Record "LT CTX SC 351";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L351(var Res: Text)
    var
        T: Record "LT CTX SC 351";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S352()
    var
        T: Record "LT CTX SC 352";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E352(var Res: Text)
    var
        T: Record "LT CTX SC 352";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L352(var Res: Text)
    var
        T: Record "LT CTX SC 352";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S353()
    var
        T: Record "LT CTX SC 353";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E353(var Res: Text)
    var
        T: Record "LT CTX SC 353";
    begin
        Res := Format(T.Count());
    end;

    local procedure L353(var Res: Text)
    var
        T: Record "LT CTX SC 353";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S354()
    var
        T: Record "LT CTX SC 354";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E354(var Res: Text)
    var
        T: Record "LT CTX SC 354";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L354(var Res: Text)
    var
        T: Record "LT CTX SC 354";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S355()
    var
        T: Record "LT CTX SC 355";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E355(var Res: Text)
    var
        T: Record "LT CTX SC 355";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L355(var Res: Text)
    var
        T: Record "LT CTX SC 355";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S356()
    var
        T: Record "LT CTX SC 356";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E356(var Res: Text)
    var
        T: Record "LT CTX SC 356";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L356(var Res: Text)
    var
        T: Record "LT CTX SC 356";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S357()
    var
        T: Record "LT CTX SC 357";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L357(var Res: Text)
    var
        T: Record "LT CTX SC 357";
    begin
        Res := Format(T.Count());
    end;

    local procedure S358()
    var
        T: Record "LT CTX SC 358";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L358(var Res: Text)
    var
        T: Record "LT CTX SC 358";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S359()
    var
        T: Record "LT CTX SC 359";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L359(var Res: Text)
    var
        T: Record "LT CTX SC 359";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S360()
    var
        T: Record "LT CTX SC 360";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L360(var Res: Text)
    var
        T: Record "LT CTX SC 360";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S361()
    var
        T: Record "LT CTX SC 361";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E361(var Res: Text)
    var
        T: Record "LT CTX SC 361";
    begin
        Res := Format(T.Count());
    end;

    local procedure L361(var Res: Text)
    var
        T: Record "LT CTX SC 361";
    begin
        Res := Format(T.Count());
    end;

    local procedure S362()
    var
        T: Record "LT CTX SC 362";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E362(var Res: Text)
    var
        T: Record "LT CTX SC 362";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L362(var Res: Text)
    var
        T: Record "LT CTX SC 362";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S363()
    var
        T: Record "LT CTX SC 363";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E363(var Res: Text)
    var
        T: Record "LT CTX SC 363";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L363(var Res: Text)
    var
        T: Record "LT CTX SC 363";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S364()
    var
        T: Record "LT CTX SC 364";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E364(var Res: Text)
    var
        T: Record "LT CTX SC 364";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L364(var Res: Text)
    var
        T: Record "LT CTX SC 364";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S365()
    var
        T: Record "LT CTX SC 365";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E365(var Res: Text)
    var
        T: Record "LT CTX SC 365";
    begin
        Res := Format(T.Count());
    end;

    local procedure L365(var Res: Text)
    var
        T: Record "LT CTX SC 365";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S366()
    var
        T: Record "LT CTX SC 366";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E366(var Res: Text)
    var
        T: Record "LT CTX SC 366";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L366(var Res: Text)
    var
        T: Record "LT CTX SC 366";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S367()
    var
        T: Record "LT CTX SC 367";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E367(var Res: Text)
    var
        T: Record "LT CTX SC 367";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L367(var Res: Text)
    var
        T: Record "LT CTX SC 367";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S368()
    var
        T: Record "LT CTX SC 368";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E368(var Res: Text)
    var
        T: Record "LT CTX SC 368";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L368(var Res: Text)
    var
        T: Record "LT CTX SC 368";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L369(var Res: Text)
    var
        T: Record "LT CTX SC 369";
    begin
        Res := Format(T.Count());
    end;

    local procedure L370(var Res: Text)
    var
        T: Record "LT CTX SC 370";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L371(var Res: Text)
    var
        T: Record "LT CTX SC 371";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L372(var Res: Text)
    var
        T: Record "LT CTX SC 372";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure E373(var Res: Text)
    var
        T: Record "LT CTX SC 373";
    begin
        Res := Format(T.Count());
    end;

    local procedure L373(var Res: Text)
    var
        T: Record "LT CTX SC 373";
    begin
        Res := Format(T.Count());
    end;

    local procedure E374(var Res: Text)
    var
        T: Record "LT CTX SC 374";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L374(var Res: Text)
    var
        T: Record "LT CTX SC 374";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E375(var Res: Text)
    var
        T: Record "LT CTX SC 375";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L375(var Res: Text)
    var
        T: Record "LT CTX SC 375";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E376(var Res: Text)
    var
        T: Record "LT CTX SC 376";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L376(var Res: Text)
    var
        T: Record "LT CTX SC 376";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure E377(var Res: Text)
    var
        T: Record "LT CTX SC 377";
    begin
        Res := Format(T.Count());
    end;

    local procedure L377(var Res: Text)
    var
        T: Record "LT CTX SC 377";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure E378(var Res: Text)
    var
        T: Record "LT CTX SC 378";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L378(var Res: Text)
    var
        T: Record "LT CTX SC 378";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E379(var Res: Text)
    var
        T: Record "LT CTX SC 379";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L379(var Res: Text)
    var
        T: Record "LT CTX SC 379";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E380(var Res: Text)
    var
        T: Record "LT CTX SC 380";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L380(var Res: Text)
    var
        T: Record "LT CTX SC 380";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S381()
    var
        T: Record "LT CTX SC 381";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L381(var Res: Text)
    var
        T: Record "LT CTX SC 381";
    begin
        Res := Format(T.Count());
    end;

    local procedure S382()
    var
        T: Record "LT CTX SC 382";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L382(var Res: Text)
    var
        T: Record "LT CTX SC 382";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S383()
    var
        T: Record "LT CTX SC 383";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L383(var Res: Text)
    var
        T: Record "LT CTX SC 383";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S384()
    var
        T: Record "LT CTX SC 384";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L384(var Res: Text)
    var
        T: Record "LT CTX SC 384";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S385()
    var
        T: Record "LT CTX SC 385";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E385(var Res: Text)
    var
        T: Record "LT CTX SC 385";
    begin
        Res := Format(T.Count());
    end;

    local procedure L385(var Res: Text)
    var
        T: Record "LT CTX SC 385";
    begin
        Res := Format(T.Count());
    end;

    local procedure S386()
    var
        T: Record "LT CTX SC 386";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E386(var Res: Text)
    var
        T: Record "LT CTX SC 386";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L386(var Res: Text)
    var
        T: Record "LT CTX SC 386";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S387()
    var
        T: Record "LT CTX SC 387";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E387(var Res: Text)
    var
        T: Record "LT CTX SC 387";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L387(var Res: Text)
    var
        T: Record "LT CTX SC 387";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S388()
    var
        T: Record "LT CTX SC 388";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E388(var Res: Text)
    var
        T: Record "LT CTX SC 388";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L388(var Res: Text)
    var
        T: Record "LT CTX SC 388";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S389()
    var
        T: Record "LT CTX SC 389";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E389(var Res: Text)
    var
        T: Record "LT CTX SC 389";
    begin
        Res := Format(T.Count());
    end;

    local procedure L389(var Res: Text)
    var
        T: Record "LT CTX SC 389";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S390()
    var
        T: Record "LT CTX SC 390";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E390(var Res: Text)
    var
        T: Record "LT CTX SC 390";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L390(var Res: Text)
    var
        T: Record "LT CTX SC 390";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S391()
    var
        T: Record "LT CTX SC 391";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E391(var Res: Text)
    var
        T: Record "LT CTX SC 391";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L391(var Res: Text)
    var
        T: Record "LT CTX SC 391";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S392()
    var
        T: Record "LT CTX SC 392";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E392(var Res: Text)
    var
        T: Record "LT CTX SC 392";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L392(var Res: Text)
    var
        T: Record "LT CTX SC 392";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L393(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E394(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L394(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E395(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L395(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 1, 395);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L396(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E397(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L397(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E398(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L398(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 1, 398);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L399(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(7), 0, 9);
    end;

    local procedure E400(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(7), 0, 9);
    end;

    local procedure L400(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(7), 0, 9);
    end;

    local procedure E401(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(7), 0, 9);
    end;

    local procedure L401(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 1, 401);
        Res := Format(T.Get(7), 0, 9);
    end;

    local procedure L402(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4020, 4022);
        Res := Format(T.Count());
    end;

    local procedure E403(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4030, 4032);
        Res := Format(T.Count());
    end;

    local procedure L403(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4030, 4032);
        Res := Format(T.Count());
    end;

    local procedure E404(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4040, 4042);
        Res := Format(T.Count());
    end;

    local procedure L404(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4040, 4041);
        Res := Format(T.Count());
    end;

    local procedure L405(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4050, 4052);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E406(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4060, 4062);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L406(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4060, 4062);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E407(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4070, 4072);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L407(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4070, 4071);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L408(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4080, 4082);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E409(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4090, 4092);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L409(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4090, 4092);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E410(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4100, 4102);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L410(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 4100, 4101);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L411(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(4110), 0, 9);
    end;

    local procedure E412(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(4120), 0, 9);
    end;

    local procedure L412(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(4120), 0, 9);
    end;

    local procedure E413(var Res: Text)
    var
        T: Record Integer;
    begin
        Res := Format(T.Get(4130), 0, 9);
    end;

    local procedure L413(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 1, 413);
        Res := Format(T.Get(4130), 0, 9);
    end;

    local procedure L414(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E415(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L415(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E416(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L416(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 1990), DMY2Date(1, 1, 2000) + 416);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L417(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E418(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L418(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E419(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L419(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 1990), DMY2Date(1, 1, 2000) + 419);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L420(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 1990)), 0, 9);
    end;

    local procedure E421(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 1990)), 0, 9);
    end;

    local procedure L421(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 1990)), 0, 9);
    end;

    local procedure E422(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 1990)), 0, 9);
    end;

    local procedure L422(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 1990), DMY2Date(1, 1, 2000) + 422);
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 1990)), 0, 9);
    end;

    local procedure L423(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4230, DMY2Date(1, 1, 2000) + 4232);
        Res := Format(T.Count());
    end;

    local procedure E424(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4240, DMY2Date(1, 1, 2000) + 4242);
        Res := Format(T.Count());
    end;

    local procedure L424(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4240, DMY2Date(1, 1, 2000) + 4242);
        Res := Format(T.Count());
    end;

    local procedure E425(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4250, DMY2Date(1, 1, 2000) + 4252);
        Res := Format(T.Count());
    end;

    local procedure L425(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4250, DMY2Date(1, 1, 2000) + 4251);
        Res := Format(T.Count());
    end;

    local procedure L426(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4260, DMY2Date(1, 1, 2000) + 4262);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E427(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4270, DMY2Date(1, 1, 2000) + 4272);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L427(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4270, DMY2Date(1, 1, 2000) + 4272);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E428(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4280, DMY2Date(1, 1, 2000) + 4282);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L428(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4280, DMY2Date(1, 1, 2000) + 4281);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L429(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4290, DMY2Date(1, 1, 2000) + 4292);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E430(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4300, DMY2Date(1, 1, 2000) + 4302);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L430(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4300, DMY2Date(1, 1, 2000) + 4302);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E431(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4310, DMY2Date(1, 1, 2000) + 4312);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L431(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 4310, DMY2Date(1, 1, 2000) + 4311);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L432(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 2000) + 4320), 0, 9);
    end;

    local procedure E433(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 2000) + 4330), 0, 9);
    end;

    local procedure L433(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 2000) + 4330), 0, 9);
    end;

    local procedure E434(var Res: Text)
    var
        T: Record Date;
    begin
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 2000) + 4340), 0, 9);
    end;

    local procedure L434(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 1990), DMY2Date(1, 1, 2000) + 434);
        Res := Format(T.Get(T."Period Type"::Date, DMY2Date(1, 1, 2000) + 4340), 0, 9);
    end;

    local procedure L435(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Count());
    end;

    local procedure E436(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Count());
    end;

    local procedure L436(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Count());
    end;

    local procedure E437(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Count());
    end;

    local procedure L437(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetFilter("No.", '<>%1', 5437);
        Res := Format(T.Count());
    end;

    local procedure L438(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E439(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L439(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E440(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L440(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetFilter("No.", '<>%1', 5440);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L441(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E442(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L442(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E443(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L443(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetFilter("No.", '<>%1', 5443);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L444(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1), 0, 9);
    end;

    local procedure E445(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1), 0, 9);
    end;

    local procedure L445(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1), 0, 9);
    end;

    local procedure E446(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1), 0, 9);
    end;

    local procedure L446(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetFilter("No.", '<>%1', 5446);
        Res := Format(T.Get(Database::"LT CTX Read", 1), 0, 9);
    end;

    local procedure L447(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1447);
        Res := Format(T.Count());
    end;

    local procedure E448(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1448);
        Res := Format(T.Count());
    end;

    local procedure L448(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1448);
        Res := Format(T.Count());
    end;

    local procedure E449(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1449);
        Res := Format(T.Count());
    end;

    local procedure L449(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1);
        T.SetFilter(FieldName, '<>%1', 'x449');
        Res := Format(T.Count());
    end;

    local procedure L450(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1450);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E451(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1451);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L451(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1451);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E452(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1452);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L452(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1);
        T.SetFilter(FieldName, '<>%1', 'x452');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L453(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1453);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E454(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1454);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L454(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1454);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E455(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1455);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L455(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1);
        T.SetFilter(FieldName, '<>%1', 'x455');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L456(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1456), 0, 9);
    end;

    local procedure E457(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1457), 0, 9);
    end;

    local procedure L457(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1457), 0, 9);
    end;

    local procedure E458(var Res: Text)
    var
        T: Record Field;
    begin
        Res := Format(T.Get(Database::"LT CTX Read", 1458), 0, 9);
    end;

    local procedure L458(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetFilter("No.", '<>%1', 5458);
        Res := Format(T.Get(Database::"LT CTX Read", 1458), 0, 9);
    end;

    local procedure L459(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Count());
    end;

    local procedure E460(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Count());
    end;

    local procedure L460(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Count());
    end;

    local procedure E461(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Count());
    end;

    local procedure L461(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetFilter("Object ID", '<>%1', 900461);
        Res := Format(T.Count());
    end;

    local procedure L462(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E463(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L463(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E464(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L464(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetFilter("Object ID", '<>%1', 900464);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L465(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E466(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L466(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E467(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L467(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetFilter("Object ID", '<>%1', 900467);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L468(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 86690), 0, 9);
    end;

    local procedure E469(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 86690), 0, 9);
    end;

    local procedure L469(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 86690), 0, 9);
    end;

    local procedure E470(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 86690), 0, 9);
    end;

    local procedure L470(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetFilter("Object ID", '<>%1', 900470);
        Res := Format(T.Get(T."Object Type"::Table, 86690), 0, 9);
    end;

    local procedure L471(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87471);
        Res := Format(T.Count());
    end;

    local procedure E472(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87472);
        Res := Format(T.Count());
    end;

    local procedure L472(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87472);
        Res := Format(T.Count());
    end;

    local procedure E473(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87473);
        Res := Format(T.Count());
    end;

    local procedure L473(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 86690);
        T.SetFilter("Object Name", '<>%1', 'x473');
        Res := Format(T.Count());
    end;

    local procedure L474(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87474);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E475(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87475);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L475(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87475);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E476(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87476);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L476(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 86690);
        T.SetFilter("Object Name", '<>%1', 'x476');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L477(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87477);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E478(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87478);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L478(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87478);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E479(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87479);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L479(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 86690);
        T.SetFilter("Object Name", '<>%1', 'x479');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L480(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 900480), 0, 9);
    end;

    local procedure E481(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 900481), 0, 9);
    end;

    local procedure L481(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 900481), 0, 9);
    end;

    local procedure E482(var Res: Text)
    var
        T: Record AllObj;
    begin
        Res := Format(T.Get(T."Object Type"::Table, 900482), 0, 9);
    end;

    local procedure L482(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetFilter("Object ID", '<>%1', 900482);
        Res := Format(T.Get(T."Object Type"::Table, 900482), 0, 9);
    end;

    local procedure L495(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x495');
        Res := Format(T.Count());
    end;

    local procedure E496(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x496');
        Res := Format(T.Count());
    end;

    local procedure L496(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x496');
        Res := Format(T.Count());
    end;

    local procedure E497(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x497');
        Res := Format(T.Count());
    end;

    local procedure L497(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'y497');
        Res := Format(T.Count());
    end;

    local procedure L498(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x498');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E499(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x499');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L499(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x499');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E500(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x500');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L500(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'y500');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L501(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x501');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E502(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x502');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L502(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x502');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E503(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'x503');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L503(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'y503');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L504(var Res: Text)
    var
        T: Record "Company Information";
    begin
        Res := Format(T.Get('X504'), 0, 9);
    end;

    local procedure E505(var Res: Text)
    var
        T: Record "Company Information";
    begin
        Res := Format(T.Get('X505'), 0, 9);
    end;

    local procedure L505(var Res: Text)
    var
        T: Record "Company Information";
    begin
        Res := Format(T.Get('X505'), 0, 9);
    end;

    local procedure E506(var Res: Text)
    var
        T: Record "Company Information";
    begin
        Res := Format(T.Get('X506'), 0, 9);
    end;

    local procedure L506(var Res: Text)
    var
        T: Record "Company Information";
    begin
        T.SetFilter(Name, '<>%1', 'z506');
        Res := Format(T.Get('X506'), 0, 9);
    end;

    local procedure L519(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x519');
        Res := Format(T.Count());
    end;

    local procedure E520(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x520');
        Res := Format(T.Count());
    end;

    local procedure L520(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x520');
        Res := Format(T.Count());
    end;

    local procedure E521(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x521');
        Res := Format(T.Count());
    end;

    local procedure L521(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'y521');
        Res := Format(T.Count());
    end;

    local procedure L522(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x522');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E523(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x523');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L523(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x523');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E524(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x524');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L524(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'y524');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L525(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x525');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E526(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x526');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L526(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x526');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E527(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'x527');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L527(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'y527');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L528(var Res: Text)
    var
        T: Record Company;
    begin
        Res := Format(T.Get('X528'), 0, 9);
    end;

    local procedure E529(var Res: Text)
    var
        T: Record Company;
    begin
        Res := Format(T.Get('X529'), 0, 9);
    end;

    local procedure L529(var Res: Text)
    var
        T: Record Company;
    begin
        Res := Format(T.Get('X529'), 0, 9);
    end;

    local procedure E530(var Res: Text)
    var
        T: Record Company;
    begin
        Res := Format(T.Get('X530'), 0, 9);
    end;

    local procedure L530(var Res: Text)
    var
        T: Record Company;
    begin
        T.SetFilter(Name, '<>%1', 'z530');
        Res := Format(T.Get('X530'), 0, 9);
    end;

    local procedure L543(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x543');
        Res := Format(T.Count());
    end;

    local procedure E544(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x544');
        Res := Format(T.Count());
    end;

    local procedure L544(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x544');
        Res := Format(T.Count());
    end;

    local procedure E545(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x545');
        Res := Format(T.Count());
    end;

    local procedure L545(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'y545');
        Res := Format(T.Count());
    end;

    local procedure L546(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x546');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E547(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x547');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L547(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x547');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E548(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x548');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L548(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'y548');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L549(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x549');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E550(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x550');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L550(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x550');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E551(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'x551');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L551(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'y551');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L552(var Res: Text)
    var
        T: Record User;
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000552}'), 0, 9);
    end;

    local procedure E553(var Res: Text)
    var
        T: Record User;
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000553}'), 0, 9);
    end;

    local procedure L553(var Res: Text)
    var
        T: Record User;
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000553}'), 0, 9);
    end;

    local procedure E554(var Res: Text)
    var
        T: Record User;
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000554}'), 0, 9);
    end;

    local procedure L554(var Res: Text)
    var
        T: Record User;
    begin
        T.SetFilter("User Name", '<>%1', 'z554');
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000554}'), 0, 9);
    end;

    local procedure L555(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Count());
    end;

    local procedure E556(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Count());
    end;

    local procedure L556(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Count());
    end;

    local procedure E557(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Count());
    end;

    local procedure L557(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'z557');
        Res := Format(T.Count());
    end;

    local procedure L558(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E559(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L559(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E560(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L560(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'z560');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L561(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E562(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L562(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E563(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L563(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'z563');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L564(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(ServiceInstanceId(), -1), 0, 9);
    end;

    local procedure E565(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(ServiceInstanceId(), -1), 0, 9);
    end;

    local procedure L565(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(ServiceInstanceId(), -1), 0, 9);
    end;

    local procedure E566(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(ServiceInstanceId(), -1), 0, 9);
    end;

    local procedure L566(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'z566');
        Res := Format(T.Get(ServiceInstanceId(), -1), 0, 9);
    end;

    local procedure L567(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x567');
        Res := Format(T.Count());
    end;

    local procedure E568(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x568');
        Res := Format(T.Count());
    end;

    local procedure L568(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x568');
        Res := Format(T.Count());
    end;

    local procedure E569(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x569');
        Res := Format(T.Count());
    end;

    local procedure L569(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'y569');
        Res := Format(T.Count());
    end;

    local procedure L570(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x570');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E571(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x571');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L571(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x571');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E572(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x572');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L572(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'y572');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L573(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x573');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E574(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x574');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L574(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x574');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E575(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'x575');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L575(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'y575');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L576(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(900000 + 576, 576), 0, 9);
    end;

    local procedure E577(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(900000 + 577, 577), 0, 9);
    end;

    local procedure L577(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(900000 + 577, 577), 0, 9);
    end;

    local procedure E578(var Res: Text)
    var
        T: Record "Active Session";
    begin
        Res := Format(T.Get(900000 + 578, 578), 0, 9);
    end;

    local procedure L578(var Res: Text)
    var
        T: Record "Active Session";
    begin
        T.SetFilter("Client Computer Name", '<>%1', 'z578');
        Res := Format(T.Get(900000 + 578, 578), 0, 9);
    end;

    local procedure L591(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x591');
        Res := Format(T.Count());
    end;

    local procedure E592(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x592');
        Res := Format(T.Count());
    end;

    local procedure L592(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x592');
        Res := Format(T.Count());
    end;

    local procedure E593(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x593');
        Res := Format(T.Count());
    end;

    local procedure L593(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'y593');
        Res := Format(T.Count());
    end;

    local procedure L594(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x594');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E595(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x595');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L595(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x595');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E596(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x596');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L596(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'y596');
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L597(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x597');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E598(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x598');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L598(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x598');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E599(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'x599');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L599(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'y599');
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure L600(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000600}'), 0, 9);
    end;

    local procedure E601(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000601}'), 0, 9);
    end;

    local procedure L601(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000601}'), 0, 9);
    end;

    local procedure E602(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000602}'), 0, 9);
    end;

    local procedure L602(var Res: Text)
    var
        T: Record "Tenant Media";
    begin
        T.SetFilter(Description, '<>%1', 'z602');
        Res := Format(T.Get('{00000000-0000-0000-0000-000000000602}'), 0, 9);
    end;

    local procedure S603()
    var
        T: Record "LT CTX SC 603";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 50 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E603(var Res: Text)
    var
        T: Record "LT CTX SC 603";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L603(var Res: Text)
    var
        T: Record "LT CTX SC 603";
    begin
        Res := Format(T.Count());
    end;

    local procedure S604()
    var
        T: Record "LT CTX SC 604";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 50 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E604(var Res: Text)
    var
        T: Record "LT CTX SC 604";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L604(var Res: Text)
    var
        T: Record "LT CTX SC 604";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S605()
    var
        T: Record "LT CTX SC 605";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 50 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E605(var Res: Text)
    var
        T: Record "LT CTX SC 605";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L605(var Res: Text)
    var
        T: Record "LT CTX SC 605";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S606()
    var
        T: Record "LT CTX SC 606";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 50 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E606(var Res: Text)
    var
        T: Record "LT CTX SC 606";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L606(var Res: Text)
    var
        T: Record "LT CTX SC 606";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S607()
    var
        T: Record "LT CTX SC 607";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 50 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E607(var Res: Text)
    var
        T: Record "LT CTX SC 607";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L607(var Res: Text)
    var
        T: Record "LT CTX SC 607";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S608()
    var
        T: Record "LT CTX SC 608";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 100 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E608(var Res: Text)
    var
        T: Record "LT CTX SC 608";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L608(var Res: Text)
    var
        T: Record "LT CTX SC 608";
    begin
        Res := Format(T.Count());
    end;

    local procedure S609()
    var
        T: Record "LT CTX SC 609";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 100 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E609(var Res: Text)
    var
        T: Record "LT CTX SC 609";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L609(var Res: Text)
    var
        T: Record "LT CTX SC 609";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S610()
    var
        T: Record "LT CTX SC 610";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 100 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E610(var Res: Text)
    var
        T: Record "LT CTX SC 610";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L610(var Res: Text)
    var
        T: Record "LT CTX SC 610";
    begin
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure S611()
    var
        T: Record "LT CTX SC 611";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 100 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E611(var Res: Text)
    var
        T: Record "LT CTX SC 611";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L611(var Res: Text)
    var
        T: Record "LT CTX SC 611";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S612()
    var
        T: Record "LT CTX SC 612";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 100 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E612(var Res: Text)
    var
        T: Record "LT CTX SC 612";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L612(var Res: Text)
    var
        T: Record "LT CTX SC 612";
    begin
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S628()
    var
        T: Record "LT CTX SC 628";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E628(var Res: Text)
    var
        T: Record "LT CTX SC 628";
    begin
        Res := Format(T.Count());
    end;

    local procedure L628(var Res: Text)
    var
        T: Record "LT CTX SC 628";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S629()
    var
        T: Record "LT CTX SC 629";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E629(var Res: Text)
    var
        T: Record "LT CTX SC 629";
    begin
        Res := Format(T.Count());
    end;

    local procedure L629(var Res: Text)
    var
        T: Record "LT CTX SC 629";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S630()
    var
        T: Record "LT CTX SC 630";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E630(var Res: Text)
    var
        T: Record "LT CTX SC 630";
    begin
        Res := Format(T.Count());
    end;

    local procedure L630(var Res: Text)
    var
        T: Record "LT CTX SC 630";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S631()
    var
        T: Record "LT CTX SC 631";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E631(var Res: Text)
    var
        T: Record "LT CTX SC 631";
    begin
        Res := Format(T.Count());
    end;

    local procedure L631(var Res: Text)
    var
        T: Record "LT CTX SC 631";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S632()
    var
        T: Record "LT CTX SC 632";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E632(var Res: Text)
    var
        T: Record "LT CTX SC 632";
    begin
        Res := Format(T.Count());
    end;

    local procedure L632(var Res: Text)
    var
        T: Record "LT CTX SC 632";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S633()
    var
        T: Record "LT CTX SC 633";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E633(var Res: Text)
    var
        T: Record "LT CTX SC 633";
    begin
        Res := Format(T.Count());
    end;

    local procedure L633(var Res: Text)
    var
        T: Record "LT CTX SC 633";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S634()
    var
        T: Record "LT CTX SC 634";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E634(var Res: Text)
    var
        T: Record "LT CTX SC 634";
    begin
        Res := Format(T.Count());
    end;

    local procedure L634(var Res: Text)
    var
        T: Record "LT CTX SC 634";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S635()
    var
        T: Record "LT CTX SC 635";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E635(var Res: Text)
    var
        T: Record "LT CTX SC 635";
    begin
        Res := Format(T.Count());
    end;

    local procedure L635(var Res: Text)
    var
        T: Record "LT CTX SC 635";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S636()
    var
        T: Record "LT CTX SC 636";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E636(var Res: Text)
    var
        T: Record "LT CTX SC 636";
    begin
        Res := Format(T.Count());
    end;

    local procedure L636(var Res: Text)
    var
        T: Record "LT CTX SC 636";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S637()
    var
        T: Record "LT CTX SC 637";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E637(var Res: Text)
    var
        T: Record "LT CTX SC 637";
    begin
        Res := Format(T.Count());
    end;

    local procedure L637(var Res: Text)
    var
        T: Record "LT CTX SC 637";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S638()
    var
        T: Record "LT CTX SC 638";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E638(var Res: Text)
    var
        T: Record "LT CTX SC 638";
    begin
        Res := Format(T.Count());
    end;

    local procedure L638(var Res: Text)
    var
        T: Record "LT CTX SC 638";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S639()
    var
        T: Record "LT CTX SC 639";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E639(var Res: Text)
    var
        T: Record "LT CTX SC 639";
    begin
        Res := Format(T.Count());
    end;

    local procedure L639(var Res: Text)
    var
        T: Record "LT CTX SC 639";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S640()
    var
        T: Record "LT CTX SC 640";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E640(var Res: Text)
    var
        T: Record "LT CTX SC 640";
    begin
        Res := Format(T.Count());
    end;

    local procedure L640(var Res: Text)
    var
        T: Record "LT CTX SC 640";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S641()
    var
        T: Record "LT CTX SC 641";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E641(var Res: Text)
    var
        T: Record "LT CTX SC 641";
    begin
        Res := Format(T.Count());
    end;

    local procedure L641(var Res: Text)
    var
        T: Record "LT CTX SC 641";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S642()
    var
        T: Record "LT CTX SC 642";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E642(var Res: Text)
    var
        T: Record "LT CTX SC 642";
    begin
        Res := Format(T.Count());
    end;

    local procedure L642(var Res: Text)
    var
        T: Record "LT CTX SC 642";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S643()
    var
        T: Record "LT CTX SC 643";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E643(var Res: Text)
    var
        T: Record "LT CTX SC 643";
    begin
        Res := Format(T.Count());
    end;

    local procedure L643(var Res: Text)
    var
        T: Record "LT CTX SC 643";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S644()
    var
        T: Record "LT CTX SC 644";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E644(var Res: Text)
    var
        T: Record "LT CTX SC 644";
    begin
        Res := Format(T.Count());
    end;

    local procedure L644(var Res: Text)
    var
        T: Record "LT CTX SC 644";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S645()
    var
        T: Record "LT CTX SC 645";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E645(var Res: Text)
    var
        T: Record "LT CTX SC 645";
    begin
        Res := Format(T.Count());
    end;

    local procedure L645(var Res: Text)
    var
        T: Record "LT CTX SC 645";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S646()
    var
        T: Record "LT CTX SC 646";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E646(var Res: Text)
    var
        T: Record "LT CTX SC 646";
    begin
        Res := Format(T.Count());
    end;

    local procedure L646(var Res: Text)
    var
        T: Record "LT CTX SC 646";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S647()
    var
        T: Record "LT CTX SC 647";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E647(var Res: Text)
    var
        T: Record "LT CTX SC 647";
    begin
        Res := Format(T.Count());
    end;

    local procedure L647(var Res: Text)
    var
        T: Record "LT CTX SC 647";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S648()
    var
        T: Record "LT CTX SC 648";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E648(var Res: Text)
    var
        T: Record "LT CTX SC 648";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L648(var Res: Text)
    var
        T: Record "LT CTX SC 648";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S649()
    var
        T: Record "LT CTX SC 649";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E649(var Res: Text)
    var
        T: Record "LT CTX SC 649";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L649(var Res: Text)
    var
        T: Record "LT CTX SC 649";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Count());
    end;

    local procedure S650()
    var
        T: Record "LT CTX SC 650";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E650(var Res: Text)
    var
        T: Record "LT CTX SC 650";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L650(var Res: Text)
    var
        T: Record "LT CTX SC 650";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Count());
    end;

    local procedure S651()
    var
        T: Record "LT CTX SC 651";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E651(var Res: Text)
    var
        T: Record "LT CTX SC 651";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L651(var Res: Text)
    var
        T: Record "LT CTX SC 651";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Count());
    end;

    local procedure S652()
    var
        T: Record "LT CTX SC 652";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E652(var Res: Text)
    var
        T: Record "LT CTX SC 652";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L652(var Res: Text)
    var
        T: Record "LT CTX SC 652";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Count());
    end;

    local procedure S653()
    var
        T: Record "LT CTX SC 653";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E653(var Res: Text)
    var
        T: Record "LT CTX SC 653";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L653(var Res: Text)
    var
        T: Record "LT CTX SC 653";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S654()
    var
        T: Record "LT CTX SC 654";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E654(var Res: Text)
    var
        T: Record "LT CTX SC 654";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L654(var Res: Text)
    var
        T: Record "LT CTX SC 654";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S655()
    var
        T: Record "LT CTX SC 655";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E655(var Res: Text)
    var
        T: Record "LT CTX SC 655";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L655(var Res: Text)
    var
        T: Record "LT CTX SC 655";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S656()
    var
        T: Record "LT CTX SC 656";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E656(var Res: Text)
    var
        T: Record "LT CTX SC 656";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L656(var Res: Text)
    var
        T: Record "LT CTX SC 656";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S657()
    var
        T: Record "LT CTX SC 657";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E657(var Res: Text)
    var
        T: Record "LT CTX SC 657";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L657(var Res: Text)
    var
        T: Record "LT CTX SC 657";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S658()
    var
        T: Record "LT CTX SC 658";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E658(var Res: Text)
    var
        T: Record "LT CTX SC 658";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L658(var Res: Text)
    var
        T: Record "LT CTX SC 658";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S659()
    var
        T: Record "LT CTX SC 659";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E659(var Res: Text)
    var
        T: Record "LT CTX SC 659";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L659(var Res: Text)
    var
        T: Record "LT CTX SC 659";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S660()
    var
        T: Record "LT CTX SC 660";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E660(var Res: Text)
    var
        T: Record "LT CTX SC 660";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L660(var Res: Text)
    var
        T: Record "LT CTX SC 660";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S661()
    var
        T: Record "LT CTX SC 661";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E661(var Res: Text)
    var
        T: Record "LT CTX SC 661";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L661(var Res: Text)
    var
        T: Record "LT CTX SC 661";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S662()
    var
        T: Record "LT CTX SC 662";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E662(var Res: Text)
    var
        T: Record "LT CTX SC 662";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L662(var Res: Text)
    var
        T: Record "LT CTX SC 662";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S663()
    var
        T: Record "LT CTX SC 663";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E663(var Res: Text)
    var
        T: Record "LT CTX SC 663";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L663(var Res: Text)
    var
        T: Record "LT CTX SC 663";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S664()
    var
        T: Record "LT CTX SC 664";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E664(var Res: Text)
    var
        T: Record "LT CTX SC 664";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L664(var Res: Text)
    var
        T: Record "LT CTX SC 664";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S665()
    var
        T: Record "LT CTX SC 665";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E665(var Res: Text)
    var
        T: Record "LT CTX SC 665";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L665(var Res: Text)
    var
        T: Record "LT CTX SC 665";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S666()
    var
        T: Record "LT CTX SC 666";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E666(var Res: Text)
    var
        T: Record "LT CTX SC 666";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L666(var Res: Text)
    var
        T: Record "LT CTX SC 666";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S667()
    var
        T: Record "LT CTX SC 667";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E667(var Res: Text)
    var
        T: Record "LT CTX SC 667";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L667(var Res: Text)
    var
        T: Record "LT CTX SC 667";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S668()
    var
        T: Record "LT CTX SC 668";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E668(var Res: Text)
    var
        T: Record "LT CTX SC 668";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L668(var Res: Text)
    var
        T: Record "LT CTX SC 668";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S669()
    var
        T: Record "LT CTX SC 669";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E669(var Res: Text)
    var
        T: Record "LT CTX SC 669";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L669(var Res: Text)
    var
        T: Record "LT CTX SC 669";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Count());
    end;

    local procedure S670()
    var
        T: Record "LT CTX SC 670";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E670(var Res: Text)
    var
        T: Record "LT CTX SC 670";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L670(var Res: Text)
    var
        T: Record "LT CTX SC 670";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Count());
    end;

    local procedure S671()
    var
        T: Record "LT CTX SC 671";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E671(var Res: Text)
    var
        T: Record "LT CTX SC 671";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L671(var Res: Text)
    var
        T: Record "LT CTX SC 671";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Count());
    end;

    local procedure S672()
    var
        T: Record "LT CTX SC 672";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E672(var Res: Text)
    var
        T: Record "LT CTX SC 672";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L672(var Res: Text)
    var
        T: Record "LT CTX SC 672";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Count());
    end;

    local procedure S673()
    var
        T: Record "LT CTX SC 673";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E673(var Res: Text)
    var
        T: Record "LT CTX SC 673";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L673(var Res: Text)
    var
        T: Record "LT CTX SC 673";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S674()
    var
        T: Record "LT CTX SC 674";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E674(var Res: Text)
    var
        T: Record "LT CTX SC 674";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L674(var Res: Text)
    var
        T: Record "LT CTX SC 674";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S675()
    var
        T: Record "LT CTX SC 675";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E675(var Res: Text)
    var
        T: Record "LT CTX SC 675";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L675(var Res: Text)
    var
        T: Record "LT CTX SC 675";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S676()
    var
        T: Record "LT CTX SC 676";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E676(var Res: Text)
    var
        T: Record "LT CTX SC 676";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L676(var Res: Text)
    var
        T: Record "LT CTX SC 676";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S677()
    var
        T: Record "LT CTX SC 677";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E677(var Res: Text)
    var
        T: Record "LT CTX SC 677";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L677(var Res: Text)
    var
        T: Record "LT CTX SC 677";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S678()
    var
        T: Record "LT CTX SC 678";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E678(var Res: Text)
    var
        T: Record "LT CTX SC 678";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L678(var Res: Text)
    var
        T: Record "LT CTX SC 678";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S679()
    var
        T: Record "LT CTX SC 679";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E679(var Res: Text)
    var
        T: Record "LT CTX SC 679";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L679(var Res: Text)
    var
        T: Record "LT CTX SC 679";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S680()
    var
        T: Record "LT CTX SC 680";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E680(var Res: Text)
    var
        T: Record "LT CTX SC 680";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L680(var Res: Text)
    var
        T: Record "LT CTX SC 680";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S681()
    var
        T: Record "LT CTX SC 681";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E681(var Res: Text)
    var
        T: Record "LT CTX SC 681";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L681(var Res: Text)
    var
        T: Record "LT CTX SC 681";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S682()
    var
        T: Record "LT CTX SC 682";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E682(var Res: Text)
    var
        T: Record "LT CTX SC 682";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L682(var Res: Text)
    var
        T: Record "LT CTX SC 682";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S683()
    var
        T: Record "LT CTX SC 683";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E683(var Res: Text)
    var
        T: Record "LT CTX SC 683";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L683(var Res: Text)
    var
        T: Record "LT CTX SC 683";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S684()
    var
        T: Record "LT CTX SC 684";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E684(var Res: Text)
    var
        T: Record "LT CTX SC 684";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L684(var Res: Text)
    var
        T: Record "LT CTX SC 684";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S685()
    var
        T: Record "LT CTX SC 685";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E685(var Res: Text)
    var
        T: Record "LT CTX SC 685";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L685(var Res: Text)
    var
        T: Record "LT CTX SC 685";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S686()
    var
        T: Record "LT CTX SC 686";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E686(var Res: Text)
    var
        T: Record "LT CTX SC 686";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L686(var Res: Text)
    var
        T: Record "LT CTX SC 686";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S687()
    var
        T: Record "LT CTX SC 687";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E687(var Res: Text)
    var
        T: Record "LT CTX SC 687";
    begin
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L687(var Res: Text)
    var
        T: Record "LT CTX SC 687";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S688()
    var
        T: Record "LT CTX SC 688";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E688(var Res: Text)
    var
        T: Record "LT CTX SC 688";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L688(var Res: Text)
    var
        T: Record "LT CTX SC 688";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S689()
    var
        T: Record "LT CTX SC 689";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E689(var Res: Text)
    var
        T: Record "LT CTX SC 689";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L689(var Res: Text)
    var
        T: Record "LT CTX SC 689";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Count());
    end;

    local procedure S690()
    var
        T: Record "LT CTX SC 690";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E690(var Res: Text)
    var
        T: Record "LT CTX SC 690";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L690(var Res: Text)
    var
        T: Record "LT CTX SC 690";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Count());
    end;

    local procedure S691()
    var
        T: Record "LT CTX SC 691";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E691(var Res: Text)
    var
        T: Record "LT CTX SC 691";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L691(var Res: Text)
    var
        T: Record "LT CTX SC 691";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Count());
    end;

    local procedure S692()
    var
        T: Record "LT CTX SC 692";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E692(var Res: Text)
    var
        T: Record "LT CTX SC 692";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L692(var Res: Text)
    var
        T: Record "LT CTX SC 692";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Count());
    end;

    local procedure S693()
    var
        T: Record "LT CTX SC 693";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E693(var Res: Text)
    var
        T: Record "LT CTX SC 693";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L693(var Res: Text)
    var
        T: Record "LT CTX SC 693";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S694()
    var
        T: Record "LT CTX SC 694";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E694(var Res: Text)
    var
        T: Record "LT CTX SC 694";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L694(var Res: Text)
    var
        T: Record "LT CTX SC 694";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S695()
    var
        T: Record "LT CTX SC 695";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E695(var Res: Text)
    var
        T: Record "LT CTX SC 695";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L695(var Res: Text)
    var
        T: Record "LT CTX SC 695";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S696()
    var
        T: Record "LT CTX SC 696";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E696(var Res: Text)
    var
        T: Record "LT CTX SC 696";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L696(var Res: Text)
    var
        T: Record "LT CTX SC 696";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S697()
    var
        T: Record "LT CTX SC 697";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E697(var Res: Text)
    var
        T: Record "LT CTX SC 697";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L697(var Res: Text)
    var
        T: Record "LT CTX SC 697";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S698()
    var
        T: Record "LT CTX SC 698";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E698(var Res: Text)
    var
        T: Record "LT CTX SC 698";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L698(var Res: Text)
    var
        T: Record "LT CTX SC 698";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S699()
    var
        T: Record "LT CTX SC 699";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E699(var Res: Text)
    var
        T: Record "LT CTX SC 699";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L699(var Res: Text)
    var
        T: Record "LT CTX SC 699";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S700()
    var
        T: Record "LT CTX SC 700";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E700(var Res: Text)
    var
        T: Record "LT CTX SC 700";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L700(var Res: Text)
    var
        T: Record "LT CTX SC 700";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S701()
    var
        T: Record "LT CTX SC 701";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E701(var Res: Text)
    var
        T: Record "LT CTX SC 701";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L701(var Res: Text)
    var
        T: Record "LT CTX SC 701";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S702()
    var
        T: Record "LT CTX SC 702";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E702(var Res: Text)
    var
        T: Record "LT CTX SC 702";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L702(var Res: Text)
    var
        T: Record "LT CTX SC 702";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S703()
    var
        T: Record "LT CTX SC 703";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E703(var Res: Text)
    var
        T: Record "LT CTX SC 703";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L703(var Res: Text)
    var
        T: Record "LT CTX SC 703";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S704()
    var
        T: Record "LT CTX SC 704";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E704(var Res: Text)
    var
        T: Record "LT CTX SC 704";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L704(var Res: Text)
    var
        T: Record "LT CTX SC 704";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S705()
    var
        T: Record "LT CTX SC 705";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E705(var Res: Text)
    var
        T: Record "LT CTX SC 705";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L705(var Res: Text)
    var
        T: Record "LT CTX SC 705";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S706()
    var
        T: Record "LT CTX SC 706";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E706(var Res: Text)
    var
        T: Record "LT CTX SC 706";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L706(var Res: Text)
    var
        T: Record "LT CTX SC 706";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S707()
    var
        T: Record "LT CTX SC 707";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E707(var Res: Text)
    var
        T: Record "LT CTX SC 707";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L707(var Res: Text)
    var
        T: Record "LT CTX SC 707";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S708()
    var
        T: Record "LT CTX SC 708";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E708(var Res: Text)
    var
        T: Record "LT CTX SC 708";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L708(var Res: Text)
    var
        T: Record "LT CTX SC 708";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S709()
    var
        T: Record "LT CTX SC 709";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E709(var Res: Text)
    var
        T: Record "LT CTX SC 709";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L709(var Res: Text)
    var
        T: Record "LT CTX SC 709";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S710()
    var
        T: Record "LT CTX SC 710";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E710(var Res: Text)
    var
        T: Record "LT CTX SC 710";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L710(var Res: Text)
    var
        T: Record "LT CTX SC 710";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S711()
    var
        T: Record "LT CTX SC 711";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E711(var Res: Text)
    var
        T: Record "LT CTX SC 711";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L711(var Res: Text)
    var
        T: Record "LT CTX SC 711";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S712()
    var
        T: Record "LT CTX SC 712";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E712(var Res: Text)
    var
        T: Record "LT CTX SC 712";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure L712(var Res: Text)
    var
        T: Record "LT CTX SC 712";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S713()
    var
        T: Record "LT CTX SC 713";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E713(var Res: Text)
    var
        T: Record "LT CTX SC 713";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L713(var Res: Text)
    var
        T: Record "LT CTX SC 713";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Count());
    end;

    local procedure S714()
    var
        T: Record "LT CTX SC 714";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E714(var Res: Text)
    var
        T: Record "LT CTX SC 714";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L714(var Res: Text)
    var
        T: Record "LT CTX SC 714";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Count());
    end;

    local procedure S715()
    var
        T: Record "LT CTX SC 715";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E715(var Res: Text)
    var
        T: Record "LT CTX SC 715";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L715(var Res: Text)
    var
        T: Record "LT CTX SC 715";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Count());
    end;

    local procedure S716()
    var
        T: Record "LT CTX SC 716";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E716(var Res: Text)
    var
        T: Record "LT CTX SC 716";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L716(var Res: Text)
    var
        T: Record "LT CTX SC 716";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Count());
    end;

    local procedure S717()
    var
        T: Record "LT CTX SC 717";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E717(var Res: Text)
    var
        T: Record "LT CTX SC 717";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L717(var Res: Text)
    var
        T: Record "LT CTX SC 717";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Count());
    end;

    local procedure S718()
    var
        T: Record "LT CTX SC 718";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E718(var Res: Text)
    var
        T: Record "LT CTX SC 718";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L718(var Res: Text)
    var
        T: Record "LT CTX SC 718";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S719()
    var
        T: Record "LT CTX SC 719";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E719(var Res: Text)
    var
        T: Record "LT CTX SC 719";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L719(var Res: Text)
    var
        T: Record "LT CTX SC 719";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S720()
    var
        T: Record "LT CTX SC 720";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E720(var Res: Text)
    var
        T: Record "LT CTX SC 720";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L720(var Res: Text)
    var
        T: Record "LT CTX SC 720";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S721()
    var
        T: Record "LT CTX SC 721";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E721(var Res: Text)
    var
        T: Record "LT CTX SC 721";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L721(var Res: Text)
    var
        T: Record "LT CTX SC 721";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S722()
    var
        T: Record "LT CTX SC 722";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E722(var Res: Text)
    var
        T: Record "LT CTX SC 722";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L722(var Res: Text)
    var
        T: Record "LT CTX SC 722";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S723()
    var
        T: Record "LT CTX SC 723";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E723(var Res: Text)
    var
        T: Record "LT CTX SC 723";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L723(var Res: Text)
    var
        T: Record "LT CTX SC 723";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S724()
    var
        T: Record "LT CTX SC 724";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E724(var Res: Text)
    var
        T: Record "LT CTX SC 724";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L724(var Res: Text)
    var
        T: Record "LT CTX SC 724";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S725()
    var
        T: Record "LT CTX SC 725";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E725(var Res: Text)
    var
        T: Record "LT CTX SC 725";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L725(var Res: Text)
    var
        T: Record "LT CTX SC 725";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S726()
    var
        T: Record "LT CTX SC 726";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E726(var Res: Text)
    var
        T: Record "LT CTX SC 726";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L726(var Res: Text)
    var
        T: Record "LT CTX SC 726";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S727()
    var
        T: Record "LT CTX SC 727";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E727(var Res: Text)
    var
        T: Record "LT CTX SC 727";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L727(var Res: Text)
    var
        T: Record "LT CTX SC 727";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S728()
    var
        T: Record "LT CTX SC 728";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E728(var Res: Text)
    var
        T: Record "LT CTX SC 728";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L728(var Res: Text)
    var
        T: Record "LT CTX SC 728";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S729()
    var
        T: Record "LT CTX SC 729";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E729(var Res: Text)
    var
        T: Record "LT CTX SC 729";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L729(var Res: Text)
    var
        T: Record "LT CTX SC 729";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S730()
    var
        T: Record "LT CTX SC 730";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E730(var Res: Text)
    var
        T: Record "LT CTX SC 730";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L730(var Res: Text)
    var
        T: Record "LT CTX SC 730";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S731()
    var
        T: Record "LT CTX SC 731";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E731(var Res: Text)
    var
        T: Record "LT CTX SC 731";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L731(var Res: Text)
    var
        T: Record "LT CTX SC 731";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S732()
    var
        T: Record "LT CTX SC 732";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E732(var Res: Text)
    var
        T: Record "LT CTX SC 732";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L732(var Res: Text)
    var
        T: Record "LT CTX SC 732";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure S733()
    var
        T: Record "LT CTX SC 733";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E733(var Res: Text)
    var
        T: Record "LT CTX SC 733";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L733(var Res: Text)
    var
        T: Record "LT CTX SC 733";
    begin
        T.SetRange(PK, 1);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S734()
    var
        T: Record "LT CTX SC 734";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E734(var Res: Text)
    var
        T: Record "LT CTX SC 734";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L734(var Res: Text)
    var
        T: Record "LT CTX SC 734";
    begin
        T.PK := 1;
        T.Mark(true);
        T.MarkedOnly(true);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S735()
    var
        T: Record "LT CTX SC 735";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E735(var Res: Text)
    var
        T: Record "LT CTX SC 735";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L735(var Res: Text)
    var
        T: Record "LT CTX SC 735";
    begin
        T.ReadIsolation := IsolationLevel::ReadUncommitted;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S736()
    var
        T: Record "LT CTX SC 736";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E736(var Res: Text)
    var
        T: Record "LT CTX SC 736";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L736(var Res: Text)
    var
        T: Record "LT CTX SC 736";
    begin
        T.ReadIsolation := IsolationLevel::UpdLock;
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S737()
    var
        T: Record "LT CTX SC 737";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E737(var Res: Text)
    var
        T: Record "LT CTX SC 737";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L737(var Res: Text)
    var
        T: Record "LT CTX SC 737";
    begin
        T.SetCurrentKey(V);
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S738()
    var
        T: Record "LT CTX SC 738";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L738(var Res: Text)
    begin
        Res := 'none';
    end;

    local procedure S739()
    var
        T: Record "LT CTX SC 739";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L739(var Res: Text)
    var
        T: Record "LT CTX SC 739";
    begin
        Res := Format(T.Count());
    end;

    local procedure S740()
    var
        T: Record "LT CTX SC 740";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E740(var Res: Text)
    var
        T: Record "LT CTX SC 740";
    begin
        Res := Format(T.Count());
    end;

    local procedure L740(var Res: Text)
    var
        T: Record "LT CTX SC 740";
    begin
        Res := Format(T.Count());
    end;

    local procedure S741()
    var
        T: Record "LT CTX SC 741";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L741(var Res: Text)
    var
        T: Record "LT CTX SC 741";
    begin
        Res := Format(T.Count());
        Res := Format(T.Count());
    end;

    local procedure S742()
    var
        T: Record "LT CTX SC 742";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L742(var Res: Text)
    var
        T: Record "LT CTX SC 742";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S743()
    var
        T: Record "LT CTX SC 743";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E743(var Res: Text)
    var
        T: Record "LT CTX SC 743";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L743(var Res: Text)
    var
        T: Record "LT CTX SC 743";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S744()
    var
        T: Record "LT CTX SC 744";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L744(var Res: Text)
    var
        T: Record "LT CTX SC 744";
    begin
        Res := Format(T.FindFirst(), 0, 9);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S745()
    var
        T: Record "LT CTX SC 745";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L745(var Res: Text)
    var
        T: Record "LT CTX SC 745";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S746()
    var
        T: Record "LT CTX SC 746";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E746(var Res: Text)
    var
        T: Record "LT CTX SC 746";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L746(var Res: Text)
    var
        T: Record "LT CTX SC 746";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S747()
    var
        T: Record "LT CTX SC 747";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L747(var Res: Text)
    var
        T: Record "LT CTX SC 747";
    begin
        Res := Format(T.FindSet(), 0, 9);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S748()
    var
        T: Record "LT CTX SC 748";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L748(var Res: Text)
    var
        T: Record "LT CTX SC 748";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S749()
    var
        T: Record "LT CTX SC 749";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E749(var Res: Text)
    var
        T: Record "LT CTX SC 749";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L749(var Res: Text)
    var
        T: Record "LT CTX SC 749";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S750()
    var
        T: Record "LT CTX SC 750";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L750(var Res: Text)
    var
        T: Record "LT CTX SC 750";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S751()
    var
        T: Record "LT CTX SC 751";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L751(var Res: Text)
    begin
        Res := 'none';
    end;

    local procedure S752()
    var
        T: Record "LT CTX SC 752";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L752(var Res: Text)
    var
        T: Record "LT CTX SC 752";
    begin
        Res := Format(T.Count());
    end;

    local procedure S753()
    var
        T: Record "LT CTX SC 753";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E753(var Res: Text)
    var
        T: Record "LT CTX SC 753";
    begin
        Res := Format(T.Count());
    end;

    local procedure L753(var Res: Text)
    var
        T: Record "LT CTX SC 753";
    begin
        Res := Format(T.Count());
    end;

    local procedure S754()
    var
        T: Record "LT CTX SC 754";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L754(var Res: Text)
    var
        T: Record "LT CTX SC 754";
    begin
        Res := Format(T.Count());
        Res := Format(T.Count());
    end;

    local procedure S755()
    var
        T: Record "LT CTX SC 755";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L755(var Res: Text)
    var
        T: Record "LT CTX SC 755";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S756()
    var
        T: Record "LT CTX SC 756";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E756(var Res: Text)
    var
        T: Record "LT CTX SC 756";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L756(var Res: Text)
    var
        T: Record "LT CTX SC 756";
    begin
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S757()
    var
        T: Record "LT CTX SC 757";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L757(var Res: Text)
    var
        T: Record "LT CTX SC 757";
    begin
        Res := Format(T.FindFirst(), 0, 9);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure S758()
    var
        T: Record "LT CTX SC 758";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L758(var Res: Text)
    var
        T: Record "LT CTX SC 758";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S759()
    var
        T: Record "LT CTX SC 759";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E759(var Res: Text)
    var
        T: Record "LT CTX SC 759";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L759(var Res: Text)
    var
        T: Record "LT CTX SC 759";
    begin
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S760()
    var
        T: Record "LT CTX SC 760";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L760(var Res: Text)
    var
        T: Record "LT CTX SC 760";
    begin
        Res := Format(T.FindSet(), 0, 9);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure S761()
    var
        T: Record "LT CTX SC 761";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L761(var Res: Text)
    var
        T: Record "LT CTX SC 761";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S762()
    var
        T: Record "LT CTX SC 762";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure E762(var Res: Text)
    var
        T: Record "LT CTX SC 762";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L762(var Res: Text)
    var
        T: Record "LT CTX SC 762";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S763()
    var
        T: Record "LT CTX SC 763";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L763(var Res: Text)
    var
        T: Record "LT CTX SC 763";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure S764()
    var
        T: Record "LT CTX SC 764";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L764(var Res: Text)
    begin
        Res := 'none';
    end;

    local procedure S765()
    var
        T: Record "LT CTX SC 765";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L765(var Res: Text)
    var
        T: Record "LT CTX SC 765";
    begin
        Res := Format(T.Count());
    end;

    local procedure S766()
    var
        T: Record "LT CTX SC 766";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L766(var Res: Text)
    begin
        Res := 'none';
    end;

    local procedure S767()
    var
        T: Record "LT CTX SC 767";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L767(var Res: Text)
    var
        T: Record "LT CTX SC 767";
    begin
        Res := Format(T.Count());
    end;

    local procedure S768()
    var
        T: Record "LT CTX SC 768";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L768(var Res: Text)
    begin
        Res := 'none';
    end;

    local procedure S769()
    var
        T: Record "LT CTX SC 769";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L769(var Res: Text)
    var
        T: Record "LT CTX SC 769";
    begin
        Res := Format(T.Count());
    end;

    local procedure S770()
    var
        T: Record "LT CTX SC 770";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L770(var Res: Text)
    begin
        Res := 'none';
    end;

    local procedure S771()
    var
        T: Record "LT CTX SC 771";
    begin
        T.DeleteAll();
        T.PK := 1;
        T.V := 1;
        T.Insert();
    end;

    local procedure L771(var Res: Text)
    var
        T: Record "LT CTX SC 771";
    begin
        Res := Format(T.Count());
    end;

    local procedure L772(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7720, 7722);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E773(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7730, 7732);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L773(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7730, 7732);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L774(var Res: Text)
    var
        T: Record Integer;
        B: Boolean;
    begin
        T.SetRange(Number, 7740, 7742);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure E775(var Res: Text)
    var
        T: Record Integer;
        B: Boolean;
    begin
        T.SetRange(Number, 7750, 7752);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L775(var Res: Text)
    var
        T: Record Integer;
        B: Boolean;
    begin
        T.SetRange(Number, 7750, 7752);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L776(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7760, 7762);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E777(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7770, 7772);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L777(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7770, 7772);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L778(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7780, 7782);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure E779(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7790, 7792);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L779(var Res: Text)
    var
        T: Record Integer;
    begin
        T.SetRange(Number, 7790, 7792);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L780(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7800, DMY2Date(1, 1, 2000) + 7802);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E781(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7810, DMY2Date(1, 1, 2000) + 7812);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L781(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7810, DMY2Date(1, 1, 2000) + 7812);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L782(var Res: Text)
    var
        T: Record Date;
        B: Boolean;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7820, DMY2Date(1, 1, 2000) + 7822);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure E783(var Res: Text)
    var
        T: Record Date;
        B: Boolean;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7830, DMY2Date(1, 1, 2000) + 7832);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L783(var Res: Text)
    var
        T: Record Date;
        B: Boolean;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7830, DMY2Date(1, 1, 2000) + 7832);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L784(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7840, DMY2Date(1, 1, 2000) + 7842);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E785(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7850, DMY2Date(1, 1, 2000) + 7852);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L785(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7850, DMY2Date(1, 1, 2000) + 7852);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L786(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7860, DMY2Date(1, 1, 2000) + 7862);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure E787(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7870, DMY2Date(1, 1, 2000) + 7872);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L787(var Res: Text)
    var
        T: Record Date;
    begin
        T.SetRange("Period Type", T."Period Type"::Date);
        T.SetRange("Period Start", DMY2Date(1, 1, 2000) + 7870, DMY2Date(1, 1, 2000) + 7872);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L788(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1788);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E789(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1789);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L789(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1789);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L790(var Res: Text)
    var
        T: Record Field;
        B: Boolean;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1790);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure E791(var Res: Text)
    var
        T: Record Field;
        B: Boolean;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1791);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L791(var Res: Text)
    var
        T: Record Field;
        B: Boolean;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1791);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L792(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1792);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E793(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1793);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L793(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1793);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L794(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1794);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure E795(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1795);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L795(var Res: Text)
    var
        T: Record Field;
    begin
        T.SetRange(TableNo, Database::"LT CTX Read");
        T.SetRange("No.", 1, 1795);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L796(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87796);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E797(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87797);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L797(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87797);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure L798(var Res: Text)
    var
        T: Record AllObj;
        B: Boolean;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87798);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure E799(var Res: Text)
    var
        T: Record AllObj;
        B: Boolean;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87799);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L799(var Res: Text)
    var
        T: Record AllObj;
        B: Boolean;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87799);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L800(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87800);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E801(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87801);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L801(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87801);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure L802(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87802);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure E803(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87803);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure L803(var Res: Text)
    var
        T: Record AllObj;
    begin
        T.SetRange("Object Type", T."Object Type"::Table);
        T.SetRange("Object ID", 86690, 87803);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure E804(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -804);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L804(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -804);
        Res := Format(T.Count());
    end;

    local procedure E805(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -805);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L805(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -805);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E806(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -806);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L806(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -806);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E807(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -807);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L807(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -807);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E808(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -808);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L808(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -808);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E809(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -809);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L809(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -809);
        Res := Format(T.Count());
    end;

    local procedure E810(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -810);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L810(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -810);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E811(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -811);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L811(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -811);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E812(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -812);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L812(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -812);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E813(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -813);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L813(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -813);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E814(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
        I: Integer;
    begin
        T.SetFilter(V, '<>%1', -814);
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L814(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -814);
        Res := Format(T.Count());
    end;

    local procedure E815(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
        I: Integer;
    begin
        T.SetFilter(V, '<>%1', -815);
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L815(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -815);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E816(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
        I: Integer;
    begin
        T.SetFilter(V, '<>%1', -816);
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L816(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -816);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E817(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
        I: Integer;
    begin
        T.SetFilter(V, '<>%1', -817);
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L817(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -817);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E818(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
        I: Integer;
    begin
        T.SetFilter(V, '<>%1', -818);
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L818(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -818);
        Res := Format(T.IsEmpty(), 0, 9);
    end;

    local procedure E819(var Res: Text)
    var
        T: Record "LT CTX Rows 1024";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -819);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L819(var Res: Text)
    var
        T: Record "LT CTX Rows 1024";
    begin
        T.SetFilter(V, '<>%1', -819);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E820(var Res: Text)
    var
        T: Record "LT CTX Rows 1024";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -820);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L820(var Res: Text)
    var
        T: Record "LT CTX Rows 1024";
    begin
        T.SetFilter(V, '<>%1', -820);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E821(var Res: Text)
    var
        T: Record "LT CTX Rows 1024";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -821);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L821(var Res: Text)
    var
        T: Record "LT CTX Rows 1024";
    begin
        T.SetFilter(V, '<>%1', -821);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E822(var Res: Text)
    var
        T: Record "LT CTX Rows 1025";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -822);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L822(var Res: Text)
    var
        T: Record "LT CTX Rows 1025";
    begin
        T.SetFilter(V, '<>%1', -822);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E823(var Res: Text)
    var
        T: Record "LT CTX Rows 1025";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -823);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L823(var Res: Text)
    var
        T: Record "LT CTX Rows 1025";
    begin
        T.SetFilter(V, '<>%1', -823);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E824(var Res: Text)
    var
        T: Record "LT CTX Rows 1025";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -824);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L824(var Res: Text)
    var
        T: Record "LT CTX Rows 1025";
    begin
        T.SetFilter(V, '<>%1', -824);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E825(var Res: Text)
    var
        T: Record "LT CTX Rows W1024";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -825);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L825(var Res: Text)
    var
        T: Record "LT CTX Rows W1024";
    begin
        T.SetFilter(V, '<>%1', -825);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E826(var Res: Text)
    var
        T: Record "LT CTX Rows W1024";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -826);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L826(var Res: Text)
    var
        T: Record "LT CTX Rows W1024";
    begin
        T.SetFilter(V, '<>%1', -826);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E827(var Res: Text)
    var
        T: Record "LT CTX Rows W1024";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -827);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L827(var Res: Text)
    var
        T: Record "LT CTX Rows W1024";
    begin
        T.SetFilter(V, '<>%1', -827);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E828(var Res: Text)
    var
        T: Record "LT CTX Rows W2000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -828);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L828(var Res: Text)
    var
        T: Record "LT CTX Rows W2000";
    begin
        T.SetFilter(V, '<>%1', -828);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E829(var Res: Text)
    var
        T: Record "LT CTX Rows W2000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -829);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L829(var Res: Text)
    var
        T: Record "LT CTX Rows W2000";
    begin
        T.SetFilter(V, '<>%1', -829);
        Res := Format(T.Find('-'), 0, 9);
    end;

    local procedure E830(var Res: Text)
    var
        T: Record "LT CTX Rows W2000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -830);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L830(var Res: Text)
    var
        T: Record "LT CTX Rows W2000";
    begin
        T.SetFilter(V, '<>%1', -830);
        Res := Format(T.FindSet(), 0, 9);
    end;

    local procedure E831(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -831);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure L831(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -831);
        Res := Format(T.FindFirst(), 0, 9);
    end;

    local procedure E832(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
        I: Integer;
    begin
        T.SetFilter(V, '<>%1', -832);
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L832(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -832);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S833()
    var
        T: Record "LT CTX SC 833";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 1000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E833(var Res: Text)
    var
        T: Record "LT CTX SC 833";
        B: Boolean;
        I: Integer;
    begin
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L833(var Res: Text)
    var
        T: Record "LT CTX SC 833";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S834()
    var
        T: Record "LT CTX SC 834";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 1000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E834(var Res: Text)
    var
        T: Record "LT CTX SC 834";
        B: Boolean;
        I: Integer;
    begin
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L834(var Res: Text)
    var
        T: Record "LT CTX SC 834";
    begin
        Res := Format(T.Get(500), 0, 9);
    end;

    local procedure S835()
    var
        T: Record "LT CTX SC 835";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 1000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E835(var Res: Text)
    var
        T: Record "LT CTX SC 835";
        B: Boolean;
        I: Integer;
    begin
        B := T.FindSet(); if B then begin I := 1; while (I < 500) and (T.Next() <> 0) do I += 1; end; Res := Format(B, 0, 9);
    end;

    local procedure L835(var Res: Text)
    var
        T: Record "LT CTX SC 835";
    begin
        Res := Format(T.Get(900), 0, 9);
    end;

    local procedure E836(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -836);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L836(var Res: Text)
    var
        T: Record "LT CTX Rows 5000";
    begin
        T.SetFilter(V, '<>%1', -836);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S837()
    var
        T: Record "LT CTX SC 837";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 5000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E837(var Res: Text)
    var
        T: Record "LT CTX SC 837";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L837(var Res: Text)
    var
        T: Record "LT CTX SC 837";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S838()
    var
        T: Record "LT CTX SC 838";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 5000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E838(var Res: Text)
    var
        T: Record "LT CTX SC 838";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L838(var Res: Text)
    var
        T: Record "LT CTX SC 838";
    begin
        Res := Format(T.Get(3000), 0, 9);
    end;

    local procedure E839(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
        B: Boolean;
    begin
        T.SetFilter(V, '<>%1', -839);
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L839(var Res: Text)
    var
        T: Record "LT CTX Rows 1000";
    begin
        T.SetFilter(V, '<>%1', -839);
        Res := Format(T.FindLast(), 0, 9);
    end;

    local procedure S840()
    var
        T: Record "LT CTX SC 840";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 1000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E840(var Res: Text)
    var
        T: Record "LT CTX SC 840";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L840(var Res: Text)
    var
        T: Record "LT CTX SC 840";
    begin
        Res := Format(T.Get(1), 0, 9);
    end;

    local procedure S841()
    var
        T: Record "LT CTX SC 841";
        I: Integer;
    begin
        T.DeleteAll();
        for I := 1 to 1000 do begin T.PK := I; T.V := I; T.Insert(); end;
    end;

    local procedure E841(var Res: Text)
    var
        T: Record "LT CTX SC 841";
        B: Boolean;
    begin
        B := T.FindSet(); if B then begin repeat until T.Next() = 0; end; Res := Format(B, 0, 9);
    end;

    local procedure L841(var Res: Text)
    var
        T: Record "LT CTX SC 841";
    begin
        Res := Format(T.Get(900), 0, 9);
    end;

    local procedure Rows1000()
    var
        T: Record "LT CTX Rows 1000";
        I: Integer;
    begin
        if Filled.Contains(197900) then
            exit;
        T.DeleteAll();
        for I := 1 to 1000 do begin
            T.PK := I;
            T.V := I;
            T.Insert();
        end;
        Filled.Add(197900);
    end;

    local procedure Rows1024()
    var
        T: Record "LT CTX Rows 1024";
        I: Integer;
    begin
        if Filled.Contains(197901) then
            exit;
        T.DeleteAll();
        for I := 1 to 1024 do begin
            T.PK := I;
            T.V := I;
            T.Insert();
        end;
        Filled.Add(197901);
    end;

    local procedure Rows1025()
    var
        T: Record "LT CTX Rows 1025";
        I: Integer;
    begin
        if Filled.Contains(197902) then
            exit;
        T.DeleteAll();
        for I := 1 to 1025 do begin
            T.PK := I;
            T.V := I;
            T.Insert();
        end;
        Filled.Add(197902);
    end;

    local procedure Rows5000()
    var
        T: Record "LT CTX Rows 5000";
        I: Integer;
    begin
        if Filled.Contains(197903) then
            exit;
        T.DeleteAll();
        for I := 1 to 5000 do begin
            T.PK := I;
            T.V := I;
            T.Insert();
        end;
        Filled.Add(197903);
    end;

    local procedure RowsW1024()
    var
        T: Record "LT CTX Rows W1024";
        I: Integer;
    begin
        if Filled.Contains(197904) then
            exit;
        T.DeleteAll();
        for I := 1 to 1024 do begin
            T.PK := I;
            T.V := I; T.F1 := PadStr('', 100, 'x'); T.F2 := PadStr('', 100, 'x'); T.F3 := PadStr('', 100, 'x'); T.F4 := PadStr('', 100, 'x'); T.F5 := PadStr('', 100, 'x'); T.F6 := PadStr('', 100, 'x'); T.F7 := PadStr('', 100, 'x'); T.F8 := PadStr('', 100, 'x'); T.F9 := PadStr('', 100, 'x'); T.F10 := PadStr('', 100, 'x');
            T.Insert();
        end;
        Filled.Add(197904);
    end;

    local procedure RowsW2000()
    var
        T: Record "LT CTX Rows W2000";
        I: Integer;
    begin
        if Filled.Contains(197905) then
            exit;
        T.DeleteAll();
        for I := 1 to 2000 do begin
            T.PK := I;
            T.V := I; T.F1 := PadStr('', 100, 'x'); T.F2 := PadStr('', 100, 'x'); T.F3 := PadStr('', 100, 'x'); T.F4 := PadStr('', 100, 'x'); T.F5 := PadStr('', 100, 'x'); T.F6 := PadStr('', 100, 'x'); T.F7 := PadStr('', 100, 'x'); T.F8 := PadStr('', 100, 'x'); T.F9 := PadStr('', 100, 'x'); T.F10 := PadStr('', 100, 'x');
            T.Insert();
        end;
        Filled.Add(197905);
    end;
}
