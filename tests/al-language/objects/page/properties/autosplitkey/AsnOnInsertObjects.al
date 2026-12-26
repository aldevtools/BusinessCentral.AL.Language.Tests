// A page with OnInsertRecord saves a new AutoSplitKey line. The trigger's answer and writes depend on the mode that the test
// seeds: T true, F false, FIns stores Rec and answers false, K17/K25 set the key, FK17 sets it, stores and answers false,
// SecA/SecB/SecL store a second row above, below or last, FSec stores one and answers false.
table 94454 "ASN Oi Row"
{
    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Tag; Code[10]) { }
    }
    keys { key(PK; "Head Code", "Line No.") { Clustered = true; } }
}
table 94455 "ASN Oi Head"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Code; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
codeunit 94543 "ASN Oi Hook"
{
    SingleInstance = true;

    var
        Mode: Text;
        Head: Code[10];
        LogText: Text;

    procedure Seed(NewHead: Code[10]; RowCount: Integer; NewMode: Text)
    var
        Row: Record "ASN Oi Row";
        Header: Record "ASN Oi Head";
        I: Integer;
    begin
        Row.DeleteAll();
        Header.DeleteAll();
        Header.Id := 1;
        Header.Code := 'H';
        Header.Insert();
        Head := NewHead;
        Mode := '';
        LogText := '';
        for I := 1 to RowCount do
            Put(I * 10000, 'R' + Format(I));
        Mode := NewMode;
        Commit();
    end;

    procedure Put(No: Integer; Tag: Code[10])
    var
        Row: Record "ASN Oi Row";
    begin
        Row."Head Code" := Head;
        Row."Line No." := No;
        Row.Tag := Tag;
        if not Row.Insert() then
            LogText += ' exists' + Num(No);
    end;

    procedure OnInsert(var Rec: Record "ASN Oi Row"; xRec: Record "ASN Oi Row"; BelowxRec: Boolean): Boolean
    begin
        LogText += StrSubstNo(' I%1x%2%3', Num(Rec."Line No."), Num(xRec."Line No."), CopyStr(Format(BelowxRec, 0, 9), 1, 1));
        case Mode of
            'F':
                exit(false);
            'FIns':
                begin
                    Rec.Insert();
                    exit(false);
                end;
            'K17':
                if Rec.Tag = 'N1' then
                    Rec."Line No." := 17000;
            'K25':
                if Rec.Tag = 'N1' then
                    Rec."Line No." := 25000;
            'FK17':
                begin
                    if Rec.Tag = 'N1' then
                        Rec."Line No." := 17000;
                    Rec.Insert();
                    exit(false);
                end;
            'SecA':
                if Rec.Tag = 'N1' then
                    Put(Rec."Line No." - 1000, 'S');
            'SecB':
                if Rec.Tag = 'N1' then
                    Put(Rec."Line No." + 1000, 'S');
            'SecL':
                if Rec.Tag = 'N1' then
                    Put(90000, 'S');
            'FSec':
                if Rec.Tag = 'N1' then begin
                    Put(Rec."Line No." + 1000, 'S');
                    exit(false);
                end;
        end;
        exit(true);
    end;

    procedure Rows() Result: Text
    var
        Row: Record "ASN Oi Row";
    begin
        if Row.FindSet() then
            repeat
                Result += StrSubstNo('%1%2 ', Row.Tag + ':', Num(Row."Line No."));
            until Row.Next() = 0;
    end;

    procedure Log(): Text
    begin
        exit(LogText);
    end;

    procedure Num(No: Integer): Text
    begin
        exit(Format(No, 0, 9));
    end;
}
page 94437 "ASN Oi List"
{
    PageType = List;
    SourceTable = "ASN Oi Row";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Line No."; Rec."Line No.") { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(Hook.OnInsert(Rec, xRec, BelowxRec));
    end;

    var
        Hook: Codeunit "ASN Oi Hook";
}
page 94438 "ASN Oi Part"
{
    PageType = ListPart;
    SourceTable = "ASN Oi Row";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Line No."; Rec."Line No.") { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(Hook.OnInsert(Rec, xRec, BelowxRec));
    end;

    var
        Hook: Codeunit "ASN Oi Hook";
}
page 94439 "ASN Oi Card"
{
    PageType = Card;
    SourceTable = "ASN Oi Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "ASN Oi Part") { SubPageLink = "Head Code" = field(Code); }
        }
    }
}
page 94440 "ASN Oi Work"
{
    PageType = Worksheet;
    SourceTable = "ASN Oi Row";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Line No."; Rec."Line No.") { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(Hook.OnInsert(Rec, xRec, BelowxRec));
    end;

    var
        Hook: Codeunit "ASN Oi Hook";
}
