// Table, pages and log of "GRB Tests" (GetRecordAfterCloseTests.Codeunit.al). All pages use "GRB Line".
// "GRB Bare" has no trigger, action or procedure. "GRB Act" adds an action that calls CurrPage.Close,
// "GRB Proc" also a procedure, "GRB Trig" OnNewRecord and OnQueryClosePage. "GRB Work" is a Worksheet
// and "GRB Plus" a ListPlus with that same action.

table 96605 "GRB Line"
{
    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; N; Integer) { }
        field(3; Other; Code[20]) { }
    }
    keys { key(PK; "Doc No.", N) { } }
}

page 96619 "GRB Bare" { PageType = List; SourceTable = "GRB Line"; InsertAllowed = false; layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } } }

page 96620 "GRB Act"
{
    PageType = List;
    SourceTable = "GRB Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(CloseIt) { ApplicationArea = All; trigger OnAction() begin CurrPage.Close(); end; } } }
}

page 96621 "GRB Proc"
{
    PageType = List;
    SourceTable = "GRB Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(CloseIt) { ApplicationArea = All; trigger OnAction() begin CurrPage.Close(); end; } } }
    procedure Shown(): Text
    begin
        exit(Rec."Doc No.");
    end;
}

page 96622 "GRB Trig"
{
    PageType = List;
    SourceTable = "GRB Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(CloseIt) { ApplicationArea = All; trigger OnAction() begin CurrPage.Close(); end; } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "GRB Log";
    begin
        if Log.InNewRecord() then
            CurrPage.Close();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "GRB Log";
    begin
        Log.Add('q' + Rec."Doc No.");
        exit(true);
    end;
}

page 96623 "GRB Work"
{
    PageType = Worksheet;
    SourceTable = "GRB Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(CloseIt) { ApplicationArea = All; trigger OnAction() begin CurrPage.Close(); end; } } }
}

page 96624 "GRB Plus"
{
    PageType = ListPlus;
    SourceTable = "GRB Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(CloseIt) { ApplicationArea = All; trigger OnAction() begin CurrPage.Close(); end; } } }
}

codeunit 96610 "GRB Log"
{
    SingleInstance = true;

    var
        T: Text;
        How: Integer;

    procedure Start(NewHow: Integer)
    begin
        How := NewHow;
    end;

    procedure Way(): Integer
    begin
        exit(How);
    end;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Take() S: Text
    begin
        S := T;
        T := '';
    end;

    // Way 7: OnNewRecord closes the page. Way 8: OnNewRecord raises an error.
    procedure InNewRecord(): Boolean
    begin
        if How = 8 then
            Error('HELD');
        exit(How = 7);
    end;
}
