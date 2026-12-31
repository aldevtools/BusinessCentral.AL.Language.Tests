// Fixtures for SubformShownLineWalkTests.al (al-runner pull request 12651). The objects have the same shape as those of the
// standalone app the expected traces were measured with.

codeunit 81430 "LT SL Wlk Log"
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

    procedure Apply()
    var
        Line: Record "LT SL Wlk Line";
    begin
        if Effect in ['', 'none'] then
            exit;
        if not Line.Get(Target) then
            exit;
        case Effect of
            'del':
                Line.Delete();
            'mod':
                begin
                    Line.Descr := 'M';
                    Line.Modify();
                end;
            'outT':
                begin
                    Line.Tag := 'Z';
                    Line.Modify();
                end;
            'outQ':
                begin
                    Line.Qty := 9000;
                    Line.Modify();
                end;
        end;
    end;
}

table 81438 "LT SL Wlk Doc"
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

table 81439 "LT SL Wlk Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
        field(3; Qty; Integer) { }
        field(4; Tag; Code[10]) { }
        field(5; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 81440 "LT SL Wlk Sub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "No."; Integer) { }
    }

    keys
    {
        key(PK; "Line No.", "No.") { Clustered = true; }
    }
}

// Part with OnAfterGetRecord and OnAfterGetCurrRecord.
page 81430 "LT SL Wlk Lines"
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
        Log: Codeunit "LT SL Wlk Log";
}

// Part with OnAfterGetRecord alone.
page 81431 "LT SL Wlk AGR"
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
        Log: Codeunit "LT SL Wlk Log";
}

page 81432 "LT SL Wlk Subs"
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
        Log: Codeunit "LT SL Wlk Log";
}

page 81433 "LT SL Wlk H"
{
    PageType = Document;
    SourceTable = "LT SL Wlk Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL Wlk Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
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
                    Log.Apply();
                    Log.Add('E');
                end;
            }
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
    end;

    var
        Log: Codeunit "LT SL Wlk Log";
}

// Host with row triggers, part with OnAfterGetRecord alone.
page 81434 "LT SL Wlk HA"
{
    PageType = Document;
    SourceTable = "LT SL Wlk Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL Wlk AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CtlF)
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
            action(NBF) { ApplicationArea = All; }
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
    end;

    var
        Log: Codeunit "LT SL Wlk Log";
}

pageextension 81430 "LT SL Wlk HA Ext" extends "LT SL Wlk HA"
{
    actions
    {
        modify(NBF)
        {
            trigger OnBeforeAction()
            begin
                WlkLog.Add('A');
                WlkLog.Apply();
                CurrPage.Update(false);
                WlkLog.Add('E');
            end;
        }
    }

    var
        WlkLog: Codeunit "LT SL Wlk Log";
}

// Host without row triggers, part with OnAfterGetRecord alone.
page 81435 "LT SL Wlk H0"
{
    PageType = Document;
    SourceTable = "LT SL Wlk Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL Wlk AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CtlF)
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
            action(NBF) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "LT SL Wlk Log";
}

pageextension 81431 "LT SL Wlk H0 Ext" extends "LT SL Wlk H0"
{
    actions
    {
        modify(NBF)
        {
            trigger OnBeforeAction()
            begin
                WlkLog.Add('A');
                WlkLog.Apply();
                CurrPage.Update(false);
                WlkLog.Add('E');
            end;
        }
    }

    var
        WlkLog: Codeunit "LT SL Wlk Log";
}

// A second part linked by Provider to the subform.
page 81436 "LT SL Wlk HP"
{
    PageType = Document;
    SourceTable = "LT SL Wlk Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Wlk Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Subs; "LT SL Wlk Subs") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line No." = field("Line No."); }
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Wlk Log";
}

page 81437 "LT SL Wlk HPD"
{
    PageType = Document;
    SourceTable = "LT SL Wlk Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Wlk Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Subs; "LT SL Wlk Subs")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Line No." = field("Line No.");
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
                    Log.Add('E');
                end;
            }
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

    var
        Log: Codeunit "LT SL Wlk Log";
}
