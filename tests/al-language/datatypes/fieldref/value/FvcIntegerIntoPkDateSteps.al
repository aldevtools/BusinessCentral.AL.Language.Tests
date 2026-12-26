// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 81840 "LT FKS Second Row" and 81841 "LT FKS Keys Row"; test codeunit 81840.
//   Table 81840 is also used by the tests Order_DateSecond and Write_ of datatypes/recordref/fieldindex/FieldIndexKeyOrder.al
// local object: the place of the Date among the fields and the keys of the tables are what the cells need.
// Probe (AL Runner issue 9264, the third review of AL Runner pull request 10784): do the steps before the write matter, when a typed Integer is written
//   through a FieldRef into a Date field of the primary key? Corpus pull requests 2220, 2259, 2273 and 2276 vary the record state, the route to the field,
//   a second write and an early FieldRef, and no cell of them answers differently. The review names five more orders of steps. Each has a cell here, with
//   the other side of it where that has no cell yet.
// Cells, <key> in brackets:
//   An Id written before RR.Init (Init keeps a field of the primary key). Table "LT FKS Keys Row", with each of its keys current:
//     IdBeforeInit_PrimaryKey (idinit1): RR.CurrentKeyIndex(1), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2)
//     IdBeforeInit_DateKey (idinit2): RR.CurrentKeyIndex(2), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2)
//     IdBeforeInit_OtherKey (idinit3): RR.CurrentKeyIndex(3), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2)
//   RR.FieldIndex. Table "LT FKS Second Row", where the Date is the second field:
//     FieldIndexOfDate (fixdate): FR := RR.FieldIndex(I) on a fresh RR.Open, I the index whose Number is 2, the Date; datatypes/recordref/fieldindex/FieldIndexKeyOrder.al has the order
//     FieldIndexOfOther (fixother): Other := RR.FieldIndex(5) on a fresh RR.Open, then FR := RR.Field(2)
//   When the FieldRef is taken, beside the read. The filter is RR.Field(3).SetRange(2):
//     RefAfterSetRange (refrange): FR := RR.Field(2) after the filter and before RR.FindFirst()
//     RefTakenAgain (refagain): Other := RR.Field(2) right after RR.Open; the filter, RR.FindFirst(), then FR := RR.Field(2)
//   A failed write to another field before the write:
//     FailedWriteToOther (failother): after RR.FindFirst() a failed write of 1 to the other Date, RR.Field(5), in a used TryFunction; then FR := RR.Field(2)
//   How the row came into the RecordRef:
//     RecordIdThenVariant (recidvar): Source.Get(Row.RecordId) on a RecordRef, V := Source, RR.GetTable(V); FR := RR.Field(2)
//     RecordThenVariant (recvar): Row.Get(20260216D) on a Record, V := Row, RR.GetTable(V); FR := RR.Field(2)
// Two writes per cell: 1 as Ok := TryAssign(FR, X), X := 1 (tests ..._1_TryFunction_Assign; _v1_tryfn_assign); 31 as asserterror FR.Value(X), X := 31
//   (tests ..._31_AssertError_Value; _v31_aserr_value). Readings: _try; |text and |code (ObserveError); _after (Format(FR.Value, 0, 9) after the write); _id
//   (the field Id after the write); _count (RR.Count() after the write). The rows are not committed, so BC rolls them back under asserterror and _count is 0.
// MEASURED, the same for every cell: the write fails and the field keeps its value:
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings. ...' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
// Not measured: the other ten writes of a cell (0; the other frame and form of 1 and 31); these steps in other key layouts; two of these steps in one test.
// BC versions: 27, 28, 29 by CI
table 81840 "LT FKS Second Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Flag; Boolean) { }
        field(2; D2; Date) { }
        field(3; Id; Integer) { }
        field(4; N; Integer) { }
        field(5; OtherDate; Date) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; }
    }
}

table 81841 "LT FKS Keys Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
        field(3; N; Integer) { }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = true; }
        key(ByDate; D2) { }
        key(ByN; N) { }
    }
}

codeunit 81840 "LT FKS Date Steps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty. The Commit keeps them empty when asserterror rolls back.
    local procedure Initialize()
    var
        SecondRow: Record "LT FKS Second Row";
        KeysRow: Record "LT FKS Keys Row";
    begin
        SecondRow.DeleteAll();
        KeysRow.DeleteAll();
        Commit();
        ClearLastError();
    end;

    local procedure InsertRows()
    begin
        InsertRow(1, 20260115D);
        InsertRow(2, 20260216D);
        InsertRow(3, 20260317D);
    end;

    local procedure InsertRow(Id: Integer; D2: Date)
    var
        Row: Record "LT FKS Second Row";
    begin
        Row.D2 := D2;
        Row.Id := Id;
        Row.OtherDate := 20260401D;
        Row.Insert();
    end;

    local procedure IndexOf(var RR: RecordRef; FieldNo: Integer) I: Integer
    begin
        for I := 1 to RR.FieldCount() do
            if RR.FieldIndex(I).Number() = FieldNo then
                exit;
        Error('field %1 has no index', FieldNo);
    end;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    // A write of the typed Integer 1 that must fail.
    local procedure FailFirst(var Other: FieldRef)
    var
        X: Integer;
    begin
        X := 1;
        if TryAssign(Other, X) then
            Error('the first write did not fail');
        ClearLastError();
    end;

    local procedure ObserveAfter(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; var FR: FieldRef; Cell: Text; IdField: Integer)
    begin
        Observer.ObserveError(Cell);
        Observer.Observe(Cell + '_after', Format(FR.Value, 0, 9));
        Observer.Observe(Cell + '_id', Format(RR.Field(IdField).Value, 0, 9));
        Observer.Observe(Cell + '_count', Format(RR.Count()));
    end;

    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer"; Cell: Text; Written: Text; After: Text; Id: Text; RowCount: Text)
    begin
#if BC28PLUS
        Observer.Expect(Cell + '|text', 'The format of the Date ''' + Written + ''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect(Cell + '|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect(Cell + '|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect(Cell + '|code', 'Conversion');
#endif
        Observer.Expect(Cell + '_after', After);
        Observer.Expect(Cell + '_id', Id);
        Observer.Expect(Cell + '_count', RowCount);
        Observer.Verify();
    end;

    // RR.CurrentKeyIndex(1), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure IdBeforeInit_PrimaryKey_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Keys Row");
        RR.CurrentKeyIndex(1);
        RR.Field(1).Value := 9;
        RR.Init();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('idinit1_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'idinit1_v1_tryfn_assign', 1);
        Observer.Expect('idinit1_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'idinit1_v1_tryfn_assign', '1', '', '9', '0');
    end;

    // RR.CurrentKeyIndex(1), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure IdBeforeInit_PrimaryKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Keys Row");
        RR.CurrentKeyIndex(1);
        RR.Field(1).Value := 9;
        RR.Init();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'idinit1_v31_aserr_value', 1);
        ExpectRefused(Observer, 'idinit1_v31_aserr_value', '31', '', '9', '0');
    end;

    // RR.CurrentKeyIndex(2), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure IdBeforeInit_DateKey_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Keys Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).Value := 9;
        RR.Init();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('idinit2_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'idinit2_v1_tryfn_assign', 1);
        Observer.Expect('idinit2_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'idinit2_v1_tryfn_assign', '1', '', '9', '0');
    end;

    // RR.CurrentKeyIndex(2), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure IdBeforeInit_DateKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Keys Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).Value := 9;
        RR.Init();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'idinit2_v31_aserr_value', 1);
        ExpectRefused(Observer, 'idinit2_v31_aserr_value', '31', '', '9', '0');
    end;

    // RR.CurrentKeyIndex(3), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure IdBeforeInit_OtherKey_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Keys Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).Value := 9;
        RR.Init();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('idinit3_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'idinit3_v1_tryfn_assign', 1);
        Observer.Expect('idinit3_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'idinit3_v1_tryfn_assign', '1', '', '9', '0');
    end;

    // RR.CurrentKeyIndex(3), RR.Field(1).Value := 9, then RR.Init(); FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure IdBeforeInit_OtherKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Keys Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).Value := 9;
        RR.Init();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'idinit3_v31_aserr_value', 1);
        ExpectRefused(Observer, 'idinit3_v31_aserr_value', '31', '', '9', '0');
    end;

    // FR := RR.FieldIndex(I) on a fresh RR.Open, I the index of the Date; X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure FieldIndexOfDate_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Second Row");
        FR := RR.FieldIndex(IndexOf(RR, 2));
        Ok := TryAssign(FR, X);
        Observer.Observe('fixdate_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'fixdate_v1_tryfn_assign', 3);
        Observer.Expect('fixdate_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'fixdate_v1_tryfn_assign', '1', '', '0', '0');
    end;

    // FR := RR.FieldIndex(I) on a fresh RR.Open, I the index of the Date; X := 31, then asserterror FR.Value(X).
    [Test]
    procedure FieldIndexOfDate_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Second Row");
        FR := RR.FieldIndex(IndexOf(RR, 2));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'fixdate_v31_aserr_value', 3);
        ExpectRefused(Observer, 'fixdate_v31_aserr_value', '31', '', '0', '0');
    end;

    // Other := RR.FieldIndex(5) on a fresh RR.Open, then FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure FieldIndexOfOther_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Second Row");
        Other := RR.FieldIndex(5);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('fixother_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'fixother_v1_tryfn_assign', 3);
        Observer.Expect('fixother_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'fixother_v1_tryfn_assign', '1', '', '0', '0');
    end;

    // Other := RR.FieldIndex(5) on a fresh RR.Open, then FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure FieldIndexOfOther_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Second Row");
        Other := RR.FieldIndex(5);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'fixother_v31_aserr_value', 3);
        ExpectRefused(Observer, 'fixother_v31_aserr_value', '31', '', '0', '0');
    end;

    // FR := RR.Field(2) after the filter and before RR.FindFirst(); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure RefAfterSetRange_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        RR.Field(3).SetRange(2);
        FR := RR.Field(2);
        RR.FindFirst();
        Ok := TryAssign(FR, X);
        Observer.Observe('refrange_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'refrange_v1_tryfn_assign', 3);
        Observer.Expect('refrange_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'refrange_v1_tryfn_assign', '1', '2026-02-16', '2', '1');
    end;

    // FR := RR.Field(2) after the filter and before RR.FindFirst(); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure RefAfterSetRange_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        RR.Field(3).SetRange(2);
        FR := RR.Field(2);
        RR.FindFirst();
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'refrange_v31_aserr_value', 3);
        ExpectRefused(Observer, 'refrange_v31_aserr_value', '31', '2026-02-16', '2', '0');
    end;

    // Other := RR.Field(2) right after RR.Open; the filter, RR.FindFirst(), then FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure RefTakenAgain_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        Other := RR.Field(2);
        RR.Field(3).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('refagain_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'refagain_v1_tryfn_assign', 3);
        Observer.Expect('refagain_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'refagain_v1_tryfn_assign', '1', '2026-02-16', '2', '1');
    end;

    // Other := RR.Field(2) right after RR.Open; the filter, RR.FindFirst(), then FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure RefTakenAgain_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        Other := RR.Field(2);
        RR.Field(3).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'refagain_v31_aserr_value', 3);
        ExpectRefused(Observer, 'refagain_v31_aserr_value', '31', '2026-02-16', '2', '0');
    end;

    // after RR.FindFirst() a failed write of 1 to the other Date, RR.Field(5), in a used TryFunction; then FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure FailedWriteToOther_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        RR.Field(3).SetRange(2);
        RR.FindFirst();
        Other := RR.Field(5);
        FailFirst(Other);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('failother_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'failother_v1_tryfn_assign', 3);
        Observer.Expect('failother_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'failother_v1_tryfn_assign', '1', '2026-02-16', '2', '1');
    end;

    // after RR.FindFirst() a failed write of 1 to the other Date, RR.Field(5), in a used TryFunction; then FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure FailedWriteToOther_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        RR.Field(3).SetRange(2);
        RR.FindFirst();
        Other := RR.Field(5);
        FailFirst(Other);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'failother_v31_aserr_value', 3);
        ExpectRefused(Observer, 'failother_v31_aserr_value', '31', '2026-02-16', '2', '0');
    end;

    // Source.Get(Row.RecordId) on a RecordRef, V := Source, RR.GetTable(V); FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure RecordIdThenVariant_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKS Second Row";
        RR: RecordRef;
        Source: RecordRef;
        FR: FieldRef;
        V: Variant;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        Row.Get(20260216D);
        Source.Open(Database::"LT FKS Second Row");
        Source.Get(Row.RecordId());
        V := Source;
        RR.GetTable(V);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('recidvar_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'recidvar_v1_tryfn_assign', 3);
        Observer.Expect('recidvar_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'recidvar_v1_tryfn_assign', '1', '2026-02-16', '2', '3');
    end;

    // Source.Get(Row.RecordId) on a RecordRef, V := Source, RR.GetTable(V); FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure RecordIdThenVariant_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKS Second Row";
        RR: RecordRef;
        Source: RecordRef;
        FR: FieldRef;
        V: Variant;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        Row.Get(20260216D);
        Source.Open(Database::"LT FKS Second Row");
        Source.Get(Row.RecordId());
        V := Source;
        RR.GetTable(V);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'recidvar_v31_aserr_value', 3);
        ExpectRefused(Observer, 'recidvar_v31_aserr_value', '31', '2026-02-16', '2', '0');
    end;

    // Row.Get(20260216D) on a Record, V := Row, RR.GetTable(V); FR := RR.Field(2); X := 1, then Ok := TryAssign(FR, X).
    [Test]
    procedure RecordThenVariant_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKS Second Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        Row.Get(20260216D);
        V := Row;
        RR.GetTable(V);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('recvar_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'recvar_v1_tryfn_assign', 3);
        Observer.Expect('recvar_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'recvar_v1_tryfn_assign', '1', '2026-02-16', '2', '3');
    end;

    // Row.Get(20260216D) on a Record, V := Row, RR.GetTable(V); FR := RR.Field(2); X := 31, then asserterror FR.Value(X).
    [Test]
    procedure RecordThenVariant_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKS Second Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        Row.Get(20260216D);
        V := Row;
        RR.GetTable(V);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'recvar_v31_aserr_value', 3);
        ExpectRefused(Observer, 'recvar_v31_aserr_value', '31', '2026-02-16', '2', '0');
    end;
}
