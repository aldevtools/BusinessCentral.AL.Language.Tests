// Fixtures for SubformShownLineSavedTests.al (al-runner pull request 12651). The objects have the same shape as those of the
// standalone app the expected traces were measured with. The line and sub tables are those of SubformShownLineWalkFixture.al.

codeunit 81435 "LT SL R4 Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];
        LastKind: Text;
        FirstNo: Integer;
        LastNo: Integer;
        Step: Integer;
        Edit: Text;
        BeforeUpd: Text;
        AfterUpd: Text;
        Grow: Text;
        GrowBy: Integer;
        FilterGrp: Integer;
        Shape: Text;
        SrcHeld: Integer;
        SrcNew: Integer;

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

    // Settings the tests hand to the pages.

    procedure ResetSettings()
    begin
        ClearAll();
    end;

    procedure SetEdit(NewEdit: Text)
    begin
        Edit := NewEdit;
    end;

    procedure GetEdit(): Text
    begin
        exit(Edit);
    end;

    procedure SetUpd(NewBefore: Text; NewAfter: Text)
    begin
        BeforeUpd := NewBefore;
        AfterUpd := NewAfter;
    end;

    procedure Before(): Text
    begin
        exit(BeforeUpd);
    end;

    procedure After(): Text
    begin
        exit(AfterUpd);
    end;

    procedure SetGrow(Dir: Text; By: Integer)
    begin
        Grow := Dir;
        GrowBy := By;
    end;

    // Lines are 10 apart; A adds before the first line, B after the last one.
    procedure DoGrow()
    var
        Line: Record "LT SL Wlk Line";
        Edge: Integer;
        i: Integer;
    begin
        if Grow = '' then
            exit;
        Line.SetRange("Doc No.", 'D1');
        if Grow = 'A' then begin
            Line.FindFirst();
            Edge := Line."Line No.";
        end else begin
            Line.FindLast();
            Edge := Line."Line No.";
        end;
        for i := 1 to GrowBy do begin
            Line.Init();
            if Grow = 'A' then
                Line."Line No." := Edge - i * 10
            else
                Line."Line No." := Edge + i * 10;
            Line."Doc No." := 'D1';
            Line.Insert();
        end;
        Grow := '';
    end;

    procedure SetFilterSpec(NewGrp: Integer; NewShape: Text)
    begin
        FilterGrp := NewGrp;
        Shape := NewShape;
    end;

    // R = range 20..50, X = exclusion of 20, on "Line No.".
    procedure PageFilter(var Line: Record "LT SL Wlk Line")
    begin
        if Shape = '' then
            exit;
        Line.FilterGroup(FilterGrp);
        if Shape = 'R' then
            Line.SetRange("Line No.", 20, 50)
        else
            Line.SetFilter("Line No.", '<>%1', 20);
        Line.FilterGroup(0);
    end;

    procedure SetSrc(Held: Integer; New: Integer)
    begin
        SrcHeld := Held;
        SrcNew := New;
    end;

    procedure ChangeSrc()
    var
        Line: Record "LT SL Wlk Line";
    begin
        if SrcNew = 0 then
            exit;
        Line.Get(SrcHeld);
        Line.Qty := SrcNew;
        Line.Modify();
    end;
}

table 81441 "LT SL R4 Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Descr; Text[30]) { }
        field(3; "Link Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The saves that move the link of a dirty header.
codeunit 81436 "LT SL R4 Events"
{
    [EventSubscriber(ObjectType::Table, Database::"LT SL R4 Doc", OnBeforeModifyEvent, '', false, false)]
    local procedure BeforeModifyDoc(var Rec: Record "LT SL R4 Doc"; var xRec: Record "LT SL R4 Doc"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SL R4 Log";
    begin
        if Log.GetEdit() <> 'tbl' then
            exit;
        Log.Add('BM');
        Rec."Link Code" := 'D2';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SL R4 Doc", OnAfterModifyEvent, '', false, false)]
    local procedure AfterModifyDoc(var Rec: Record "LT SL R4 Doc"; var xRec: Record "LT SL R4 Doc"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SL R4 Log";
    begin
        case Log.GetEdit() of
            'aft':
                begin
                    Log.Add('AM');
                    Rec."Link Code" := 'D2';
                end;
            'aftmod':
                begin
                    Log.SetEdit('');
                    Log.Add('AMM');
                    Rec."Link Code" := 'D2';
                    Rec.Modify();
                end;
        end;
    end;
}

// Part with OnAfterGetRecord and OnAfterGetCurrRecord.
page 81438 "LT SL R4 Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL Wlk Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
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
        Log: Codeunit "LT SL R4 Log";
}

// Part with OnAfterGetRecord alone.
page 81439 "LT SL R4 AGR"
{
    PageType = ListPart;
    SourceTable = "LT SL Wlk Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

// The two parts again, with a filter their own OnOpenPage sets.
page 81440 "LT SL R4 Lines F"
{
    PageType = ListPart;
    SourceTable = "LT SL Wlk Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.PageFilter(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('c', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

page 81441 "LT SL R4 AGR F"
{
    PageType = ListPart;
    SourceTable = "LT SL Wlk Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.PageFilter(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

page 81442 "LT SL R4 Subs"
{
    PageType = ListPart;
    SourceTable = "LT SL Wlk Sub";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('p' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('q' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

// Host without row triggers, part with OnAfterGetRecord alone. The part is linked by "Link Code".
page 81443 "LT SL R4 L0"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "LT SL R4 AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."Link Code");
                    Log.DoGrow();
                    Log.Add('E');
                end;
            }
            action(Bo) { ApplicationArea = All; }
            action(Ao) { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Rec."No.");
        if Log.GetEdit() = 'mrec' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

// Host without row triggers, part with both row triggers.
page 81444 "LT SL R4 L0B"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "LT SL R4 Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."Link Code");
                    Log.DoGrow();
                    Log.Add('E');
                end;
            }
            action(BA) { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Rec."No.");
        if Log.GetEdit() = 'mrec' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

// Host with row triggers, part with OnAfterGetRecord alone.
page 81445 "LT SL R4 LT"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "LT SL R4 AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."Link Code");
                    Log.DoGrow();
                    Log.Add('E');
                end;
            }
            action(Bo) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Rec."No.");
        if Log.GetEdit() = 'mrec' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "LT SL R4 Log";
}

// Actions without OnAction: OnBeforeAction and/or OnAfterAction come from a page extension.

pageextension 81432 "LT SL R4 L0 Ext" extends "LT SL R4 L0"
{
    actions
    {
        modify(Bo)
        {
            trigger OnBeforeAction()
            begin
                R4Log.Add('B');
                if R4Log.Before() = 'f' then CurrPage.Update(false);
                if R4Log.Before() = 't' then CurrPage.Update(true);
                R4Log.Add('b');
            end;
        }
        modify(Ao)
        {
            trigger OnAfterAction()
            begin
                R4Log.Add('F');
                if R4Log.After() = 'f' then CurrPage.Update(false);
                if R4Log.After() = 't' then CurrPage.Update(true);
                R4Log.Add('f');
            end;
        }
    }

    var
        R4Log: Codeunit "LT SL R4 Log";
}

pageextension 81433 "LT SL R4 L0B Ext" extends "LT SL R4 L0B"
{
    actions
    {
        modify(BA)
        {
            trigger OnBeforeAction()
            begin
                R4Log.Add('B');
                if R4Log.Before() = 'f' then CurrPage.Update(false);
                if R4Log.Before() = 't' then CurrPage.Update(true);
                R4Log.Add('b');
            end;

            trigger OnAfterAction()
            begin
                R4Log.Add('F');
                if R4Log.After() = 'f' then CurrPage.Update(false);
                if R4Log.After() = 't' then CurrPage.Update(true);
                R4Log.Add('f');
            end;
        }
    }

    var
        R4Log: Codeunit "LT SL R4 Log";
}

pageextension 81434 "LT SL R4 LT Ext" extends "LT SL R4 LT"
{
    actions
    {
        modify(Bo)
        {
            trigger OnBeforeAction()
            begin
                R4Log.Add('B');
                if R4Log.Before() = 'f' then CurrPage.Update(false);
                if R4Log.Before() = 't' then CurrPage.Update(true);
                R4Log.Add('b');
            end;
        }
    }

    var
        R4Log: Codeunit "LT SL R4 Log";
}

// Parts with a filter of their own, linked by field() and by const().

page 81446 "LT SL R4 F"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL R4 AGR F") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL R4 Log";
}

page 81447 "LT SL R4 FB"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL R4 Lines F") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL R4 Log";
}

page 81448 "LT SL R4 FCB"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL R4 Lines F") { ApplicationArea = All; SubPageLink = "Doc No." = const('D1'); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL R4 Log";
}

// The source part is linked by "No."; the sub part by "Line No." = field(Qty) of the source line.

page 81449 "LT SL R4 PA"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL R4 AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Subs; "LT SL R4 Subs") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line No." = field(Qty); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.ChangeSrc();
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL R4 Log";
}

page 81452 "LT SL R4 PB"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL R4 Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Subs; "LT SL R4 Subs") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line No." = field(Qty); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.ChangeSrc();
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL R4 Log";
}

page 81453 "LT SL R4 PAD"
{
    PageType = Document;
    SourceTable = "LT SL R4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL R4 AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Subs; "LT SL R4 Subs")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Line No." = field(Qty);
                SubPageView = sorting("Line No.", "No.") order(descending);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.ChangeSrc();
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL R4 Log";
}
