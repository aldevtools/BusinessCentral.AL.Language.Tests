// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Objects of PColSrcTests.al. "PColS State" holds which source of the running test fails, how and from where.

table 94184 "PColS Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }

    procedure Method(): Integer
    var
        State: Codeunit "PColS State";
        Raise: Codeunit "PColS Raise";
    begin
        if State.IsBad() and (State.Form() = 2) then
            Raise.Raise(State.Kind());
        exit(2);
    end;
}

codeunit 94192 "PColS State"
{
    SingleInstance = true;

    var
        CurrentKind: Integer;
        CurrentForm: Integer;
        CurrentPlace: Integer;
        Bad: Boolean;

    // Form: 1 = the procedure in "1 + Fn()" raises, 2 = the table procedure "P.Method()" raises.
    // Place: 1 = from the parent's OnAfterGetRecord, 2 = the same and the child finds no records,
    // 3 = from the child's OnAfterGetRecord
    procedure Start(NewKind: Integer; NewForm: Integer; NewPlace: Integer)
    begin
        CurrentKind := NewKind;
        CurrentForm := NewForm;
        CurrentPlace := NewPlace;
        Bad := false;
    end;

    procedure Kind(): Integer
    begin
        exit(CurrentKind);
    end;

    procedure Form(): Integer
    begin
        exit(CurrentForm);
    end;

    procedure Place(): Integer
    begin
        exit(CurrentPlace);
    end;

    procedure SetBad(NewBad: Boolean)
    begin
        Bad := NewBad;
    end;

    procedure IsBad(): Boolean
    begin
        exit(Bad);
    end;
}

codeunit 94193 "PColS Raise"
{
    // 1 and 7 Error, 2 TestField, 3 FieldError, 4 Get of a missing row, 5 Modify of a stale row, 6 Insert of a duplicate.
    // Also used by the table of PColNestObjects.al.
    procedure Raise(Kind: Integer)
    var
        A: Record "PColS Row";
        B: Record "PColS Row";
    begin
        case Kind of
            1, 7:
                Error('boom %1', 7);
            2:
                begin
                    A.Get('A');
                    A.TestField(N, 99);
                end;
            3:
                begin
                    A.Get('A');
                    A.FieldError(N);
                end;
            4:
                A.Get('NONE');
            5:
                begin
                    A.Get('A');
                    B.Get('A');
                    A.N += 1;
                    A.Modify();
                    B.N += 2;
                    B.Modify();
                end;
            6:
                begin
                    A.PK := 'A';
                    A.Insert();
                end;
        end;
    end;
}

report 94184 "PColS Src"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "PColS Row")
        {
            DataItemTableView = sorting(PK) where(PK = const('A'));
            column(cPlus; 1 + Fn()) { }
            column(cMeth; P.Method()) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(cNo; Number) { }

                trigger OnPreDataItem()
                begin
                    if State.Place() = 2 then
                        SetRange(Number, 9);
                end;

                trigger OnAfterGetRecord()
                begin
                    if State.Place() = 3 then
                        State.SetBad(true);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                State.SetBad(State.Place() in [1, 2]);
            end;
        }
    }

    var
        State: Codeunit "PColS State";
        Raise: Codeunit "PColS Raise";

    local procedure Fn(): Integer
    begin
        if State.IsBad() and (State.Form() = 1) then
            Raise.Raise(State.Kind());
        exit(1);
    end;
}

report 94185 "PColS Src Flat"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "PColS Row")
        {
            DataItemTableView = sorting(PK) where(PK = const('A'));
            column(cPlus; 1 + Fn()) { }
            column(cMeth; P.Method()) { }

            trigger OnAfterGetRecord()
            begin
                State.SetBad(true);
            end;
        }
    }

    var
        State: Codeunit "PColS State";
        Raise: Codeunit "PColS Raise";

    local procedure Fn(): Integer
    begin
        if State.IsBad() and (State.Form() = 1) then
            Raise.Raise(State.Kind());
        exit(1);
    end;
}
