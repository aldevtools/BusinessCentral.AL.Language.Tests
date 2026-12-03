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

codeunit 86264 "LT DI FW Write Tests"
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

    local procedure StoredCount(No: Integer): Text
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Get(No);
        exit(Format(Parent."Child Count"));
    end;

    local procedure CalcCount(No: Integer): Text
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Get(No);
        Parent.CalcFields("Child Count");
        exit(Format(Parent."Child Count"));
    end;

    // ---- item 6: RecordRef / FieldRef on a FlowField: Class, Value :=, Validate, RecRef.Modify ----
    [Test]
    procedure DI_FieldRefWrite()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        RecRef: RecordRef;
        FRef: FieldRef;
        Result: Text;
    begin
        Seed();
        Parent.Get(1);
        RecRef.GetTable(Parent);
        FRef := RecRef.Field(3);
        Observer.Observe('class', Format(FRef.Class()) + '/' + Format(RecRef.Field(4).Class()) + '/' + Format(RecRef.Field(7).Class()));
        Observer.Observe('value before', Format(FRef.Value()));
        Commit();
        asserterror begin
            FRef.Value := 7;
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Value :=', Result);
        if Result = 'ok' then
            FRef.Value := 7;
        Observer.Observe('value after', Format(FRef.Value()) + '/' + Format(RecRef.Field(3).Value()));
        Commit();
        asserterror begin
            RecRef.Modify();
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('RecRef.Modify', Result);
        if Result = 'ok' then
            RecRef.Modify();
        Observer.Observe('value after modify', Format(RecRef.Field(3).Value()));
        Observer.Observe('stored', StoredCount(1) + ' calc ' + CalcCount(1));
        Commit();
        asserterror begin
            FRef.Validate(8);
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Validate(8)', Result);
        Observer.Observe('log in asserterror', TakeLog());
        if Result = 'ok' then
            FRef.Validate(8);
        Observer.Observe('value after validate', Format(FRef.Value()));
        Observer.Observe('log', TakeLog());
        FRef.CalcField();
        Observer.Observe('CalcField', Format(FRef.Value()));
        Observer.Observe('src after', Src());
        Observer.Expect('class', 'FlowField/FlowField/FlowFilter');
        Observer.Expect('value before', '0');
        Observer.Expect('Value :=', 'ok');
        Observer.Expect('value after', '7/7');
        Observer.Expect('RecRef.Modify', 'ok');
        Observer.Expect('value after modify', '7');
        Observer.Expect('stored', '0 calc 3');
        Observer.Expect('Validate(8)', 'error:The type of the Child Count FlowField in the LT DI FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('log in asserterror', 'n=0');
        Observer.Expect('value after validate', '7');
        Observer.Expect('log', 'n=0');
        Observer.Expect('CalcField', '3');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Verify();
    end;

    // ---- item 9: a temporary record: assignment, Modify, Get, CalcFields ----
    [Test]
    procedure DI_TemporaryRecord()
    var
        Observer: Codeunit "Probe Observer";
        TempParent: Record "LT DI FW Parent" temporary;
    begin
        Seed();
        TempParent.Init();
        TempParent."No." := 1;
        TempParent."Child Count" := 5;
        TempParent.Insert();
        TempParent.Get(1);
        Observer.Observe('insert then Get', Format(TempParent."Child Count"));
        TempParent."Child Count" := 7;
        TempParent.Modify();
        Observer.Observe('after Modify', Format(TempParent."Child Count"));
        Clear(TempParent."Child Count");
        TempParent.Get(1);
        Observer.Observe('after Get', Format(TempParent."Child Count"));
        TempParent.FindFirst();
        Observer.Observe('after FindFirst', Format(TempParent."Child Count"));
        TempParent.CalcFields("Child Count");
        Observer.Observe('CalcFields', Format(TempParent."Child Count"));
        TempParent.Get(1);
        Observer.Observe('Get after CalcFields', Format(TempParent."Child Count"));
        TempParent.Init();
        TempParent."No." := 2;
        TempParent."Child Count" := 4;
        TempParent.Insert();
        TempParent.CalcFields("Child Count");
        Observer.Observe('row 2 CalcFields', Format(TempParent."Child Count"));
        Observer.Observe('log', TakeLog());
        Observer.Observe('src after', Src());
        Observer.Observe('parents', Parents());
        Observer.Expect('insert then Get', '0');
        Observer.Expect('after Modify', '7');
        Observer.Expect('after Get', '7');
        Observer.Expect('after FindFirst', '7');
        Observer.Expect('CalcFields', '3');
        Observer.Expect('Get after CalcFields', '7');
        Observer.Expect('row 2 CalcFields', '0');
        Observer.Expect('log', 'n=0');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Expect('parents', 'n=3;1|P1;2|P2;3|P3');
        Observer.Verify();
    end;

    // ---- item 10: Exist (Boolean) and Lookup (Text) FlowFields with an assigned value ----
    [Test]
    procedure DI_ExistAndLookupAssigned()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        Seed();
        Parent.Get(1);
        Observer.Observe('Get', Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Parent."Has Children" := false;
        Parent."First Child Code" := 'ZZ';
        Observer.Observe('read at once', Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Parent.Get(2);
        Parent."Has Children" := true;
        Parent."First Child Code" := 'YY';
        Observer.Observe('row 2 assigned', Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Commit();
        asserterror begin
            Parent.Modify();
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Modify()', Result);
        if Result = 'ok' then
            Parent.Modify();
        Observer.Observe('after Modify', Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Parent.Get(2);
        Observer.Observe('after Get', Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Parent."Has Children" := true;
        Parent."First Child Code" := 'YY';
        Parent.CalcFields("Has Children", "First Child Code");
        Observer.Observe('CalcFields', Format(Parent."Has Children") + '/' + Parent."First Child Code");
        Commit();
        asserterror begin
            Parent.Validate("Has Children", true);
            Error(NoErrorTok);
        end;
        Observer.Observe('Validate exist', Outcome());
        Commit();
        asserterror begin
            Parent.Validate("First Child Code", 'QQ');
            Error(NoErrorTok);
        end;
        Observer.Observe('Validate lookup', Outcome());
        Observer.Observe('src after', Src());
        Observer.Expect('Get', 'No/');
        Observer.Expect('read at once', 'No/ZZ');
        Observer.Expect('row 2 assigned', 'Yes/YY');
        Observer.Expect('Modify()', 'ok');
        Observer.Expect('after Modify', 'Yes/YY');
        Observer.Expect('after Get', 'No/');
        Observer.Expect('CalcFields', 'No/');
        Observer.Expect('Validate exist', 'error:The type of the Has Children FlowField in the LT DI FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('Validate lookup', 'error:The type of the First Child Code FlowField in the LT DI FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Verify();
    end;

    // ---- item 11: assignment to a FlowFilter field, then Modify, Get and CalcFields ----
    [Test]
    procedure DI_FlowFilterAssigned()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        Seed();
        Parent.Get(1);
        Parent.CalcFields("Child Amount");
        Observer.Observe('no filter', Format(Parent."Child Amount"));
        Parent."Date Filter" := 20260110D;
        Observer.Observe('read at once', Format(Parent."Date Filter", 0, 9) + ' getfilter=' + Parent.GetFilter("Date Filter"));
        Parent.CalcFields("Child Amount");
        Observer.Observe('CalcFields with assigned', Format(Parent."Child Amount"));
        Commit();
        asserterror begin
            Parent.Modify();
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Modify()', Result);
        if Result = 'ok' then
            Parent.Modify();
        Observer.Observe('after Modify', Format(Parent."Date Filter", 0, 9));
        Parent.Get(1);
        Observer.Observe('after Get', Format(Parent."Date Filter", 0, 9));
        Parent.CalcFields("Child Amount");
        Observer.Observe('CalcFields after Get', Format(Parent."Child Amount"));
        Parent.SetRange("Date Filter", 20260110D);
        Parent.CalcFields("Child Amount");
        Observer.Observe('CalcFields with SetRange', Format(Parent."Child Amount") + ' field=' + Format(Parent."Date Filter", 0, 9));
        Observer.Observe('src after', Src());
        Observer.Observe('parents', Parents());
        Observer.Expect('no filter', '60');
        Observer.Expect('read at once', '2026-01-10 getfilter=');
        Observer.Expect('CalcFields with assigned', '60');
        Observer.Expect('Modify()', 'ok');
        Observer.Expect('after Modify', '2026-01-10');
        Observer.Expect('after Get', '');
        Observer.Expect('CalcFields after Get', '60');
        Observer.Expect('CalcFields with SetRange', '10 field=');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Expect('parents', 'n=3;1|P1;2|P2;3|P3');
        Observer.Verify();
    end;
}
