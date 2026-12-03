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

codeunit 56612 "LT DI FW Write Tests Validate"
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

    // ---- item 3: Validate on a FlowField (Count with an OnValidate trigger, Sum without one) ----
    [Test]
    procedure DI_ValidateFlowField()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        Seed();
        Parent.Get(1);
        Commit();
        asserterror begin
            Parent.Validate("Child Count", 7);
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Validate count', Result);
        Observer.Observe('log in asserterror', TakeLog());
        Parent.Get(1);
        if Result = 'ok' then
            Parent.Validate("Child Count", 7);
        Observer.Observe('count after', Format(Parent."Child Count"));
        Observer.Observe('log', TakeLog());
        Commit();
        asserterror begin
            Parent.Validate("Child Amount", 99);
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Validate amount', Result);
        if Result = 'ok' then
            Parent.Validate("Child Amount", 99);
        Observer.Observe('amount after', Format(Parent."Child Amount"));
        Commit();
        asserterror begin
            Parent.Modify(true);
            Error(NoErrorTok);
        end;
        Result := Outcome();
        Observer.Observe('Modify(true)', Result);
        if Result = 'ok' then
            Parent.Modify(true);
        Observer.Observe('log after modify', TakeLog());
        Observer.Observe('stored', StoredCount(1) + ' calc ' + CalcCount(1));
        Observer.Observe('src after', Src());
        Observer.Expect('Validate count', 'error:The type of the Child Count FlowField in the LT DI FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('log in asserterror', 'n=0');
        Observer.Expect('count after', '0');
        Observer.Expect('log', 'n=0');
        Observer.Expect('Validate amount', 'ok');
        Observer.Expect('amount after', '99');
        Observer.Expect('Modify(true)', 'ok');
        Observer.Expect('log after modify', 'n=1;OnModify Rec.Child Count=0 xRec.Child Count=0 Rec.Name=P1 xRec.Name=P1');
        Observer.Expect('stored', '0 calc 4');
        Observer.Expect('src after', 'n=5;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;5|1||39|');
        Observer.Verify();
    end;

    // ---- item 3 (continued): Validate on a Sum FlowField writes a row into the CalcFormula source table ----
    [Test]
    procedure DI_ValidateSumFlowFieldSourceRow()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
    begin
        Seed();
        AddChild(100, 3, 'X', 1, 20260115D);
        // parent 2 has no rows; a Date Filter value is set
        Parent.Get(2);
        Parent.SetRange("Date Filter", 20260401D);
        Parent.Validate("Child Amount", 7);
        Observer.Observe('p2 value', Format(Parent."Child Amount"));
        Observer.Observe('p2 src', Src());
        Parent.CalcFields("Child Amount");
        Observer.Observe('p2 CalcFields', Format(Parent."Child Amount"));
        // parent 1: an assigned value in memory, then Validate
        Parent.Reset();
        Parent.Get(1);
        Parent."Child Amount" := 1000;
        Parent.Validate("Child Amount", 70);
        Observer.Observe('p1 value', Format(Parent."Child Amount"));
        Observer.Observe('p1 src', Src());
        // parent 1: the value it already has
        Parent.Get(1);
        Parent.CalcFields("Child Amount");
        Parent.Validate("Child Amount", 70);
        Observer.Observe('p1 same src', Src());
        // parent 3: a Date Filter range
        Parent.Get(3);
        Parent.SetRange("Date Filter", 20260101D, 20260131D);
        Parent.Validate("Child Amount", 2);
        Observer.Observe('p3 range src', Src());
        Observer.Observe('log', TakeLog());
        Observer.Observe('parents', Parents());
        Observer.Expect('p2 value', '7');
        Observer.Expect('p2 src', 'n=6;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;100|3|X|1|2026-01-15;101|2||7|2026-04-01');
        Observer.Expect('p2 CalcFields', '7');
        Observer.Expect('p1 value', '70');
        Observer.Expect('p1 src', 'n=7;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;100|3|X|1|2026-01-15;101|2||7|2026-04-01;102|1||10|');
        Observer.Expect('p1 same src', 'n=7;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;100|3|X|1|2026-01-15;101|2||7|2026-04-01;102|1||10|');
        Observer.Expect('p3 range src', 'n=8;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;100|3|X|1|2026-01-15;101|2||7|2026-04-01;102|1||10|;103|3||-4|2026-01-01');
        Observer.Expect('log', 'n=0');
        Observer.Expect('parents', 'n=3;1|P1;2|P2;3|P3');
        Observer.Verify();
    end;

    // ---- writer QB, #665 question 14: the one-argument Validate(Field) on FlowFields that have an OnValidate trigger (table 86380) ----
    local procedure QbValidate(var QbParent: Record "LT QB FW Parent"; Which: Text)
    begin
        case Which of
            'count':
                QbParent.Validate("Child Count");
            'amount':
                QbParent.Validate("Child Amount");
            'exist':
                QbParent.Validate("Has Children");
            'lookup':
                QbParent.Validate("First Child Code");
        end;
    end;

    local procedure QbTry(var QbParent: Record "LT QB FW Parent"; Which: Text): Text
    var
        Result: Text;
    begin
        Commit();
        asserterror begin
            QbValidate(QbParent, Which);
            Error(NoErrorTok);
        end;
        Result := Outcome();
        if Result = 'ok' then
            QbValidate(QbParent, Which);
        exit(Result);
    end;

    [Test]
    procedure QB_ValidateOneArgFlowFieldWithOnValidate()
    var
        Observer: Codeunit "Probe Observer";
        QbParent: Record "LT QB FW Parent";
    begin
        Seed();
        QbParent.DeleteAll(false);
        QbParent.Init();
        QbParent."No." := 1;
        QbParent.Insert(false);
        TakeLog();
        // no CalcFields: the FlowFields hold their initial values in the variable
        QbParent.Get(1);
        Observer.Observe('count', QbTry(QbParent, 'count'));
        Observer.Observe('count value', Format(QbParent."Child Count"));
        Observer.Observe('count log', TakeLog());
        Observer.Observe('amount', QbTry(QbParent, 'amount'));
        Observer.Observe('amount value', Format(QbParent."Child Amount"));
        Observer.Observe('amount log', TakeLog());
        Observer.Observe('amount src', Src());
        Observer.Observe('exist', QbTry(QbParent, 'exist'));
        Observer.Observe('exist log', TakeLog());
        Observer.Observe('lookup', QbTry(QbParent, 'lookup'));
        Observer.Observe('lookup log', TakeLog());
        // after CalcFields: the Sum FlowField holds the current sum
        Seed();
        QbParent.Get(1);
        QbParent.CalcFields("Child Amount", "Child Count");
        Observer.Observe('calc amount before', Format(QbParent."Child Amount"));
        Observer.Observe('calc amount', QbTry(QbParent, 'amount'));
        Observer.Observe('calc amount value', Format(QbParent."Child Amount"));
        Observer.Observe('calc amount log', TakeLog());
        Observer.Observe('calc amount src', Src());
        Observer.Observe('calc count', QbTry(QbParent, 'count'));
        Observer.Observe('calc count log', TakeLog());
        // an assigned value in the Sum FlowField, then the one-argument Validate
        Seed();
        QbParent.Get(1);
        QbParent."Child Amount" := 100;
        Observer.Observe('assigned amount', QbTry(QbParent, 'amount'));
        Observer.Observe('assigned amount value', Format(QbParent."Child Amount"));
        Observer.Observe('assigned amount log', TakeLog());
        Observer.Observe('assigned amount src', Src());
        Observer.Expect('count', 'error:The type of the Child Count FlowField in the LT QB FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('count value', '0');
        Observer.Expect('count log', 'n=0');
        Observer.Expect('amount', 'ok');
        Observer.Expect('amount value', '0');
        Observer.Expect('amount log', 'n=1;OnValidate Child Amount Rec=0 xRec=0');
        Observer.Expect('amount src', 'n=5;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;5|1||-60|');
        Observer.Expect('exist', 'error:The type of the Has Children FlowField in the LT QB FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('exist log', 'n=0');
        Observer.Expect('lookup', 'error:The type of the First Child Code FlowField in the LT QB FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('lookup log', 'n=0');
        Observer.Expect('calc amount before', '60');
        Observer.Expect('calc amount', 'ok');
        Observer.Expect('calc amount value', '60');
        Observer.Expect('calc amount log', 'n=1;OnValidate Child Amount Rec=60 xRec=60');
        Observer.Expect('calc amount src', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Expect('calc count', 'error:The type of the Child Count FlowField in the LT QB FW Parent table must be Decimal.|FlowFieldValidation');
        Observer.Expect('calc count log', 'n=0');
        Observer.Expect('assigned amount', 'ok');
        Observer.Expect('assigned amount value', '100');
        Observer.Expect('assigned amount log', 'n=1;OnValidate Child Amount Rec=100 xRec=100');
        Observer.Expect('assigned amount src', 'n=5;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15;5|1||40|');
        Observer.Verify();
    end;
}
