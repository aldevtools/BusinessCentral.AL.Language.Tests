// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Fixtures of XRecNestedMatrixSidHeldTests.Codeunit.al

table 80600 "LT XN7H Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
        field(3; Qty; Integer) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        if not Setup.Armed() then
            exit;
        Rec.Val := 'mod';
        if Setup.Triggers() then
            Rec.Modify(true)
        else
            Rec.Modify();
    end;

    trigger OnModify()
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        case Setup.TakeHook() of
            'KEEPX':
                Setup.Keep(xRec);
            'GO':
                Setup.Go(Rec);
        end;
    end;

    trigger OnDelete()
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        case Setup.TakeHook() of
            'KEEPX':
                Setup.Keep(xRec);
            'GO':
                Setup.Go(Rec);
        end;
    end;

    trigger OnRename()
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        if Setup.TakeHook() = 'KEEPX' then
            Setup.Keep(xRec);
    end;
}

table 80602 "LT XN7H Rel"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
        field(4; Link; Code[20]) { TableRelation = "LT XN7H Row".K; }
        field(5; Data; Blob) { }
    }
    keys { key(PK; K) { Clustered = true; } }
}

codeunit 80601 "LT XN7H Setup"
{
    SingleInstance = true;

    var
        Kept: Record "LT XN7H Row";
        IsArmed: Boolean;
        NewId: Boolean;
        WithTriggers: Boolean;
        WithId: Boolean;
        Hook: Text;

    procedure Arm(ANewId: Boolean; ATriggers: Boolean; AWithId: Boolean)
    begin
        IsArmed := false;
        Hook := '';
        NewId := ANewId;
        WithTriggers := ATriggers;
        WithId := AWithId;
    end;

    procedure Armed(): Boolean
    begin
        exit(IsArmed);
    end;

    procedure ArmNow()
    begin
        IsArmed := true;
    end;

    procedure Triggers(): Boolean
    begin
        exit(WithTriggers);
    end;

    procedure SetHook(NewHook: Text)
    begin
        Hook := NewHook;
    end;

    procedure TakeHook() Taken: Text
    begin
        Taken := Hook;
        Hook := '';
    end;

    procedure Keep(R: Record "LT XN7H Row")
    begin
        Kept := R;
    end;

    procedure GetKept(var R: Record "LT XN7H Row")
    begin
        R := Kept;
    end;

    procedure Go(var Row: Record "LT XN7H Row")
    begin
        Row.K := 'NEW';
        Row.Val := 'buf';
        Row.Qty := 5;
        if NewId then
            Row.SystemId := CreateGuid();
        IsArmed := true;
        if WithId then
            Row.Insert(true, true)
        else
            Row.Insert(true);
        IsArmed := false;
    end;

    procedure GoRef(var Ref: RecordRef)
    begin
        Ref.Field(1).Value := 'NEW';
        Ref.Field(2).Value := 'buf';
        Ref.Field(3).Value := 5;
        if NewId then
            Ref.Field(Ref.SystemIdNo).Value := CreateGuid();
        IsArmed := true;
        if WithId then
            Ref.Insert(true, true)
        else
            Ref.Insert(true);
        IsArmed := false;
    end;
}

interface "LT XN7H IGo"
{
    procedure Go(Row: Record "LT XN7H Row");
}

codeunit 80602 "LT XN7H Impl" implements "LT XN7H IGo"
{
    procedure Go(Row: Record "LT XN7H Row")
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        Setup.Go(Row);
    end;
}

codeunit 80603 "LT XN7H Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnByValue(Row: Record "LT XN7H Row")
    begin
    end;
}

codeunit 80604 "LT XN7H Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XN7H Pub", 'OnByValue', '', false, false)]
    local procedure OnByValue(Row: Record "LT XN7H Row")
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        Setup.Go(Row);
    end;
}

codeunit 80605 "LT XN7H Run"
{
    TableNo = "LT XN7H Row";

    trigger OnRun()
    var
        Setup: Codeunit "LT XN7H Setup";
    begin
        Setup.Go(Rec);
    end;
}

page 80600 "LT XN7H List"
{
    PageType = List;
    SourceTable = "LT XN7H Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(Val; Rec.Val) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GoAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Setup: Codeunit "LT XN7H Setup";
                begin
                    Setup.Go(Rec);
                end;
            }
        }
    }
}

report 80600 "LT XN7H Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT XN7H Row")
        {
            DataItemTableView = where(K = const('OUT'));

            trigger OnAfterGetRecord()
            var
                Setup: Codeunit "LT XN7H Setup";
            begin
                Setup.Go(Row);
            end;
        }
    }
}

xmlport 80600 "LT XN7H Export"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(RowEl; "LT XN7H Row")
            {
                SourceTableView = where(K = const('OUT'));
                fieldelement(K; RowEl.K) { }

                trigger OnAfterGetRecord()
                var
                    Setup: Codeunit "LT XN7H Setup";
                begin
                    Setup.Go(RowEl);
                end;
            }
        }
    }
}

xmlport 80601 "LT XN7H Import"
{
    Direction = Import;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(RowEl; "LT XN7H Row")
            {
                AutoUpdate = true;
                fieldelement(K; RowEl.K) { }
                fieldelement(Val; RowEl.Val) { }

                trigger OnBeforeModifyRecord()
                var
                    Setup: Codeunit "LT XN7H Setup";
                begin
                    Setup.Go(RowEl);
                end;
            }
        }
    }
}
