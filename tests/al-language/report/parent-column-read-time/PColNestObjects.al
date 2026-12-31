// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Objects of PColNestTests.al. "PColN State" holds what the running test makes invalid and where.

table 94185 "PColN Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
    }
    keys { key(PK; PK) { Clustered = true; } }

    procedure Method(): Integer
    var
        State: Codeunit "PColN State";
        Raise: Codeunit "PColS Raise";
    begin
        if State.IsBad() then
            Raise.Raise(State.Kind());
        exit(2);
    end;
}

codeunit 94195 "PColN State"
{
    SingleInstance = true;

    var
        CurrentKind: Integer;
        CurrentPlace: Integer;
        Bad: Boolean;

    // Kind: 1 div, 2 mod, 3 array index, 4 List.Get, 5 function column, 6 1 + Fn(), 7 C.Method().
    // Place: 1 = the grandchild's OnAfterGetRecord spoils, 2 = the grandchild's OnPreDataItem spoils and finds no record,
    // 3 = the child spoils and the grandchild repairs, 4 = the child spoils and the grandchild does nothing
    procedure Start(NewKind: Integer; NewPlace: Integer)
    begin
        CurrentKind := NewKind;
        CurrentPlace := NewPlace;
        Bad := false;
    end;

    procedure Kind(): Integer
    begin
        exit(CurrentKind);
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

report 94186 "PColN Deep"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cTop; Number) { }

            dataitem(C; "PColN Row")
            {
                DataItemTableView = sorting(PK) where(PK = const('A'));
                column(cDiv; 10 div VDiv) { }
                column(cMod; 10 mod VMod) { }
                column(cArr; GArr[VIdx]) { }
                column(cList; GList.Get(VList)) { }
                column(cFn; Fn(1)) { }
                column(cPlus; 1 + Fn(2)) { }
                column(cMeth; C.Method()) { }

                dataitem(G; "Integer")
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(cG; Number) { }

                    trigger OnPreDataItem()
                    begin
                        if State.Place() = 2 then begin
                            Spoil();
                            SetRange(Number, 9);
                        end;
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if State.Place() = 1 then
                            Spoil();
                        if State.Place() = 3 then
                            Valid();
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Valid();
                    if State.Place() in [3, 4] then
                        Spoil();
                end;
            }
        }
    }

    var
        State: Codeunit "PColN State";
        GList: List of [Text];
        GArr: array[3] of Text;
        VDiv, VMod, VIdx, VList, VFn : Integer;

    local procedure Valid()
    begin
        VDiv := 2;
        VMod := 3;
        VIdx := 1;
        GArr[1] := 'one';
        Clear(GList);
        GList.Add('l1');
        VList := 1;
        VFn := 0;
        State.SetBad(false);
    end;

    local procedure Spoil()
    begin
        case State.Kind() of
            1:
                VDiv := 0;
            2:
                VMod := 0;
            3:
                VIdx := 99;
            4:
                VList := 9;
            5:
                VFn := 1;
            6:
                VFn := 2;
            7:
                State.SetBad(true);
        end;
    end;

    local procedure Fn(Which: Integer): Integer
    begin
        if VFn = Which then
            Error('boom %1', 7);
        exit(Which);
    end;
}

report 94187 "PColN Leaf"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cTop; Number) { }

            dataitem(C; "PColN Row")
            {
                DataItemTableView = sorting(PK) where(PK = const('A'));
                column(cDiv; 10 div VDiv) { }
                column(cMod; 10 mod VMod) { }
                column(cArr; GArr[VIdx]) { }
                column(cList; GList.Get(VList)) { }
                column(cFn; Fn(1)) { }
                column(cPlus; 1 + Fn(2)) { }
                column(cMeth; C.Method()) { }

                trigger OnAfterGetRecord()
                begin
                    Valid();
                    Spoil();
                end;
            }
        }
    }

    var
        State: Codeunit "PColN State";
        GList: List of [Text];
        GArr: array[3] of Text;
        VDiv, VMod, VIdx, VList, VFn : Integer;

    local procedure Valid()
    begin
        VDiv := 2;
        VMod := 3;
        VIdx := 1;
        GArr[1] := 'one';
        Clear(GList);
        GList.Add('l1');
        VList := 1;
        VFn := 0;
        State.SetBad(false);
    end;

    local procedure Spoil()
    begin
        case State.Kind() of
            1:
                VDiv := 0;
            2:
                VMod := 0;
            3:
                VIdx := 99;
            4:
                VList := 9;
            5:
                VFn := 1;
            6:
                VFn := 2;
            7:
                State.SetBad(true);
        end;
    end;

    local procedure Fn(Which: Integer): Integer
    begin
        if VFn = Which then
            Error('boom %1', 7);
        exit(Which);
    end;
}

report 94188 "PColN Two Up"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cDiv; 10 div VDiv) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(cNo; Number) { }

                dataitem(G; "Integer")
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(cG; Number) { }

                    trigger OnAfterGetRecord()
                    begin
                        VDiv := 0;
                    end;
                }
            }

            trigger OnAfterGetRecord()
            begin
                VDiv := 2;
            end;
        }
    }

    var
        VDiv: Integer;
}
