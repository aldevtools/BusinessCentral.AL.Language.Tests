// local object: the tests assert page triggers, control names in error texts, DelayedInsert, page types and table triggers.
// Objects of TestPageSetValueExprNew_Tests.al: controls bound to a field of a page record variable (Buf).

codeunit 76440 "SVN Log"
{
    SingleInstance = true;

    var
        Text_: TextBuilder;
        Raise_: Boolean;

    procedure Reset()
    begin
        Text_.Clear();
        Raise_ := false;
    end;

    procedure Add(Value: Text)
    begin
        Text_.Append(Value + '; ');
    end;

    procedure Get(): Text
    begin
        exit(Text_.ToText());
    end;

    procedure SetRaise()
    begin
        Raise_ := true;
    end;

    procedure MaybeRaise()
    begin
        if Raise_ then
            Error('svn validate refused');
    end;

    procedure Note(Ctl: Text; Var_: Text; No: Integer; Name: Text; XNo: Integer; XName: Text)
    var
        Line: Record "SVN Line";
        Stored: Boolean;
    begin
        Stored := Line.Get(No);
        Add(StrSubstNo('val(%1) stored=%2 count=%3 var=[%4] rec=%5/%6 xrec=%7', Ctl, Stored, Line.Count(), Var_, No, Name, StrSubstNo('%1/%2', XNo, XName)));
        MaybeRaise();
    end;

    procedure Rows()
    var
        Line: Record "SVN Line";
    begin
        Add('rows:');
        if Line.FindSet() then
            repeat
                Add(StrSubstNo('%1/%2', Line."No.", Line.Name));
            until Line.Next() = 0;
    end;
}

table 76440 "SVN Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { } }

    trigger OnInsert()
    var
        Log: Codeunit "SVN Log";
    begin
        Log.Add(StrSubstNo('OnInsert(%1)', Rec."No."));
    end;

    trigger OnModify()
    var
        Log: Codeunit "SVN Log";
    begin
        Log.Add(StrSubstNo('OnModify(%1)', Rec."No."));
    end;
}

table 76441 "SVN Buf"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Txt; Text[10]) { }
        field(3; Dec; Decimal) { }
        field(4; Bool; Boolean) { }
        field(5; Opt; Option) { OptionMembers = First,Second; }
    }
    keys { key(PK; "No.") { } }
}

page 76440 "SVN Card"
{
    PageType = Card;
    SourceTable = "SVN Line";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(TxtC; Buf.Txt)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note('Txt', Buf.Txt, Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
            field(DecC; Buf.Dec)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note('Dec', Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
            field(BoolC; Buf.Bool)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note('Bool', Format(Buf.Bool), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
            field(OptC; Buf.Opt)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note('Opt', Format(Buf.Opt), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OnInsertRecord');
        exit(true);
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVN Log";
}

page 76441 "SVN Card Delayed"
{
    PageType = Card;
    SourceTable = "SVN Line";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(DecC; Buf.Dec)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note('Dec', Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OnInsertRecord');
        exit(true);
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVN Log";
}

page 76442 "SVN List"
{
    PageType = List;
    SourceTable = "SVN Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecC; Buf.Dec)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Note('Dec', Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                    end;
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OnInsertRecord');
        exit(true);
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVN Log";
}

page 76443 "SVN List Delayed"
{
    PageType = List;
    SourceTable = "SVN Line";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecC; Buf.Dec)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Note('Dec', Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                    end;
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OnInsertRecord');
        exit(true);
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVN Log";
}

page 76444 "SVN Part"
{
    PageType = ListPart;
    SourceTable = "SVN Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecC; Buf.Dec)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Note('Dec', Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                    end;
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OnInsertRecord');
        exit(true);
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVN Log";
}

page 76445 "SVN Part Delayed"
{
    PageType = ListPart;
    SourceTable = "SVN Line";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecC; Buf.Dec)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Note('Dec', Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                    end;
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OnInsertRecord');
        exit(true);
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVN Log";
}

page 76446 "SVN Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "SVN Part") { ApplicationArea = All; }
        }
    }
}

page 76447 "SVN Host Delayed"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "SVN Part Delayed") { ApplicationArea = All; }
        }
    }
}
