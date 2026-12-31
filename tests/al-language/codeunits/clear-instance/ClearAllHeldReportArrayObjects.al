// Fixtures of ClearAllHeldReportArrayTests.al. The record type is "CARRRow" of ClearAllRunningReportObjects.al.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method

report 67026 "CARHPlain"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "CARRRow")
        {
        }
    }

    var
        TempOwn: Record "CARRRow" temporary;
        Num: Integer;

    procedure Prime(NewNum: Integer; WithRows: Boolean)
    begin
        Num := NewNum;
        if WithRows then begin
            TempOwn."No." := NewNum;
            TempOwn.Insert();
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

codeunit 67033 "CARHNest1"
{
    var
        TempRow: Record "CARRRow" temporary;
        Rps: array[1] of Report "CARHPlain";
        Num: Integer;

    procedure Prime(WithRows: Boolean)
    begin
        Num := 3;
        TempRow.Reset();
        TempRow.DeleteAll();
        if WithRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
        end;
        Rps[1].Prime(5, WithRows);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('n=%1 rows=%2 r1=%3', Num, TempRow.Count(), Rps[1].State()));
    end;
}

codeunit 67034 "CARHNest2"
{
    var
        TempRow: Record "CARRRow" temporary;
        Rps: array[2] of Report "CARHPlain";
        Num: Integer;

    procedure Prime(WithRows: Boolean)
    begin
        Num := 3;
        TempRow.Reset();
        TempRow.DeleteAll();
        if WithRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
        end;
        Rps[1].Prime(5, WithRows);
        Rps[2].Prime(6, WithRows);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('n=%1 rows=%2 r1=%3 r2=%4', Num, TempRow.Count(), Rps[1].State(), Rps[2].State()));
    end;
}

codeunit 67035 "CARHRoot1"
{
    var
        TempRow: Record "CARRRow" temporary;
        Nest: Codeunit "CARHNest1";

    procedure Prime(RootRows: Boolean; NestRows: Boolean)
    begin
        TempRow.DeleteAll();
        if RootRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
        end;
        Nest.Prime(NestRows);
    end;

    procedure Give(var Other: Codeunit "CARHNest1")
    begin
        Other := Nest;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('root.rows=%1 %2', TempRow.Count(), Nest.State()));
    end;
}

codeunit 67037 "CARHRoot2"
{
    var
        TempRow: Record "CARRRow" temporary;
        Nest: Codeunit "CARHNest2";

    procedure Prime(RootRows: Boolean; NestRows: Boolean)
    begin
        TempRow.DeleteAll();
        if RootRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
        end;
        Nest.Prime(NestRows);
    end;

    procedure Give(var Other: Codeunit "CARHNest2")
    begin
        Other := Nest;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('root.rows=%1 %2', TempRow.Count(), Nest.State()));
    end;
}
