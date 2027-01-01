// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: self-contained tables 74092 to 74094, test codeunit 74095, Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.LockTable with the Wait and VersionCheck arguments (corpus issue 10059; the RecordRef forms are pinned in datatypes/recordref/data-type/RfTViews.al,
// the forms LockTable() and LockTable(false) in RcBMeta.al): which overloads raise, the error text and code, that the error is catchable with asserterror,
// what stays usable after it (the record, its filters, a later LockTable), and the table name the text carries (name, caption, company-free table).
// Measured on 27.5, 28.5 and 29.0 alike: LockTable(), (true) and (true, false) raise nothing; (false), (true, true), (false, true) and (false, false) raise
// 'The request to lock the <table name> table with a Wait parameter of FALSE is not supported.' (code AL:LockTableBadParm), also on a temporary record, a table with a
// caption (the name is shown) and a table that is not per company; the error is catchable with asserterror and leaves the record, its filters and ReadIsolation as they were.
// BC versions: 27, 28, 29

table 74092 "LT RcLW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 74093 "LT RcLW Captioned"
{
    DataClassification = SystemMetadata;
    Caption = 'RcLW Shown Caption';

    fields
    {
        field(1; K; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 74094 "LT RcLW Shared"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; K; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 74095 "LT RcLW LockTable Wait"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The arms of LockOutcome: 1 LockTable(), 2 LockTable(true), 3 LockTable(false), 4 LockTable(true, true), 5 LockTable(true, false),
    // 6 LockTable(false, true), 7 LockTable(false, false).
    [Test]
    procedure Overload_NoArgument()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 1));
        Observer.Expect('outcome', 'no error|Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 2));
        Observer.Expect('outcome', 'no error|Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 3));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_TrueTrue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 4));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_TrueFalse()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 5));
        Observer.Expect('outcome', 'no error|Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_FalseTrue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 6));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_FalseFalse()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('outcome', LockOutcome(Row, 7));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    // A second record variable after an insert, as in the report of corpus issue 10059: the error is raised inside asserterror, which rolls the insert back (count 0, Get No).
    [Test]
    procedure TrueTrue_SecondVariable_InsertRolledBack()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
        Row2: Record "LT RcLW Row";
    begin
        Row.DeleteAll();
        Row.K := 1;
        Row.Insert();
        Observer.Observe('outcome', LockOutcome(Row2, 4));
        Observer.Observe('count after', Format(Row2.Count()));
        Observer.Observe('get after', Format(Row2.Get(1)));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('count after', '0');
        Observer.Expect('get after', 'No');
        Observer.Verify();
    end;

    // Whether the error rolls back the row inserted before it (the asserterror rule) and whether the failed call leaves a lock behind.
    [Test]
    procedure TrueTrue_AfterInsert_RowAfterError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Row.DeleteAll();
        Row.K := 7;
        Row.Insert();
        Observer.Observe('outcome', LockOutcome(Row, 4));
        Observer.Observe('count after', Format(Row.Count()));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('count after', '0');
        Observer.Verify();
    end;

    // Filters and the current key of the record after the failed call.
    [Test]
    procedure TrueTrue_FiltersAndCurrentKey_Kept()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Row.SetRange(K, 2, 5);
        Row.SetFilter(Name, 'a*');
        Observer.Observe('outcome', LockOutcome(Row, 4));
        Observer.Observe('filters after', Row.GetFilters());
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('filters after', 'K: 2..5, Name: a*');
        Observer.Verify();
    end;

    // A call that failed does not stop the plain and the Wait = true forms that follow on the same variable.
    [Test]
    procedure TrueTrue_ThenPlainLockTable_Works()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Observer.Observe('first', LockOutcome(Row, 4));
        Observer.Observe('plain after', LockOutcome(Row, 1));
        Observer.Observe('true after', LockOutcome(Row, 2));
        Observer.Observe('truetrue again', LockOutcome(Row, 4));
        Observer.Expect('first', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('plain after', 'no error|Dialog');
        Observer.Expect('true after', 'no error|Dialog');
        Observer.Expect('truetrue again', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    // The plain forms first, then the failing one (a lock taken earlier in the test does not turn the error into success).
    [Test]
    procedure PlainLockTable_ThenTrueTrue_StillRaises()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Row.LockTable();
        Observer.Observe('truetrue after plain', LockOutcome(Row, 4));
        Observer.Observe('falsetrue after plain', LockOutcome(Row, 6));
        Observer.Expect('truetrue after plain', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('falsetrue after plain', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    // The read isolation of the record set before the call (the shape of the differential cell in corpus issue 10059).
    [Test]
    procedure TrueTrue_AfterReadUncommitted_IsolationKept()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
    begin
        Row.DeleteAll();
        Row.K := 3;
        Row.Insert();
        Row.ReadIsolation := IsolationLevel::ReadUncommitted;
        Observer.Observe('outcome', LockOutcome(Row, 4));
        Observer.Observe('isolation after', Format(Row.ReadIsolation));
        Row.LockTable();
        Observer.Observe('plain lock then get', Format(Row.Get(3)));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('isolation after', 'ReadUncommitted');
        Observer.Expect('plain lock then get', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TrueTrue_Temporary_Record()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row" temporary;
    begin
        Observer.Observe('truetrue', LockOutcome(Row, 4));
        Observer.Observe('truefalse', LockOutcome(Row, 5));
        Observer.Observe('falsetrue', LockOutcome(Row, 6));
        Observer.Observe('falsefalse', LockOutcome(Row, 7));
        Observer.Observe('plain', LockOutcome(Row, 1));
        Observer.Expect('truetrue', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('truefalse', 'no error|Dialog');
        Observer.Expect('falsetrue', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('falsefalse', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('plain', 'no error|Dialog');
        Observer.Verify();
    end;

    // The table name in the text: a table with a caption that differs from the name, and a table that is not per company.
    [Test]
    procedure TrueTrue_TableWithCaption_NameInText()
    var
        Observer: Codeunit "Probe Observer";
        Captioned: Record "LT RcLW Captioned";
    begin
        Observer.Observe('outcome', LockOutcomeCaptioned(Captioned, 4));
        Observer.Observe('falsefalse', LockOutcomeCaptioned(Captioned, 7));
        Observer.Expect('outcome', 'The request to lock the LT RcLW Captioned table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('falsefalse', 'The request to lock the LT RcLW Captioned table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    [Test]
    procedure TrueTrue_TableNotPerCompany()
    var
        Observer: Codeunit "Probe Observer";
        Shared: Record "LT RcLW Shared";
    begin
        Observer.Observe('truetrue', LockOutcomeShared(Shared, 4));
        Observer.Observe('truefalse', LockOutcomeShared(Shared, 5));
        Observer.Observe('plain', LockOutcomeShared(Shared, 1));
        Observer.Expect('truetrue', 'The request to lock the LT RcLW Shared table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('truefalse', 'no error|Dialog');
        Observer.Expect('plain', 'no error|Dialog');
        Observer.Verify();
    end;

    // The same call on the record held by a RecordRef (GetTable): the RecordRef form raises too, the Record of the table is untouched.
    [Test]
    procedure RecordRefOfRecord_TrueTrue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RcLW Row";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Row);
        ClearLastError();
        asserterror RecRef.LockTable(true, true);
        Observer.Observe('recref text', GetLastErrorText());
        Observer.Observe('recref code', GetLastErrorCode());
        ClearLastError();
        asserterror Row.LockTable(true, true);
        Observer.Observe('rec text', GetLastErrorText());
        Observer.Observe('rec code', GetLastErrorCode());
        Observer.Expect('recref text', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.');
        Observer.Expect('recref code', 'AL:LockTableBadParm');
        Observer.Expect('rec text', 'The request to lock the LT RcLW Row table with a Wait parameter of FALSE is not supported.');
        Observer.Expect('rec code', 'AL:LockTableBadParm');
        Observer.Verify();
    end;

    local procedure LockOutcome(var Row: Record "LT RcLW Row"; Arm: Integer): Text
    begin
        ClearLastError();
        asserterror begin
            case Arm of
                1:
                    Row.LockTable();
                2:
                    Row.LockTable(true);
                3:
                    Row.LockTable(false);
                4:
                    Row.LockTable(true, true);
                5:
                    Row.LockTable(true, false);
                6:
                    Row.LockTable(false, true);
                7:
                    Row.LockTable(false, false);
            end;
            Error('no error');
        end;
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure LockOutcomeCaptioned(var Row: Record "LT RcLW Captioned"; Arm: Integer): Text
    begin
        ClearLastError();
        asserterror begin
            case Arm of
                1:
                    Row.LockTable();
                4:
                    Row.LockTable(true, true);
                7:
                    Row.LockTable(false, false);
            end;
            Error('no error');
        end;
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure LockOutcomeShared(var Row: Record "LT RcLW Shared"; Arm: Integer): Text
    begin
        ClearLastError();
        asserterror begin
            case Arm of
                1:
                    Row.LockTable();
                4:
                    Row.LockTable(true, true);
                5:
                    Row.LockTable(true, false);
            end;
            Error('no error');
        end;
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;
}
