// local object: the tests assert table names in error texts, OnInsert errors, page triggers, page types and row reads.
// Objects of TestPageSetValueExprRows_Tests.al. Table "SVN Buf" comes from TestPageSetValueExprNew_Objects.al.

codeunit 88004 "SVB Log"
{
    SingleInstance = true;

    var
        Text_: TextBuilder;
        Flag_: Text;

    procedure Reset()
    begin
        Text_.Clear();
        Flag_ := '';
    end;

    procedure Add(Value: Text)
    begin
        Text_.Append(Value + '; ');
    end;

    procedure Get(): Text
    begin
        exit(Text_.ToText());
    end;

    procedure SetFlag(Value: Text)
    begin
        Flag_ := Value;
    end;

    procedure Flag(): Text
    begin
        exit(Flag_);
    end;

    procedure Note(Var_: Text; No: Integer; Name: Text; XNo: Integer; XName: Text)
    var
        Line: Record "SVB Line";
        Stored: Boolean;
    begin
        Stored := Line.Get(No);
        Add(StrSubstNo('val stored=%1 count=%2 var=[%3] rec=%4/%5 xrec=%6', Stored, Line.Count(), Var_, No, Name, StrSubstNo('%1/%2', XNo, XName)));
    end;

    procedure Rows()
    var
        Line: Record "SVB Line";
    begin
        Add('rows:');
        if Line.FindSet() then
            repeat
                Add(StrSubstNo('%1/%2', Line."No.", Line.Name));
            until Line.Next() = 0;
    end;
}

table 88005 "SVB Line"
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
        Log: Codeunit "SVB Log";
    begin
        Log.Add(StrSubstNo('OnInsert(%1)', Rec."No."));
        if Rec."No." = 99 then
            Error('svb insert refused');
    end;
}

page 88008 "SVB List"
{
    PageType = List;
    SourceTable = "SVB Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            field(DecC; Buf.Dec)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note(Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Plain)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Buf.Dec := 7;
                    Log.Add('Plain');
                end;
            }
            action(UpdFalse)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Buf.Dec := 7;
                    CurrPage.Update(false);
                    Log.Add('UpdFalse');
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Buf.Dec := 7;
                    CurrPage.Update(true);
                    Log.Add('UpdTrue');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.Flag() = 'UPDATE' then begin
            CurrPage.Update(false);
            Log.Add('OpenUpdate');
        end;
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVB Log";
}

page 88009 "SVB Index"
{
    PageType = List;
    SourceTable = "SVB Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            field(Elem; Arr[Idx])
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Note(StrSubstNo('%1,%2 idx=%3', Arr[1], Arr[2], Idx), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Arr[1] := 11;
        Arr[2] := 22;
        Idx := 1;
    end;

    trigger OnAfterGetRecord()
    begin
        if (Log.Flag() = 'MOVE') and (Rec."No." = 3) then
            Idx := 2;
    end;

    var
        Arr: array[2] of Decimal;
        Idx: Integer;
        Log: Codeunit "SVB Log";
}

page 88010 "SVB Row Array"
{
    PageType = List;
    SourceTable = "SVB Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Elem; Arr[1])
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Note(Format(Arr[1]), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                    end;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Arr[1] := Rec."No." * 10;
        Log.Add(StrSubstNo('agr(%1)', Rec."No."));
    end;

    var
        Arr: array[2] of Decimal;
        Log: Codeunit "SVB Log";
}

page 88011 "SVB Document"
{
    PageType = Document;
    SourceTable = "SVB Line";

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
                    Log.Note(Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Line: Record "SVB Line";
    begin
        if Log.Flag() = 'OPENINSERT' then begin
            Line."No." := 5;
            Line.Insert();
        end;
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVB Log";
}

page 88012 "SVB Card"
{
    PageType = Card;
    SourceTable = "SVB Line";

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
                    Log.Note(Format(Buf.Dec), Rec."No.", Rec.Name, xRec."No.", xRec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Line: Record "SVB Line";
    begin
        if Log.Flag() = 'OPENINSERT' then begin
            Line."No." := 5;
            Line.Insert();
        end;
    end;

    var
        Buf: Record "SVN Buf";
        Log: Codeunit "SVB Log";
}
