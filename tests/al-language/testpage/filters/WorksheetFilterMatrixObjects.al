// local object: the test checks what an earlier filter, the row before Run, OnNewRecord and the Enum members do to TestPage.Filter.SetFilter
// Fixtures of codeunit "XA R3 WFM Tests" (WorksheetFilterMatrixTests.al).

enum 86401 "XA R3 Kind"
{
    Extensible = false;
    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
}

enum 86402 "XA R3 Two"
{
    Extensible = false;
    value(0; Off) { }
    value(1; On) { }
}

enum 86403 "XA R3 Many"
{
    Extensible = false;
    value(0; M0) { }
    value(1; M1) { }
    value(2; M2) { }
    value(3; M3) { }
    value(4; M4) { }
    value(5; M5) { }
    value(6; M6) { }
    value(7; M7) { }
    value(8; M8) { }
    value(9; M9) { }
}

enum 86404 "XA R3 Gap"
{
    Extensible = false;
    value(0; Zero) { Caption = 'Nothing'; }
    value(1; One) { Caption = 'Single'; }
    value(5; Five) { Caption = 'Handful'; }
    value(9; Nine) { Caption = 'Almost ten'; }
}

enum 86405 "XA R3 NoZero"
{
    Extensible = false;
    value(1; First) { }
    value(2; Second) { }
    value(3; Third) { }
}

table 86402 "XA R3 Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; IsHist; Boolean) { }
        field(3; Kind; Enum "XA R3 Kind") { }
        field(4; Two; Enum "XA R3 Two") { }
        field(5; Many; Enum "XA R3 Many") { }
        field(6; Gap; Enum "XA R3 Gap") { }
        field(7; NoZero; Enum "XA R3 NoZero") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure Seed()
    var
        I: Integer;
        Gaps: List of [Integer];
    begin
        Gaps.AddRange(0, 1, 5, 9, 0, 1);
        for I := 1 to 6 do
            if not Rec.Get(I) then begin
                Rec.Init();
                Rec.Id := I;
                Rec.IsHist := I mod 3 = 0;
                if Rec.IsHist then
                    Rec.Kind := Rec.Kind::Beta;
                Rec.Two := Enum::"XA R3 Two".FromInteger(I mod 2);
                Rec.Many := Enum::"XA R3 Many".FromInteger(I - 1);
                Rec.Gap := Enum::"XA R3 Gap".FromInteger(Gaps.Get(I));
                Rec.NoZero := Enum::"XA R3 NoZero".FromInteger((I - 1) mod 3 + 1);
                Rec.Insert(true);
            end;
    end;
}

codeunit 86403 "XA R3 Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 86404 "XA R3 Subscribers"
{
    var
        Log: Codeunit "XA R3 Log";

    [EventSubscriber(ObjectType::Page, Page::"XA R3 Run", 'OnRaised', '', false, false)]
    local procedure OnRun()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R3 Stored", 'OnRaised', '', false, false)]
    local procedure OnStored()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R3 New Ins Sub", 'OnRaised', '', false, false)]
    local procedure OnNewInsSub()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R3 New NoIns Sub", 'OnRaised', '', false, false)]
    local procedure OnNewNoInsSub()
    begin
        Log.Add('sub');
    end;
}

page 86412 "XA R3 Run"
{
    PageType = Worksheet;
    SourceTable = "XA R3 Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
                field(TwoCtl; Rec.Two) { ApplicationArea = All; }
                field(ManyCtl; Rec.Many) { ApplicationArea = All; }
                field(GapCtl; Rec.Gap) { ApplicationArea = All; }
                field(NoZeroCtl; Rec.NoZero) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
            action(Replace)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.SetRange(IsHist, false);
                    Rec.SetRange(Kind, Rec.Kind::Alpha);
                    CurrPage.Update(false);
                end;
            }
            action(Remove)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.SetRange(IsHist);
                    Rec.SetRange(Kind);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure Prep(What: Text)
    begin
        case What of
            'fill':
                Rec.Seed();
            'true':
                Rec.SetRange(IsHist, true);
            'false':
                Rec.SetRange(IsHist, false);
            'text':
                Rec.SetFilter(IsHist, 'Yes');
            'ne':
                Rec.SetFilter(IsHist, '<>Yes');
            'or':
                Rec.SetFilter(IsHist, 'Yes|No');
            'range':
                Rec.SetRange(IsHist, false, true);
            'kbeta':
                Rec.SetRange(Kind, Rec.Kind::Beta);
            'kalpha':
                Rec.SetRange(Kind, Rec.Kind::Alpha);
            'ktext':
                Rec.SetFilter(Kind, 'Beta');
            'kne':
                Rec.SetFilter(Kind, '<>Beta');
            'kor':
                Rec.SetFilter(Kind, 'Alpha|Beta');
            'krange':
                Rec.SetRange(Kind, Rec.Kind::Alpha, Rec.Kind::Beta);
            'idrange':
                Rec.SetRange(Id, 2, 5);
            'first':
                Rec.Get(1);
            'mid':
                Rec.Get(3);
            'mid4':
                Rec.Get(4);
            'findlast':
                Rec.FindLast();
            'outside':
                begin
                    Rec.Get(6);
                    Rec.SetRange(Id, 2, 5);
                end;
        end;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 86418 "XA R3 Stored"
{
    PageType = Worksheet;
    SourceTable = "XA R3 Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    procedure Prep(What: Text)
    begin
        case What of
            'first':
                Rec.Get(1);
            'mid':
                Rec.Get(3);
            'mid4':
                Rec.Get(4);
            'findlast':
                Rec.FindLast();
            'outside':
                begin
                    Rec.Get(6);
                    Rec.SetRange(Id, 2, 5);
                end;
        end;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 86419 "XA R3 New Ins Sub"
{
    PageType = Worksheet;
    SourceTable = "XA R3 Line";
    SourceTableTemporary = true;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VarCtl; PageVar) { ApplicationArea = All; }
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R3 Log";
    begin
        News += 1;
        PageVar := 'new' + Format(News);
        Rec.Id := 99;
        Rec.IsHist := true;
        Rec.Kind := Rec.Kind::Beta;
        Log.Add('new');
    end;

    var
        PageVar: Text;
        News: Integer;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 86421 "XA R3 New Ins NoSub"
{
    PageType = Worksheet;
    SourceTable = "XA R3 Line";
    SourceTableTemporary = true;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VarCtl; PageVar) { ApplicationArea = All; }
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R3 Log";
    begin
        News += 1;
        PageVar := 'new' + Format(News);
        Rec.Id := 99;
        Rec.IsHist := true;
        Rec.Kind := Rec.Kind::Beta;
        Log.Add('new');
    end;

    var
        PageVar: Text;
        News: Integer;
}

page 86422 "XA R3 New NoIns Sub"
{
    PageType = Worksheet;
    SourceTable = "XA R3 Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VarCtl; PageVar) { ApplicationArea = All; }
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R3 Log";
    begin
        News += 1;
        PageVar := 'new' + Format(News);
        Rec.Id := 99;
        Rec.IsHist := true;
        Rec.Kind := Rec.Kind::Beta;
        Log.Add('new');
    end;

    var
        PageVar: Text;
        News: Integer;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 86423 "XA R3 New NoIns NoSub"
{
    PageType = Worksheet;
    SourceTable = "XA R3 Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VarCtl; PageVar) { ApplicationArea = All; }
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R3 Log";
    begin
        News += 1;
        PageVar := 'new' + Format(News);
        Rec.Id := 99;
        Rec.IsHist := true;
        Rec.Kind := Rec.Kind::Beta;
        Log.Add('new');
    end;

    var
        PageVar: Text;
        News: Integer;
}
