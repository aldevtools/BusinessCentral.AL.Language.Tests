// Objects of cross-app fixture B for the TransferFields probe of the record states of a removed source field (tests/al-language/record/transferfields-removed-state/).
// B extends the tables of fixture A, and Customer and Contact of Base Application, with removed fields on the source side and live fields of the same number
// on the target side. The field numbers are those of this app.
// local object: the owner app of each field is under test.

tableextension 65044 "REC TRS Src Ext" extends "REC TRS Src"
{
    fields
    {
        field(65031; "TRS S11"; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65032; "TRS S12"; Code[20]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65033; "TRS S13"; Text[30]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65034; "TRS S14"; Text[140]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65035; "TRS S15"; Text[2048]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65036; "TRS S16"; Code[100]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65037; "TRS S21"; Boolean) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65038; "TRS S22"; Integer) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65039; "TRS S23"; Date) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65040; "TRS S24"; Enum "REC TRS Kind") { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65041; "TRS S25"; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65042; "TRS S26"; Code[20]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65043; "TRS S27"; Text[30]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65030; "TRS Group No."; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 65045 "REC TRS Main Ext" extends "REC TRS Main Tgt"
{
    fields
    {
        field(65030; "TRS Prior No."; Code[20]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65046 "REC TRS C5 Ext" extends "REC TRS Tgt Code5"
{
    fields
    {
        field(65031; "TRS F11"; Code[5]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Code[5]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Code[5]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Code[5]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Code[5]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Code[5]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65047 "REC TRS C250 Ext" extends "REC TRS Tgt Code250"
{
    fields
    {
        field(65031; "TRS F11"; Code[250]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Code[250]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Code[250]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Code[250]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Code[250]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Code[250]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65048 "REC TRS T5 Ext" extends "REC TRS Tgt Text5"
{
    fields
    {
        field(65031; "TRS F11"; Text[5]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Text[5]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Text[5]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Text[5]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Text[5]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Text[5]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65249 "REC TRS T2048 Ext" extends "REC TRS Tgt Text2048"
{
    fields
    {
        field(65031; "TRS F11"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Text[2048]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65247 "REC TRS Live Ext" extends "REC TRS Tgt Live"
{
    fields
    {
        field(65037; "TRS L21"; Boolean) { DataClassification = SystemMetadata; }
        field(65038; "TRS L22"; Integer) { DataClassification = SystemMetadata; }
        field(65039; "TRS L23"; Date) { DataClassification = SystemMetadata; }
        field(65040; "TRS L24"; Enum "REC TRS Kind") { DataClassification = SystemMetadata; }
        field(65041; "TRS L25"; Code[10]) { DataClassification = SystemMetadata; }
        field(65042; "TRS L26"; Code[20]) { DataClassification = SystemMetadata; }
        field(65043; "TRS L27"; Text[30]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65248 "REC TRS Rem Ext" extends "REC TRS Tgt Removed"
{
    fields
    {
        field(65037; "TRS R21"; Boolean) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65038; "TRS R22"; Integer) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65039; "TRS R23"; Date) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65040; "TRS R24"; Enum "REC TRS Kind") { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65041; "TRS R25"; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65042; "TRS R26"; Code[20]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65043; "TRS R27"; Text[30]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

// The two Base Application tables of the real chain: the removed Code[10] field of the customer and the live Code[20] field of the contact.
tableextension 65245 "REC TRS Customer Ext" extends Customer
{
    fields
    {
        field(65030; "TRS Group No."; Code[10]) { DataClassification = CustomerContent; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 65246 "REC TRS Contact Ext" extends Contact
{
    fields
    {
        field(65030; "TRS Prior No."; Code[20]) { DataClassification = CustomerContent; }
    }
}

// ---- round 2 ----

tableextension 65240 "REC TRS Frm Src Ext" extends "REC TRS Frm Src"
{
    fields
    {
        field(65030; "TRS Group No."; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 65241 "REC TRS Frm Tgt Ext" extends "REC TRS Frm Tgt"
{
    fields
    {
        field(65030; "TRS Prior No."; Code[20]) { DataClassification = SystemMetadata; }
    }
}

tableextension 65242 "REC TRS Enum Src Ext" extends "REC TRS Enum Src"
{
    fields
    {
        field(65040; "TRS E1"; Enum "REC TRS Fixed Kind") { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65041; "TRS E2"; Enum "REC TRS Fixed Kind") { DataClassification = SystemMetadata; }
    }
}

tableextension 65243 "REC TRS Enum Live Ext" extends "REC TRS Enum Live"
{
    fields
    {
        field(65040; "TRS E1"; Enum "REC TRS Fixed Kind") { DataClassification = SystemMetadata; }
        field(65041; "TRS E2"; Enum "REC TRS Fixed Kind") { DataClassification = SystemMetadata; }
    }
}

tableextension 65244 "REC TRS Enum Rem Ext" extends "REC TRS Enum Rem"
{
    fields
    {
        field(65040; "TRS E1"; Enum "REC TRS Fixed Kind") { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65041; "TRS E2"; Enum "REC TRS Fixed Kind") { DataClassification = SystemMetadata; }
    }
}

// ---- Integer primary keys ----

tableextension 65250 "REC TRS Int Src Ext" extends "REC TRS Int Src"
{
    fields
    {
        field(65030; "TRS Group No."; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 65251 "REC TRS Int Tgt Ext" extends "REC TRS Int Tgt"
{
    fields
    {
        field(65030; "TRS Prior No."; Code[20]) { DataClassification = SystemMetadata; }
    }
}
