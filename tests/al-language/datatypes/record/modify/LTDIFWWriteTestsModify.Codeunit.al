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

codeunit 56613 "LT DI FW Write Tests Modify"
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

    // ---- item 1: assignment to a FlowField on a row that has children, then Modify, Get and CalcFields ----
    [Test]
    procedure DI_AssignThenModify()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Other: Record "LT DI FW Parent";
        Result: Text;
    begin
        Seed();
        Observer.Observe('src before', Src());
        Parent.Get(1);
        Observer.Observe('after Get', Format(Parent."Child Count"));
        Parent."Child Count" := 7;
        Parent."Child Amount" := 99;
        Observer.Observe('read at once', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Commit();
        asserterror begin
            Parent.Modify();
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Modify()', Result);
        if Result = 'ok' then
            Parent.Modify();
        Observer.Observe('after Modify', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Other.Get(1);
        Observer.Observe('other var Get', Format(Other."Child Count") + '/' + Format(Other."Child Amount"));
        Parent.Get(1);
        Observer.Observe('same var Get', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Parent."Child Count" := 7;
        Parent.CalcFields("Child Count", "Child Amount");
        Observer.Observe('CalcFields', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Observer.Observe('src after', Src());
        Observer.Observe('parents', Parents());
        Observer.Observe('log', TakeLog());
        Observer.Expect('src before', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Expect('after Get', '0');
        Observer.Expect('read at once', '7/99');
        Observer.Expect('Modify()', 'ok');
        Observer.Expect('after Modify', '7/99');
        Observer.Expect('other var Get', '0/0');
        Observer.Expect('same var Get', '0/0');
        Observer.Expect('CalcFields', '3/60');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Expect('parents', 'n=3;1|P1;2|P2;3|P3');
        Observer.Expect('log', 'n=0');
        Observer.Verify();
    end;

    // item 4 (ModifyAll on a FlowField) does not compile: AL0779, must-not-compile cases 1370 and 1888.

    local procedure Snap(var Versions: Dictionary of [Integer, BigInteger]; var Stamps: Dictionary of [Integer, DateTime])
    var
        Parent: Record "LT DI FW Parent";
    begin
        Clear(Versions);
        Clear(Stamps);
        if Parent.FindSet() then
            repeat
                Versions.Add(Parent."No.", Parent.SystemRowVersion);
                Stamps.Add(Parent."No.", Parent.SystemModifiedAt);
            until Parent.Next() = 0;
    end;

    // For every parent row: no:rowversion changed (yes/no), SystemModifiedAt changed (yes/no).
    local procedure ChangedRows(Versions: Dictionary of [Integer, BigInteger]; Stamps: Dictionary of [Integer, DateTime]): Text
    var
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        if Parent.FindSet() then
            repeat
                Result += Format(Parent."No.") + ':rv ' + Format(Parent.SystemRowVersion <> Versions.Get(Parent."No.")) + ' at ' + Format(Parent.SystemModifiedAt <> Stamps.Get(Parent."No.")) + ';';
            until Parent.Next() = 0;
        exit(Result);
    end;

    // ---- item 5: Modify(true) when only a FlowField was changed: OnModify, xRec, SystemRowVersion, SystemModifiedAt ----
    [Test]
    procedure DI_ModifyOnlyFlowFieldChanged()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Versions: Dictionary of [Integer, BigInteger];
        Stamps: Dictionary of [Integer, DateTime];
    begin
        Seed();
        // a: Get, assign, Modify(true)
        Snap(Versions, Stamps);
        Sleep(30);
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent.Modify(true);
        Observer.Observe('a changed', ChangedRows(Versions, Stamps));
        Observer.Observe('a log', TakeLog());
        // b: Get, CalcFields, assign, Modify(true)
        Snap(Versions, Stamps);
        Sleep(30);
        Parent.Get(1);
        Parent.CalcFields("Child Count");
        Parent."Child Count" := 7;
        Parent.Modify(true);
        Observer.Observe('b changed', ChangedRows(Versions, Stamps));
        Observer.Observe('b log', TakeLog());
        // c: Get, nothing changed, Modify(true)
        Snap(Versions, Stamps);
        Sleep(30);
        Parent.Get(1);
        Parent.Modify(true);
        Observer.Observe('c changed', ChangedRows(Versions, Stamps));
        Observer.Observe('c log', TakeLog());
        // d: Get, assign, Modify(false)
        Snap(Versions, Stamps);
        Sleep(30);
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent.Modify(false);
        Observer.Observe('d changed', ChangedRows(Versions, Stamps));
        Observer.Observe('d log', TakeLog());
        Observer.Observe('src after', Src());
        Observer.Expect('a changed', '1:rv No at No;2:rv No at No;3:rv No at No;');
        Observer.Expect('a log', 'n=1;OnModify Rec.Child Count=7 xRec.Child Count=7 Rec.Name=P1 xRec.Name=P1');
        Observer.Expect('b changed', '1:rv No at No;2:rv No at No;3:rv No at No;');
        Observer.Expect('b log', 'n=1;OnModify Rec.Child Count=7 xRec.Child Count=7 Rec.Name=P1 xRec.Name=P1');
        Observer.Expect('c changed', '1:rv No at No;2:rv No at No;3:rv No at No;');
        Observer.Expect('c log', 'n=1;OnModify Rec.Child Count=0 xRec.Child Count=0 Rec.Name=P1 xRec.Name=P1');
        Observer.Expect('d changed', '1:rv No at No;2:rv No at No;3:rv No at No;');
        Observer.Expect('d log', 'n=0');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Verify();
    end;
}
