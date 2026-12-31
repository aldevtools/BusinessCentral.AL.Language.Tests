// Fixtures for SubformShownLineShapeTests.al: tables, log and linked parts (LT SL Shp *). Hosts: SubformShownLineShapeHosts.al.

codeunit 80850 "LT SL Shp Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];
        LastKind: Text;
        FirstNo: Integer;
        LastNo: Integer;
        Step: Integer;
        Target: Integer;
        Effect: Text;
        ShowPart: Boolean;

    // Consecutive rows of one trigger, 10 apart, are one range: r10..200.
    procedure Row(Kind: Text; No: Integer)
    begin
        if (Kind = LastKind) and ((No - LastNo = 10) or (No - LastNo = -10)) then
            if (Step = 0) or (Step = No - LastNo) then begin
                Step := No - LastNo;
                LastNo := No;
                Entries.Set(Entries.Count(), Kind + Format(FirstNo) + '..' + Format(No));
                exit;
            end;
        LastKind := Kind;
        Step := 0;
        FirstNo := No;
        LastNo := No;
        Entries.Add(Kind + Format(No));
    end;

    procedure Add(Entry: Text)
    begin
        LastKind := '';
        Entries.Add(Entry);
    end;

    procedure Reset()
    begin
        LastKind := '';
        Clear(Entries);
    end;

    procedure Get(): Text
    var
        Entry: Text;
        Result: Text;
    begin
        foreach Entry in Entries do begin
            if Result <> '' then
                Result += ' ';
            Result += Entry;
        end;
        exit(Result);
    end;

    procedure SetEffect(NewEffect: Text; No: Integer)
    begin
        Effect := NewEffect;
        Target := No;
    end;

    procedure SetShow(NewShow: Boolean)
    begin
        ShowPart := NewShow;
    end;

    procedure GetShow(): Boolean
    begin
        exit(ShowPart);
    end;

    procedure Apply()
    var
        Line: Record "LT SL Shp Line";
    begin
        case Effect of
            'del':
                begin
                    Line.Get(Target);
                    Line.Delete();
                end;
            'ins':
                begin
                    Line.Init();
                    Line."Line No." := Target;
                    Line."Doc No." := 'D1';
                    Line.Qty := Target;
                    Line.Insert();
                end;
            'mod':
                begin
                    Line.Get(Target);
                    Line.Tag := 'M';
                    Line.Modify();
                end;
        end;
    end;
}

table 80850 "LT SL Shp Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 80851 "LT SL Shp Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
        field(3; Qty; Integer) { }
        field(4; Tag; Code[10]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

page 80860 "LT SL Shp Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Apply();
                    Log.Add('E');
                end;
            }
            action(PartActUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Apply();
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('c', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80861 "LT SL Shp Lines B"
{
    PageType = ListPart;
    SourceTable = "LT SL Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('s', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('d', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80862 "LT SL Shp AGR"
{
    PageType = ListPart;
    SourceTable = "LT SL Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Apply();
                    Log.Add('E');
                end;
            }
            action(PartActUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Apply();
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80863 "LT SL Shp AGR B"
{
    PageType = ListPart;
    SourceTable = "LT SL Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('s', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80864 "LT SL Shp AGR C"
{
    PageType = ListPart;
    SourceTable = "LT SL Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('t', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80865 "LT SL Shp Fact"
{
    PageType = CardPart;
    SourceTable = "LT SL Shp Doc";

    layout
    {
        area(Content)
        {
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('f' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Shp Log";
}
