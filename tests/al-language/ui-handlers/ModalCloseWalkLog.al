// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: table "LT MC Close Row" (ModalCloseRow.al)
// local object: the trace, the per-site plan and the rows that close code writes; used by ModalCloseWalkTests.al only.
// A plan is "site=steps;site=steps". A site is <element>.<code>: element A, B, C (part) or H (host); code q / c (the page's OnQueryClosePage /
//   OnClosePage), qx / cx (page extension), qe, qf / ce, cf (first and second event subscriber). Steps: W write a row, K Commit,
//   M Message, F answer false, E Error.

table 70001 "LT MCW Kept"
{
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 70012 "LT MCW Log"
{
    SingleInstance = true;

    var
        Plan: Dictionary of [Text, Text];
        TraceTxt: Text;
        ErrTxt: Text;
        ActionMode: Boolean;

    procedure Start(PlanTxt: Text; FailByAction: Boolean)
    var
        Row: Record "LT MCW Kept";
        Src: Record "LT MC Close Row";
        Item: Text;
        P: Integer;
    begin
        Clear(Plan);
        TraceTxt := '';
        ErrTxt := '';
        ActionMode := FailByAction;
        Row.DeleteAll();
        Src.DeleteAll();
        Src."No." := 'S1';
        Src.Insert();
        Commit();
        Row."No." := 'PRE';
        Row.Insert();
        if PlanTxt <> '' then
            foreach Item in PlanTxt.Split(';') do begin
                P := StrPos(Item, '=');
                Plan.Add(Item.Substring(1, P - 1), Item.Substring(P + 1));
            end;
    end;

    procedure Hit(Site: Text; Info: Text): Boolean
    var
        Row: Record "LT MCW Kept";
        Steps: Text;
        I: Integer;
    begin
        TraceTxt += Site + Info + ' ';
        if not Plan.Get(Site, Steps) then
            exit(true);
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'W':
                    begin
                        Row.Init();
                        Row."No." := CopyStr(Site, 1, 20);
                        if Row.Insert() then;
                    end;
                'K':
                    Commit();
                'M':
                    Message('M:%1', Site);
                'F':
                    exit(false);
                'E':
                    Error('E:%1', Site);
            end;
        exit(true);
    end;

    procedure Note(What: Text)
    begin
        TraceTxt += What + ' ';
    end;

    procedure FailsByAction(): Boolean
    begin
        exit(ActionMode);
    end;

    procedure Caught()
    begin
        ErrTxt := GetLastErrorCode() + ':' + GetLastErrorText();
    end;

    // err = code and text RunModal raised, t = trace, rows = rows left, g = the global of the Page variable afterwards (-1: no variable).
    procedure Result(G: Integer): Text
    var
        Row: Record "LT MCW Kept";
        R: Text;
    begin
        R := 'err=' + ErrTxt + '|t=' + TraceTxt.TrimEnd() + '|rows=';
        if Row.FindSet() then
            repeat
                R += Row."No." + ',';
            until Row.Next() = 0;
        exit(R + '|g=' + Format(G));
    end;
}
