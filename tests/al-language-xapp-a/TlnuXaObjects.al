// Scope: in-scope
// Base table and page of the captions-without-a-unit probe (codeunit 60360 "TlCaption Without Unit" in tests/al-language).
// These objects have no translation unit: this app ships no en-US or de-DE file, and its other translation files hold
// no unit for them.
// local object: a table and a page of an app without an en-US or de-DE file are what another app extends here.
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
