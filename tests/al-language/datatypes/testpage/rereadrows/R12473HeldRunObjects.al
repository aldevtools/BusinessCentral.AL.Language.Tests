// Fixtures for R12473HeldRunTests.Codeunit.al: a report run or an error inside the trigger that saves a TestPage row.
// Where 1: table OnModify. Where 2: page OnModifyRecord.
// Kind 1: Report.RunModal. 2: Report.RunRequestPage. 3 to 9: Codeunit.Run of a codeunit that runs the report. 5: Error.
codeunit 87523 "RVQ H Log"
{
    SingleInstance = true;

    var
        Kind: Integer;
        Where: Integer;
        On: Boolean;
        DbFlag: Boolean;
        ClearIt: Boolean;
        Modifies: Integer;
        Acted: Integer;
        Steps: Text;

    procedure Arm(NewKind: Integer; NewWhere: Integer; Start: Boolean; FromDb: Boolean; Clear: Boolean)
    begin
        Kind := NewKind;
        Where := NewWhere;
        On := Start;
        DbFlag := FromDb;
        ClearIt := Clear;
        Modifies := 0;
        Acted := 0;
        Steps := '';
    end;

    procedure Disarm()
    begin
        Kind := 0;
    end;

    procedure Modify(From: Integer)
    var
        Flag: Record "RVQ H Flag";
        Run: Boolean;
    begin
        if (Where <> From) or (Kind = 0) then
            exit;
        Modifies += 1;
        if DbFlag then
            Run := Flag.Get(1) and Flag.On
        else
            Run := On;
        if not Run then
            exit;
        case Kind of
            1:
                Report.RunModal(Report::"RVQ H Report");
            2:
                if Report.RunRequestPage(Report::"RVQ H Report") = '' then;
            3:
                Codeunit.Run(Codeunit::"RVQ H Run");
            4:
                Codeunit.Run(Codeunit::"RVQ H RunModal");
            5:
                Error('boom');
            6:
                Codeunit.Run(Codeunit::"RVQ H Var Run");
            7:
                Codeunit.Run(Codeunit::"RVQ H Run Args");
            8:
                Codeunit.Run(Codeunit::"RVQ H Var RunModal");
            9:
                Codeunit.Run(Codeunit::"RVQ H Var Request");
        end;
    end;

    // For "RVQ H Behind Rec": the saving trigger reaches a report only through Codeunit.Run.
    procedure ModifyBehindCu()
    begin
        if Kind = 0 then
            exit;
        Modifies += 1;
        if not On then
            exit;
        case Kind of
            3:
                Codeunit.Run(Codeunit::"RVQ H Run");
            4:
                Codeunit.Run(Codeunit::"RVQ H RunModal");
        end;
    end;

    procedure Act()
    var
        Flag: Record "RVQ H Flag";
    begin
        Acted += 1;
        if not ClearIt then
            exit;
        On := false;
        if DbFlag then begin
            Flag.Get(1);
            Flag.On := false;
            Flag.Modify();
        end;
    end;

    procedure Counts(): Text
    begin
        exit(StrSubstNo('modify=%1 acted=%2', Modifies, Acted));
    end;

    procedure Step(NewStep: Text)
    begin
        Steps += NewStep + '; ';
    end;

    procedure AllSteps(): Text
    begin
        exit(Steps);
    end;
}

codeunit 87524 "RVQ H Run"
{
    trigger OnRun()
    begin
        Report.Run(Report::"RVQ H Report");
    end;
}

codeunit 87525 "RVQ H RunModal"
{
    trigger OnRun()
    begin
        Report.RunModal(Report::"RVQ H Report");
    end;
}

codeunit 87526 "RVQ H Var Run"
{
    trigger OnRun()
    var
        Rep: Report "RVQ H Report";
    begin
        Rep.Run();
    end;
}

codeunit 87527 "RVQ H Run Args"
{
    trigger OnRun()
    begin
        Report.Run(Report::"RVQ H Report", true);
    end;
}

codeunit 87528 "RVQ H Var RunModal"
{
    trigger OnRun()
    var
        Rep: Report "RVQ H Report";
    begin
        Rep.RunModal();
    end;
}

codeunit 87529 "RVQ H Var Request"
{
    trigger OnRun()
    var
        Rep: Report "RVQ H Report";
    begin
        if Rep.RunRequestPage() = '' then;
    end;
}

report 87524 "RVQ H Report"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content) { }
        }
    }
}

table 87523 "RVQ H Rec"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { }
    }

    trigger OnModify()
    var
        Log: Codeunit "RVQ H Log";
    begin
        Log.Modify(1);
    end;
}

// Used while a request page handler or report handler is bound.
table 87526 "RVQ H Behind Rec"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { }
    }

    trigger OnModify()
    var
        Log: Codeunit "RVQ H Log";
    begin
        Log.ModifyBehindCu();
    end;
}

page 87525 "RVQ H Behind Card"
{
    PageType = Card;
    SourceTable = "RVQ H Behind Rec";

    layout
    {
        area(Content)
        {
            field(IdF; Rec.Id) { ApplicationArea = All; }
            field(TxtF; Rec.Txt) { ApplicationArea = All; }
        }
    }
}

table 87524 "RVQ H Flag"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; On; Boolean) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

table 87525 "RVQ H Other"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

page 87523 "RVQ H Card"
{
    PageType = Card;
    SourceTable = "RVQ H Rec";

    layout
    {
        area(Content)
        {
            field(IdF; Rec.Id) { ApplicationArea = All; }
            field(TxtF; Rec.Txt) { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "RVQ H Log";
    begin
        Log.Modify(2);
    end;
}

page 87524 "RVQ H Other Card"
{
    PageType = Card;
    SourceTable = "RVQ H Other";

    layout
    {
        area(Content)
        {
            field(IdF; Rec.Id) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RVQ H Log";
                begin
                    Log.Act();
                end;
            }
        }
    }
}
