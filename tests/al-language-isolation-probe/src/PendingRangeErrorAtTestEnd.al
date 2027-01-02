// What the test runner does with a test that ends while the range error of an Insert is pending (AL Runner issue 9414).
// A record holds a Decimal past the range of its field, +-999,999,999,999,999.99, because CalcSums put it there. Its Insert as a
// statement returns, and the error comes at the next statement that reads the table from the database, or at a Commit
// (tests/al-language/datatypes/decimal/data-type/DecimalStoredRangeShapes.al). Here no statement follows: the test ends.
// The first test fails for that reason, and no AL statement can catch it. Its failure message is the measurement:
//   The value of Decimal parameter  is outside of the permitted range. The current value is: 1,999,999,999,999,999.98. The
//   permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.
// The second test reads what the first one left. The AutoRollback form, which passes, is in the main corpus:
// "DEC StoredShape Tests"/Insert_LastStatementOfAnAutoRollbackTest_PastRange.
// Measured on a local BC 28.5 (Linux) under Microsoft's "Test Runner - Isol. Codeunit"; runner 61300 (Function) by CI.
namespace ALLanguage.IsolationProbe;

table 57926 "DEC Isol Pending Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 57926 "DEC Isol Pending Range"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    // CLAIM: a test with the default TransactionModel that ends while the range error of its last Insert is pending fails with that error.
    procedure A_EndsWithPendingRangeError_FailsOnPurpose()
    var
        Row: Record "DEC Isol Pending Row";
        I: Integer;
    begin
        for I := 1 to 2 do begin
            Row.Id := I;
            Row.Amount := 999999999999999.99;
            Row.Insert();
        end;
        Row.CalcSums(Amount);
        Row.Id := 3;
        Row.Insert();
    end;

    [Test]
    // CLAIM: the failed test is rolled back: the next test finds none of its rows.
    procedure B_RowsOfTheFailedTestAreGone()
    var
        Row: Record "DEC Isol Pending Row";
    begin
        if Row.Count() <> 0 then
            Error('%1 rows of the failed test are left', Row.Count());
    end;
}
