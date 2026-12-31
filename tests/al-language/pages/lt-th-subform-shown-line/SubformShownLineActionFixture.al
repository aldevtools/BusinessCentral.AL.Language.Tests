// Fixtures for SubformShownLineActionTests.al (al-runner pull request 12651). The objects have the same shape as those of the
// standalone app the expected results were measured with. Only LT SL Action Tests uses them.

codeunit 85485 "LT SL AO Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry + ' ');
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;
}

// What the case under test does.
//   Edit: m = the test edits another field and OnModifyRecord sets the link; l = the test edits the link field itself.
//   Outcome: ok; er = Error('boom'); ee = Error(''); rt = Get of a missing row; uk = CurrPage.Update(true), then success;
//     run = `if Codeunit.Run` of a codeunit that fails.
//   Before: x = nothing; cx = Commit; r = the part's OnAfterGetRecord raises on a row of the new link.
codeunit 85486 "LT SL AO Cfg"
{
    SingleInstance = true;

    var
        Edit: Text;
        Outcome: Text;
        Before: Text;

    procedure Reset()
    begin
        ClearAll();
    end;

    procedure Set(NewEdit: Text; NewOutcome: Text; NewBefore: Text)
    begin
        Edit := NewEdit;
        Outcome := NewOutcome;
        Before := NewBefore;
    end;

    procedure GetEdit(): Text
    begin
        exit(Edit);
    end;

    procedure Raises(Doc: Code[10]): Boolean
    begin
        exit((Before = 'r') and (Doc = 'D2'));
    end;

    // The part of the action before an optional CurrPage.Update(true).
    procedure Act()
    var
        Log: Codeunit "LT SL AO Log";
    begin
        if Outcome = 'run' then begin
            if not Codeunit.Run(Codeunit::"LT SL AO Inner") then
                Log.Add('F');
        end else
            if Before = 'cx' then
                Commit();
    end;

    procedure Upd(): Boolean
    begin
        exit(Outcome = 'uk');
    end;

    procedure Fail()
    var
        Line: Record "LT SL AO Line";
    begin
        case Outcome of
            'er':
                Error('boom');
            'ee':
                Error('');
            'rt':
                Line.Get(999999);
        end;
    end;
}

codeunit 85487 "LT SL AO Inner"
{
    trigger OnRun()
    var
        Line: Record "LT SL AO Line";
    begin
        Line."Line No." := 7;
        Line."Doc No." := 'D2';
        Line.Insert();
        Error('inner');
    end;
}

codeunit 85488 "LT SL AO Data"
{
    // Headers D1 and D3 (D3 is the target of Next). Lines of D1: 10, 20, 30. Lines of D2, the new link: 15, 25, 35.
    procedure Make()
    var
        Doc: Record "LT SL AO Doc";
        Line: Record "LT SL AO Line";
        Sub: Record "LT SL AO Sub";
        Cfg: Codeunit "LT SL AO Cfg";
        Log: Codeunit "LT SL AO Log";
        i: Integer;
    begin
        Cfg.Reset();
        Doc.DeleteAll();
        Line.DeleteAll();
        Sub.DeleteAll();
        Doc."No." := 'D1';
        Doc."Link Code" := 'D1';
        Doc.Insert();
        Doc."No." := 'D3';
        Doc."Link Code" := 'D3';
        Doc.Insert();
        for i := 1 to 3 do
            Add('D1', i * 10);
        for i := 1 to 3 do
            Add('D2', i * 10 + 5);
        Add('D3', 17);
        Add('D3', 27);
        for i := 1 to 40 do begin
            Sub."Line No." := i;
            Sub."No." := 1;
            if i in [5, 7, 10, 15, 17, 20, 25, 27, 30, 35] then
                Sub.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Add(Doc: Code[10]; No: Integer)
    var
        Line: Record "LT SL AO Line";
    begin
        Line."Line No." := No;
        Line."Doc No." := Doc;
        Line.Insert();
    end;
}

table 85490 "LT SL AO Doc"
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

table 85491 "LT SL AO Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
        field(5; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 85492 "LT SL AO Sub"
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

// Part with both row triggers. Its OnAfterGetRecord raises when the case asks for it.
page 85493 "LT SL AO Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL AO Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r' + Format(Rec."Line No.") + Rec.Descr);
        if Cfg.Raises(Rec."Doc No.") then
            Error('RAISE%1', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Format(Rec."Line No.") + Rec.Descr);
    end;

    var
        Log: Codeunit "LT SL AO Log";
        Cfg: Codeunit "LT SL AO Cfg";
}

// Part with OnAfterGetRecord alone.
page 85494 "LT SL AO AGR"
{
    PageType = ListPart;
    SourceTable = "LT SL AO Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r' + Format(Rec."Line No.") + Rec.Descr);
    end;

    var
        Log: Codeunit "LT SL AO Log";
}

page 85495 "LT SL AO Subs"
{
    PageType = ListPart;
    SourceTable = "LT SL AO Sub";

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
        Log.Add('p' + Format(Rec."Line No.") + '.' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('q' + Format(Rec."Line No.") + '.' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT SL AO Log";
}

// BA: host with the OnAfterGetRecord part. BB: host with the part with both row triggers. PA: BA plus a part linked by Provider.
page 85496 "LT SL AO BA"
{
    PageType = Document;
    SourceTable = "LT SL AO Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "LT SL AO AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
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
                    Cfg.Act();
                    if Cfg.Upd() then
                        CurrPage.Update(true);
                    Log.Add('E');
                    Cfg.Fail();
                end;
            }
            action(Act2)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A2');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "LT SL AO Log";
        Cfg: Codeunit "LT SL AO Cfg";
}

page 85497 "LT SL AO BB"
{
    PageType = Document;
    SourceTable = "LT SL AO Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "LT SL AO Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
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
                    Cfg.Act();
                    if Cfg.Upd() then
                        CurrPage.Update(true);
                    Log.Add('E');
                    Cfg.Fail();
                end;
            }
            action(Act2)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A2');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "LT SL AO Log";
        Cfg: Codeunit "LT SL AO Cfg";
}

page 85498 "LT SL AO PA"
{
    PageType = Document;
    SourceTable = "LT SL AO Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "LT SL AO AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
            part(Subs; "LT SL AO Subs") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line No." = field("Line No."); }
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
                    Cfg.Act();
                    if Cfg.Upd() then
                        CurrPage.Update(true);
                    Log.Add('E');
                    Cfg.Fail();
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "LT SL AO Log";
        Cfg: Codeunit "LT SL AO Cfg";
}
