// Scope: in-scope
// Base table and page of the captions-without-a-unit probe (codeunit 60360 "TlCaption Without Unit" in tests/al-language).
// These objects have no translation unit: the only file of this app, it-IT, holds texts of TlirXaObjects.al alone.
// tests/al-language extends both objects.

table 79976 "TLNU XA Base Row"
{
    Caption = 'TLNU XA base row caption';

    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }
}

page 79979 "TLNU XA Caption Card"
{
    PageType = Card;
    SourceTable = "TLNU XA Base Row";
    Caption = 'TLNU XA card caption';

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
        }
    }
}
