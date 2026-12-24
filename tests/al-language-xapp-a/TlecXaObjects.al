// Scope: in-scope
// Fixtures of "TlExtension Captions" (tests/al-language/localization/app-xliff/TlExtensionCaptions.al).

table 79950 "TLEC XA Row"
{
    Caption = 'TLEC XA row caption';

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 79951 "TLEC XA Three Table"
{
    Caption = 'TLEC XA three table caption';

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 79952 "TLEC XA Own Table"
{
    Caption = 'TLEC XA own table caption';

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 86534 "TLEC XA Own Table Ext" extends "TLEC XA Own Table"
{
    fields
    {
        field(86534; "TLEC A Field"; Integer) { Caption = 'TLEC A field'; }
    }
}

enum 86534 "TLEC XA Enum"
{
    Extensible = true;

    value(0; One) { Caption = 'TLEC XA value caption'; }
}

page 86534 "TLEC TwoApps"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC TwoApps own';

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

page 86535 "TLEC LowOnly"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC LowOnly own';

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

page 86537 "TLEC HighOnly"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC HighOnly own';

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

page 86538 "TLEC Three"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC Three own';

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

page 79950 "TLEC OwnExt"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC OwnExt own';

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

page 79951 "TLEC OneApp"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC OneApp own';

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

page 79952 "TLEC UnitLow"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC UnitLow own';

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

page 79953 "TLEC UnitHigh"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC UnitHigh own';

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

page 79954 "TLEC Part"
{
    PageType = CardPart;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC Part own';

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

pageextension 86534 "TLEC A OwnExt" extends "TLEC OwnExt"
{
    layout
    {
        addlast(Content)
        {
            field("TLEC A OwnExt Added"; Rec."No.") { ApplicationArea = All; }
        }
    }
}

page 79955 "TLEC Next Error"
{
    PageType = Card;
    SourceTable = "TLEC XA Row";
    Caption = 'TLEC Next Error own';

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Error('TLEC next failed');
    end;
}
