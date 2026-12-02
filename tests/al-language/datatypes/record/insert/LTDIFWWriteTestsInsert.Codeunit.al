// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-flowfields
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 86260..86263 (DiFwTables.al)
// Probe: observed on the corpus CI matrix; every literal asserted below is what the BC service tier produced.
// Facts: writing a value into a FlowField (corpus issue #665): assignment then Modify/Get/CalcFields, assignment then Insert, Validate,
// Modify(true) when only a FlowField changed (OnModify, xRec, SystemRowVersion, SystemModifiedAt),
// RecordRef/FieldRef Value, Validate and Modify, TransferFields and record assignment, Init/Clear/Reset/Find/Next/Get, SetAutoCalcFields,
// temporary records, Exist (Boolean) and Lookup (Text) FlowFields, assignment to a FlowFilter field, CalcFields after an assignment.
// Results: an assigned value stays in the variable until Get/Find/Next/Init/Clear (Reset keeps it); Modify and Insert accept it, write
// nothing (SystemRowVersion and SystemModifiedAt unchanged) and Get returns 0; Modify(true) still runs OnModify, with xRec = Rec.
// Validate on a Count, Exist or Lookup FlowField raises FlowFieldValidation ("The type of the <field> FlowField in the <table> table must be
// Decimal."), from Record.Validate and FieldRef.Validate, before OnValidate runs. Validate on a Sum FlowField inserts a row into the
// CalcFormula source table: next Entry No., the where-field set, Amount = new value - current sum (no row when they are equal), the
// Date Filter value (or the start of a range) in the field it filters. TransferFields and := copy FlowField values within the same table, not
// to or from normal fields of another table. CalcFields replaces an assigned value. ModifyAll on a FlowField does not compile (AL0779).
// Every test also reads the CalcFormula source table (LT DI FW Child) and the trigger log before and after the write ('src' and 'log').
// A call that may raise runs as `asserterror begin <call>; Error(NoErrorTok); end;` so both outcomes are observed; when it did not raise,
// the call runs again outside asserterror (asserterror rolls the database back to the Commit() just before it).
// Writer SF (al-runner issue 5857; CI legs 27.5, 28.5, 29.0 alike): a FlowFilter value assigned before Insert into a temporary record (a
// TableType = Temporary table or a temporary variable) is kept in the row: FindFirst, Next and Get read it back. A value assigned before
// Modify is not stored: Get after the Modify reads the inserted value.
// BC versions: 27, 28, 29

codeunit 56614 "LT DI FW Write Tests Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        NoErrorTok: Label 'DI-NO-ERROR', Locked = true;

    local procedure Seed()
    var
        Parent: Record "LT DI FW Parent";
        Child: Record "LT DI FW Child";
        LogRow: Record "LT DI FW Log";
        CopyRow: Record "LT DI FW Copy";
    begin
        Parent.DeleteAll(false);
        Child.DeleteAll(false);
        LogRow.DeleteAll(false);
        CopyRow.DeleteAll(false);
        AddParent(1, 'P1');
        AddParent(2, 'P2');
        AddParent(3, 'P3');
        AddChild(1, 1, 'A', 10, 20260110D);
        AddChild(2, 1, 'B', 20, 20260210D);
        AddChild(3, 1, 'C', 30, 20260310D);
        AddChild(4, 3, 'D', 5, 20260115D);
        LogRow.DeleteAll(false);
    end;

    local procedure AddParent(No: Integer; NewName: Text[30])
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Init();
        Parent."No." := No;
        Parent.Name := NewName;
        Parent.Insert(false);
    end;

    local procedure AddChild(EntryNo: Integer; ParentNo: Integer; NewCode: Text[30]; NewAmount: Decimal; PostingDate: Date)
    var
        Child: Record "LT DI FW Child";
    begin
        Child.Init();
        Child."Entry No." := EntryNo;
        Child."Parent No." := ParentNo;
        Child.Code := NewCode;
        Child.Amount := NewAmount;
        Child."Posting Date" := PostingDate;
        Child.Insert(false);
    end;

    // The CalcFormula source table: row count, then every row as entry|parent|code|amount|date.
    local procedure Src(): Text
    var
        Child: Record "LT DI FW Child";
        Result: Text;
    begin
        Result := 'n=' + Format(Child.Count());
        if Child.FindSet() then
            repeat
                Result += ';' + Format(Child."Entry No.") + '|' + Format(Child."Parent No.") + '|' + Child.Code + '|' + Format(Child.Amount, 0, 9) + '|' + Format(Child."Posting Date", 0, 9);
            until Child.Next() = 0;
        exit(Result);
    end;

    // The stored parent rows: no|name for every row.
    local procedure Parents(): Text
    var
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        Result := 'n=' + Format(Parent.Count());
        if Parent.FindSet() then
            repeat
                Result += ';' + Format(Parent."No.") + '|' + Parent.Name;
            until Parent.Next() = 0;
        exit(Result);
    end;

    // The trigger log since the last call (then emptied).
    local procedure TakeLog(): Text
    var
        LogRow: Record "LT DI FW Log";
        Result: Text;
    begin
        Result := 'n=' + Format(LogRow.Count());
        if LogRow.FindSet() then
            repeat
                Result += ';' + LogRow.Msg;
            until LogRow.Next() = 0;
        LogRow.DeleteAll(false);
        exit(Result);
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = NoErrorTok then begin
            ClearLastError();
            exit('ok');
        end;
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // ---- item 2: assignment on a new record, then Insert, Get and CalcFields ----
    [Test]
    procedure DI_AssignThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Other: Record "LT DI FW Parent";
        Result: Text;
    begin
        Seed();
        AddChild(5, 10, 'E', 1, 20260101D);
        Observer.Observe('src before', Src());
        Parent.Init();
        Parent."No." := 10;
        Parent.Name := 'P10';
        Parent."Child Count" := 7;
        Parent."Child Amount" := 99;
        Parent."Has Children" := false;
        Parent."First Child Code" := 'ZZ';
        Commit();
        asserterror begin
            Parent.Insert(true);
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Insert(true)', Result);
        if Result = 'ok' then
            Parent.Insert(true);
        Observer.Observe('after Insert', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount") + '/' + Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Observer.Observe('log', TakeLog());
        Other.Get(10);
        Observer.Observe('Get', Format(Other."Child Count") + '/' + Format(Other."Child Amount") + '/' + Format(Other."Has Children") + '/' + Other."First Child Code");
        Other.CalcFields("Child Count", "Child Amount", "Has Children", "First Child Code");
        Observer.Observe('CalcFields', Format(Other."Child Count") + '/' + Format(Other."Child Amount") + '/' + Format(Other."Has Children") + '/' + Other."First Child Code");
        Observer.Observe('src after', Src());
        Observer.Observe('parents', Parents());
        Observer.Expect('src before', 'n=5;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;5|10|E|1|2026-01-01');
        Observer.Expect('Insert(true)', 'ok');
        Observer.Expect('after Insert', '7/99/No/ZZ');
        Observer.Expect('log', 'n=1;OnInsert Child Count=7');
        Observer.Expect('Get', '0/0/No/');
        Observer.Expect('CalcFields', '1/1/Yes/E');
        Observer.Expect('src after', 'n=5;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;5|10|E|1|2026-01-01');
        Observer.Expect('parents', 'n=4;1|P1;2|P2;3|P3;10|P10');
        Observer.Verify();
    end;

    [Test]
    procedure SF_FlowFilter_TemporaryVariable_InsertThenRead()
    var
        Observer: Codeunit "Probe Observer";
        TempParent: Record "LT DI FW Parent" temporary;
    begin
        TempParent.Init();
        TempParent."No." := 1;
        TempParent."Date Filter" := 20260110D;
        TempParent.Insert();
        TempParent.Init();
        TempParent."No." := 2;
        TempParent."Date Filter" := 20260210D;
        TempParent.Insert();
        TempParent.FindFirst();
        Observer.Observe('FindFirst', Format(TempParent."No.") + '|' + Format(TempParent."Date Filter", 0, 9));
        TempParent.Get(2);
        Observer.Observe('Get(2)', Format(TempParent."No.") + '|' + Format(TempParent."Date Filter", 0, 9));
        Observer.Expect('FindFirst', '1|2026-01-10');
        Observer.Expect('Get(2)', '2|2026-02-10');
        Observer.Verify();
    end;
}
