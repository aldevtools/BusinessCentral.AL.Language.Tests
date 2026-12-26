// Scope: fixture table and its tableextension, both in namespace TlCap.Ns, used by TlCaptionExtendedTable.al (codeunit 76037).

namespace TlCap.Ns;

table 76036 "TlCap Ns Ext"
{
    Caption = 'TlCap Ns Ext';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 76044 "TlCap Ns Ext Ext" extends "TlCap Ns Ext"
{
    fields
    {
        field(76044; Note; Text[30]) { }
    }
}
