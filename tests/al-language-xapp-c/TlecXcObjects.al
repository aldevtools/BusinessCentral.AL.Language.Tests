// Scope: in-scope
// Fixtures of "TlExtension Captions" (tests/al-language/localization/app-xliff/TlExtensionCaptions.al).

page 79956 "TLEC UnitPage"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC UnitPage own';

    layout
    {
        area(Content)
        {
            field(SeenOpen; SeenOpen) { ApplicationArea = All; }
            field(SeenCur; SeenCur) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        SeenOpen := CurrPage.Caption();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        SeenCur := CurrPage.Caption();
    end;

    var
        SeenOpen: Text;
        SeenCur: Text;
}

page 79957 "TLEC UnitPageOnly"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC UnitPageOnly own';

    layout
    {
        area(Content)
        {
            field(SeenOpen; SeenOpen) { ApplicationArea = All; }
            field(SeenCur; SeenCur) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        SeenOpen := CurrPage.Caption();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        SeenCur := CurrPage.Caption();
    end;

    var
        SeenOpen: Text;
        SeenCur: Text;
}

pageextension 79960 "TLEC C TwoApps" extends "TLEC TwoApps"
{
    Caption = 'TLEC TwoApps from C';
}

pageextension 79961 "TLEC C LowOnly" extends "TLEC LowOnly"
{
    layout
    {
        addlast(Content)
        {
            field("TLEC C LowOnly Added"; Rec."No.") { ApplicationArea = All; }
        }
    }
}

pageextension 79962 "TLEC C HighOnly" extends "TLEC HighOnly"
{
    Caption = 'TLEC HighOnly from C';
}

pageextension 79963 "TLEC C Three" extends "TLEC Three"
{
    Caption = 'TLEC Three from C';
}

pageextension 79964 "TLEC C UnitLow" extends "TLEC UnitLow"
{
    Caption = 'TLEC UnitLow from C';
}

pageextension 79965 "TLEC C UnitHigh" extends "TLEC UnitHigh"
{
    Caption = 'TLEC UnitHigh from C';
}

pageextension 79966 "TLEC C Part" extends "TLEC Part"
{
    Caption = 'TLEC Part from C';
}

tableextension 79951 "TLEC C Three Ext" extends "TLEC XA Three Table"
{
    fields
    {
        field(79951; "TLEC C Field"; Integer) { Caption = 'TLEC C field'; }
    }
}
