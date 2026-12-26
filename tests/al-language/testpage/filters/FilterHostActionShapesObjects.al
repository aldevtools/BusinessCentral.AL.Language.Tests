// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Objects of TestFilterHostActionShapes.al: more shapes of a host action that changes the filters of a part's Rec after the
// test filtered the part (al-runner 11805; follows TestFilterAfterRecReset.al).

// local object: the rows the parts walk, one field of each filtered type.
table 69812 "LT FSR2 Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Component No."; Code[20]) { DataClassification = CustomerContent; }
        field(2; Qty; Integer) { DataClassification = CustomerContent; }
        field(3; Kind; Option) { OptionMembers = Small,Large; DataClassification = CustomerContent; }
        field(4; Flag; Boolean) { DataClassification = CustomerContent; }
        field(5; Day; Date) { DataClassification = CustomerContent; }
        field(6; Amount; Decimal) { DataClassification = CustomerContent; }
        field(7; Name; Text[30]) { DataClassification = CustomerContent; }
        field(8; Uses; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FSR2 Use" where("Component No." = field("Component No.")));
        }
        field(9; Moment; DateTime) { DataClassification = CustomerContent; }
        field(10; Hour; Time) { DataClassification = CustomerContent; }
        field(11; Token; Guid) { DataClassification = CustomerContent; }
        field(12; Big; BigInteger) { DataClassification = CustomerContent; }
        field(13; Formula; DateFormula) { DataClassification = CustomerContent; }
        field(14; Span; Duration) { DataClassification = CustomerContent; }
    }

    keys
    {
        key(PK; "Component No.") { Clustered = true; }
    }
}

// local object: what the FlowField counts.
table 69813 "LT FSR2 Use"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = CustomerContent; }
        field(2; "Component No."; Code[20]) { DataClassification = CustomerContent; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: holds which change the page code makes and what it saw of Rec before and after it.
codeunit 69862 "LT FSR2 Ctl"
{
    SingleInstance = true;

    var
        Op: Text;
        LogText: Text;
        Step: Integer;

    procedure Setup(NewOp: Text)
    begin
        Op := NewOp;
        LogText := '';
        Step := 0;
    end;

    procedure Apply(var Rec: Record "LT FSR2 Row")
    var
        Other: Record "LT FSR2 Row";
    begin
        LogText += 'before ' + State(Rec);
        Step += 1;
        case Op of
            'two_getchain':
                if Step = 1 then begin
                    if Rec.Get('CHAIN') then;
                end else
                    Rec.Reset();
            'two_findlast':
                if Step = 1 then begin
                    if Rec.FindLast() then;
                end else
                    Rec.Reset();
            'two_reset':
                Rec.Reset();
            'buffer':
                begin
                    Rec.Reset();
                    if Rec.Get('CHAIN') then;
                    LogText += 'row ' + Rec."Component No." + ' ' + Format(Rec.Qty) + ' ';
                    Rec.Qty := 9;
                    LogText += 'changed ' + Rec."Component No." + ' ' + Format(Rec.Qty) + ' ';
                end;
            'init':
                begin
                    Rec.Reset();
                    if Rec.Get('CHAIN') then;
                    LogText += 'row ' + Rec."Component No." + ' ' + Format(Rec.Qty) + ' ';
                    Rec.Init();
                    LogText += 'changed ' + Rec."Component No." + ' ' + Format(Rec.Qty) + ' ';
                end;
            'reset':
                Rec.Reset();
            'clear':
                Rec.SetRange("Component No.");
            'other':
                Rec.SetRange("Component No.", 'WHEEL');
            'copy':
                Rec.Copy(Other);
            'setview':
                Rec.SetView('WHERE("Component No."=CONST(WHEEL))');
            'setrecfilter':
                begin
                    Rec.Reset();
                    if Rec.Get('CHAIN') then
                        Rec.SetRecFilter();
                end;
            'copyfilters':
                begin
                    Other.SetRange("Component No.", 'WHEEL');
                    Rec.CopyFilters(Other);
                end;
            'setfilter':
                Rec.SetFilter("Component No.", 'W*|C*');
            'getchain':
                begin
                    Rec.Reset();
                    if Rec.Get('CHAIN') then;
                end;
            'findlast':
                begin
                    Rec.Reset();
                    if Rec.FindLast() then;
                end;
            'delchain':
                begin
                    Rec.Reset();
                    if Rec.Get('CHAIN') then
                        Rec.Delete();
                end;
            'delsaddle':
                begin
                    Rec.Reset();
                    if Rec.Get('SADDLE') then
                        Rec.Delete();
                end;
            'nomatch':
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    Add(Rec, 'BELL', 3);
                end;
        end;
        LogText += 'after ' + State(Rec);
    end;

    procedure Peek(var Rec: Record "LT FSR2 Row")
    begin
        LogText += 'peek ' + State(Rec);
    end;

    local procedure State(var Rec: Record "LT FSR2 Row"): Text
    begin
        exit('[' + Rec.GetFilters() + ';n=' + Format(Rec.Count()) + '] ');
    end;

    procedure Log(): Text
    begin
        exit(LogText);
    end;

    procedure Fill(var Rec: Record "LT FSR2 Row")
    begin
        Add(Rec, 'WHEEL', 1);
        Add(Rec, 'SADDLE', 2);
        Add(Rec, 'BELL', 3);
        Add(Rec, 'CHAIN', 4);
        if Rec.FindFirst() then;
    end;

    local procedure Add(var Rec: Record "LT FSR2 Row"; ComponentNo: Code[20]; Quantity: Integer)
    begin
        Rec.Init();
        Rec."Component No." := ComponentNo;
        Rec.Qty := Quantity;
        if ComponentNo = 'SADDLE' then begin
            Rec.Kind := Rec.Kind::Large;
            Rec.Flag := true;
            Rec.Day := 20260102D;
            Rec.Amount := 2.5;
        end else begin
            Rec.Kind := Rec.Kind::Small;
            Rec.Flag := false;
            Rec.Day := 20260101D;
            Rec.Amount := 1.5;
        end;
        if ComponentNo = 'SADDLE' then begin
            Rec.Moment := CreateDateTime(20260102D, 100000T);
            Rec.Hour := 100000T;
            Rec.Token := '{22222222-2222-2222-2222-222222222222}';
            Rec.Big := 5000000002L;
            Evaluate(Rec.Formula, '<2D>');
            Rec.Span := 120000;
        end else begin
            Rec.Moment := CreateDateTime(20260101D, 090000T);
            Rec.Hour := 090000T;
            Rec.Token := '{11111111-1111-1111-1111-111111111111}';
            Rec.Big := 5000000001L;
            Evaluate(Rec.Formula, '<1D>');
            Rec.Span := 60000;
        end;
        Rec.Name := LowerCase(ComponentNo);
        Rec.Insert();
    end;
}

// local object: a ListPart over a temporary table is the shape under test.
page 69751 "LT FSR2 Temp Part"
{
    PageType = ListPart;
    SourceTable = "LT FSR2 Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Day; Rec.Day) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Uses; Rec.Uses) { ApplicationArea = All; }
                field(Moment; Rec.Moment) { ApplicationArea = All; }
                field(Hour; Rec.Hour) { ApplicationArea = All; }
                field(Token; Rec.Token) { ApplicationArea = All; }
                field(Big; Rec.Big) { ApplicationArea = All; }
                field(Formula; Rec.Formula) { ApplicationArea = All; }
                field(Span; Rec.Span) { ApplicationArea = All; }
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR2 Ctl";

    trigger OnOpenPage()
    begin
        Ctl.Fill(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;
}

// local object: a ListPart over a stored table is the shape under test.
page 69752 "LT FSR2 Part"
{
    PageType = ListPart;
    SourceTable = "LT FSR2 Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Day; Rec.Day) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Uses; Rec.Uses) { ApplicationArea = All; }
                field(Moment; Rec.Moment) { ApplicationArea = All; }
                field(Hour; Rec.Hour) { ApplicationArea = All; }
                field(Token; Rec.Token) { ApplicationArea = All; }
                field(Big; Rec.Big) { ApplicationArea = All; }
                field(Formula; Rec.Formula) { ApplicationArea = All; }
                field(Span; Rec.Span) { ApplicationArea = All; }
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR2 Ctl";

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;
}

// local object: a CardPart over a temporary table is the shape under test.
page 69753 "LT FSR2 Card Part"
{
    PageType = CardPart;
    SourceTable = "LT FSR2 Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Day; Rec.Day) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Uses; Rec.Uses) { ApplicationArea = All; }
                field(Moment; Rec.Moment) { ApplicationArea = All; }
                field(Hour; Rec.Hour) { ApplicationArea = All; }
                field(Token; Rec.Token) { ApplicationArea = All; }
                field(Big; Rec.Big) { ApplicationArea = All; }
                field(Formula; Rec.Formula) { ApplicationArea = All; }
                field(Span; Rec.Span) { ApplicationArea = All; }
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR2 Ctl";

    trigger OnOpenPage()
    begin
        Ctl.Fill(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;
}

// local object: a Card without a source table over 1 part(s) is the shape under test.
page 69754 "LT FSR2 Temp Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR2 Temp Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }
}

// local object: a Card without a source table over 1 part(s) is the shape under test.
page 69755 "LT FSR2 Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR2 Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }
}

// local object: a Card without a source table over 2 part(s) is the shape under test.
page 69756 "LT FSR2 Two Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR2 Temp Part") { ApplicationArea = All; }
            part(Other; "LT FSR2 Temp Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
            action(PeekOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Other.Page.PeekRec();
                end;
            }
            action(ChangeOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Other.Page.DoChange();
                end;
            }
            action(ChangeBoth)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                    CurrPage.Other.Page.DoChange();
                end;
            }
        }
    }
}

// local object: a Card without a source table over 3 part(s) is the shape under test.
page 69757 "LT FSR2 Three Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR2 Temp Part") { ApplicationArea = All; }
            part(Other; "LT FSR2 Temp Part") { ApplicationArea = All; }
            part(Third; "LT FSR2 Temp Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
            action(PeekOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Other.Page.PeekRec();
                end;
            }
            action(PeekThird)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Third.Page.PeekRec();
                end;
            }
            action(ChangeThird)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Third.Page.DoChange();
                end;
            }
        }
    }
}

// local object: a Card without a source table over 2 part(s) is the shape under test.
page 69758 "LT FSR2 Mixed Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR2 Temp Part") { ApplicationArea = All; }
            part(Info; "LT FSR2 Card Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }
}

// local object: the action that changes the part comes from a page extension.
pageextension 69759 "LT FSR2 Temp Host Ext" extends "LT FSR2 Temp Host"
{
    actions
    {
        addlast(Processing)
        {
            action(ExtChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                end;
            }
        }
    }
}
