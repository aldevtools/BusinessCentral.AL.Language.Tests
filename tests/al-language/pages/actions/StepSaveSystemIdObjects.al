// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: none; objects of StepSaveSystemIdTests.Codeunit.al
// Probe (al-runner issue 6924, pull request 11114): what a test page does when the save before a step raises the SystemId error.
//   StepSave_<page type>_<step>_<kind>: kind SID assigns Rec.SystemId in OnModifyRecord, NONE does not. Each cell has the answer of the
//   step, the last error, the page's error count, the row it shows, the stored rows and the triggers that ran, then the same for Close.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

table 80684 "LT XN7G Row"
{
    DataClassification = CustomerContent;
    fields { field(1; K; Code[10]) { } field(2; Val; Text[20]) { } field(3; Num; Integer) { } }
    keys { key(PK; K) { Clustered = true; } }
    trigger OnModify()
    var
        S: Codeunit "LT XN7G State";
        Other: Record "LT XN7G Row";
        I: ErrorInfo;
        N: Integer;
    begin
        S.Note('tM');
        case S.Kind() of
            'DLG':
                Error('boom table');
            'EMPTY':
                Error('');
            'TF':
                Rec.TestField(Num, 7);
            'FE':
                Rec.FieldError(Num, 'boom field');
            'NF':
                Other.Get('NONE');
            'DUP':
                begin
                    Other.K := 'R1';
                    Other.Insert();
                end;
            'DIV':
                N := 1 div Rec.Num;
            'INFO':
                begin
                    I.Message := 'boom info';
                    I.Title := 'title';
                    Error(I);
                end;
            'EVAL':
                Evaluate(N, 'abc');
            'LEN':
                Rec.Val := PadStr('x', 30 + Rec.Num, 'x');
        end;
    end;
}

codeunit 80684 "LT XN7G State"
{
    SingleInstance = true;

    var
        K: Text;
        L: Text;

    procedure Arm(NewKind: Text)
    begin
        K := NewKind;
        L := '';
    end;

    procedure Kind(): Text
    begin
        exit(K);
    end;

    procedure Is(X: Text): Boolean
    begin
        exit(K = X);
    end;

    procedure Note(X: Text)
    begin
        L += X + ',';
    end;

    procedure Take() R: Text
    begin
        R := L;
        L := '';
    end;
}

codeunit 80686 "LT XN7G Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7G Row", OnBeforeModifyEvent, '', false, false)]
    local procedure M(var Rec: Record "LT XN7G Row")
    var
        S: Codeunit "LT XN7G State";
    begin
        if S.Is('SUB') then
            Error('boom sub');
    end;
}

page 80686 "LT XN7G Card"
{
    PageType = Card;
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}

page 80687 "LT XN7G List"
{
    PageType = List;
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            repeater(R) { field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; } }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}

page 80688 "LT XN7G Doc"
{
    PageType = Document;
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}

page 80689 "LT XN7G Ws"
{
    PageType = Worksheet;
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            repeater(R) { field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; } }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}

page 80690 "LT XN7G None"
{
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}

page 80691 "LT XN7G Lines"
{
    PageType = ListPart;
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            repeater(R) { field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; } }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}

page 80692 "LT XN7G Host"
{
    PageType = Card;
    SourceTable = "LT XN7G Row";
    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; } field(Val; Rec.Val) { ApplicationArea = All; } part(Lines; "LT XN7G Lines") { ApplicationArea = All; }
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
                var
                    S: Codeunit "LT XN7G State";
                begin
                    S.Note('act');
                end;
            }
        }
    }
    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "LT XN7G State";
    begin
        S.Note('pM');
        if S.Is('SID') then
            Rec.SystemId := CreateGuid();
        if S.Is('PGERR') then
            Error('boom page');
        if S.Is('VETO') then
            exit(false);
        exit(true);
    end;
}
