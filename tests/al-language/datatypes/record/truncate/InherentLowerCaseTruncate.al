// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-truncate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al; "LT IM Cell Helper",
//   the tables "LT IM Low D Row" and "LT IM Up D Row" and the sets "LT IM None", "LT IM Ind D", "LT IM Dir D" (InherentLowerCaseMatrix*.al);
//   Permissions Mock (131006) from the dependency.
// Probe (al-runner issue 8066, pull request 11117): Truncate through a Record and a RecordRef under five permission levels (none; indirect
//   and direct Delete from a permission set; InherentPermissions d and D), as a statement, in a TryFunction whose result is used and in one
//   whose result is not used.
// Cell id: record kind.rows.permission.wrapper.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93377 "LT IX Truncate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: Truncate through a Record, an empty table.
    [Test]
    procedure RecordEmptyTable()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('rec.empty.none.plain', false, Database::"LT Y19 Row", 0, 0, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('rec.empty.none.tryused', false, Database::"LT Y19 Row", 0, 0, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.empty.none.tryunused', false, Database::"LT Y19 Row", 0, 0, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Run('rec.empty.setind.plain', false, Database::"LT Y19 Row", 0, 0, 'LT IM Ind D', 'plain', 'ok:', 'Dialog');
        Run('rec.empty.setind.tryused', false, Database::"LT Y19 Row", 0, 0, 'LT IM Ind D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.empty.setind.tryunused', false, Database::"LT Y19 Row", 0, 0, 'LT IM Ind D', 'tryunused', 'ok:', 'Dialog');
        Run('rec.empty.setdir.plain', false, Database::"LT Y19 Row", 0, 0, 'LT IM Dir D', 'plain', 'ok:', 'Dialog');
        Run('rec.empty.setdir.tryused', false, Database::"LT Y19 Row", 0, 0, 'LT IM Dir D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.empty.setdir.tryunused', false, Database::"LT Y19 Row", 0, 0, 'LT IM Dir D', 'tryunused', 'ok:', 'Dialog');
        Run('rec.empty.inhind.plain', false, Database::"LT IM Low D Row", 0, 0, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('rec.empty.inhind.tryused', false, Database::"LT IM Low D Row", 0, 0, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.empty.inhind.tryunused', false, Database::"LT IM Low D Row", 0, 0, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Run('rec.empty.inhdir.plain', false, Database::"LT IM Up D Row", 0, 0, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('rec.empty.inhdir.tryused', false, Database::"LT IM Up D Row", 0, 0, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.empty.inhdir.tryunused', false, Database::"LT IM Up D Row", 0, 0, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: Truncate through a Record, filters that select a row.
    [Test]
    procedure RecordRowsSelected()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('rec.some.none.plain', false, Database::"LT Y19 Row", 3, 1, 'LT IM None', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.some.none.tryused', false, Database::"LT Y19 Row", 3, 1, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.some.none.tryunused', false, Database::"LT Y19 Row", 3, 1, 'LT IM None', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.some.setind.plain', false, Database::"LT Y19 Row", 3, 1, 'LT IM Ind D', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.some.setind.tryused', false, Database::"LT Y19 Row", 3, 1, 'LT IM Ind D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.some.setind.tryunused', false, Database::"LT Y19 Row", 3, 1, 'LT IM Ind D', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.some.setdir.plain', false, Database::"LT Y19 Row", 3, 1, 'LT IM Dir D', 'plain', 'ok:', 'Dialog');
        Run('rec.some.setdir.tryused', false, Database::"LT Y19 Row", 3, 1, 'LT IM Dir D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.some.setdir.tryunused', false, Database::"LT Y19 Row", 3, 1, 'LT IM Dir D', 'tryunused', 'ok:', 'Dialog');
        Run('rec.some.inhind.plain', false, Database::"LT IM Low D Row", 3, 1, 'LT IM None', 'plain', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.some.inhind.tryused', false, Database::"LT IM Low D Row", 3, 1, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.some.inhind.tryunused', false, Database::"LT IM Low D Row", 3, 1, 'LT IM None', 'tryunused', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.some.inhdir.plain', false, Database::"LT IM Up D Row", 3, 1, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('rec.some.inhdir.tryused', false, Database::"LT IM Up D Row", 3, 1, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.some.inhdir.tryunused', false, Database::"LT IM Up D Row", 3, 1, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: Truncate through a Record, rows and filters that select none.
    [Test]
    procedure RecordNoRowSelected()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('rec.nomatch.none.plain', false, Database::"LT Y19 Row", 3, 99, 'LT IM None', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.nomatch.none.tryused', false, Database::"LT Y19 Row", 3, 99, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.nomatch.none.tryunused', false, Database::"LT Y19 Row", 3, 99, 'LT IM None', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.nomatch.setind.plain', false, Database::"LT Y19 Row", 3, 99, 'LT IM Ind D', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.nomatch.setind.tryused', false, Database::"LT Y19 Row", 3, 99, 'LT IM Ind D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.nomatch.setind.tryunused', false, Database::"LT Y19 Row", 3, 99, 'LT IM Ind D', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.nomatch.setdir.plain', false, Database::"LT Y19 Row", 3, 99, 'LT IM Dir D', 'plain', 'ok:', 'Dialog');
        Run('rec.nomatch.setdir.tryused', false, Database::"LT Y19 Row", 3, 99, 'LT IM Dir D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.nomatch.setdir.tryunused', false, Database::"LT Y19 Row", 3, 99, 'LT IM Dir D', 'tryunused', 'ok:', 'Dialog');
        Run('rec.nomatch.inhind.plain', false, Database::"LT IM Low D Row", 3, 99, 'LT IM None', 'plain', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.nomatch.inhind.tryused', false, Database::"LT IM Low D Row", 3, 99, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.nomatch.inhind.tryunused', false, Database::"LT IM Low D Row", 3, 99, 'LT IM None', 'tryunused', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('rec.nomatch.inhdir.plain', false, Database::"LT IM Up D Row", 3, 99, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('rec.nomatch.inhdir.tryused', false, Database::"LT IM Up D Row", 3, 99, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('rec.nomatch.inhdir.tryunused', false, Database::"LT IM Up D Row", 3, 99, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: Truncate through a RecordRef, an empty table.
    [Test]
    procedure RecordRefEmptyTable()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('ref.empty.none.plain', true, Database::"LT Y19 Row", 0, 0, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('ref.empty.none.tryused', true, Database::"LT Y19 Row", 0, 0, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.empty.none.tryunused', true, Database::"LT Y19 Row", 0, 0, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Run('ref.empty.setind.plain', true, Database::"LT Y19 Row", 0, 0, 'LT IM Ind D', 'plain', 'ok:', 'Dialog');
        Run('ref.empty.setind.tryused', true, Database::"LT Y19 Row", 0, 0, 'LT IM Ind D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.empty.setind.tryunused', true, Database::"LT Y19 Row", 0, 0, 'LT IM Ind D', 'tryunused', 'ok:', 'Dialog');
        Run('ref.empty.setdir.plain', true, Database::"LT Y19 Row", 0, 0, 'LT IM Dir D', 'plain', 'ok:', 'Dialog');
        Run('ref.empty.setdir.tryused', true, Database::"LT Y19 Row", 0, 0, 'LT IM Dir D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.empty.setdir.tryunused', true, Database::"LT Y19 Row", 0, 0, 'LT IM Dir D', 'tryunused', 'ok:', 'Dialog');
        Run('ref.empty.inhind.plain', true, Database::"LT IM Low D Row", 0, 0, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('ref.empty.inhind.tryused', true, Database::"LT IM Low D Row", 0, 0, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.empty.inhind.tryunused', true, Database::"LT IM Low D Row", 0, 0, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Run('ref.empty.inhdir.plain', true, Database::"LT IM Up D Row", 0, 0, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('ref.empty.inhdir.tryused', true, Database::"LT IM Up D Row", 0, 0, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.empty.inhdir.tryunused', true, Database::"LT IM Up D Row", 0, 0, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: Truncate through a RecordRef, filters that select a row.
    [Test]
    procedure RecordRefRowsSelected()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('ref.some.none.plain', true, Database::"LT Y19 Row", 3, 1, 'LT IM None', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.some.none.tryused', true, Database::"LT Y19 Row", 3, 1, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.some.none.tryunused', true, Database::"LT Y19 Row", 3, 1, 'LT IM None', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.some.setind.plain', true, Database::"LT Y19 Row", 3, 1, 'LT IM Ind D', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.some.setind.tryused', true, Database::"LT Y19 Row", 3, 1, 'LT IM Ind D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.some.setind.tryunused', true, Database::"LT Y19 Row", 3, 1, 'LT IM Ind D', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.some.setdir.plain', true, Database::"LT Y19 Row", 3, 1, 'LT IM Dir D', 'plain', 'ok:', 'Dialog');
        Run('ref.some.setdir.tryused', true, Database::"LT Y19 Row", 3, 1, 'LT IM Dir D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.some.setdir.tryunused', true, Database::"LT Y19 Row", 3, 1, 'LT IM Dir D', 'tryunused', 'ok:', 'Dialog');
        Run('ref.some.inhind.plain', true, Database::"LT IM Low D Row", 3, 1, 'LT IM None', 'plain', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.some.inhind.tryused', true, Database::"LT IM Low D Row", 3, 1, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.some.inhind.tryunused', true, Database::"LT IM Low D Row", 3, 1, 'LT IM None', 'tryunused', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.some.inhdir.plain', true, Database::"LT IM Up D Row", 3, 1, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('ref.some.inhdir.tryused', true, Database::"LT IM Up D Row", 3, 1, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.some.inhdir.tryunused', true, Database::"LT IM Up D Row", 3, 1, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: Truncate through a RecordRef, rows and filters that select none.
    [Test]
    procedure RecordRefNoRowSelected()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('ref.nomatch.none.plain', true, Database::"LT Y19 Row", 3, 99, 'LT IM None', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.nomatch.none.tryused', true, Database::"LT Y19 Row", 3, 99, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.nomatch.none.tryunused', true, Database::"LT Y19 Row", 3, 99, 'LT IM None', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.nomatch.setind.plain', true, Database::"LT Y19 Row", 3, 99, 'LT IM Ind D', 'plain', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.nomatch.setind.tryused', true, Database::"LT Y19 Row", 3, 99, 'LT IM Ind D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.nomatch.setind.tryunused', true, Database::"LT Y19 Row", 3, 99, 'LT IM Ind D', 'tryunused', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.nomatch.setdir.plain', true, Database::"LT Y19 Row", 3, 99, 'LT IM Dir D', 'plain', 'ok:', 'Dialog');
        Run('ref.nomatch.setdir.tryused', true, Database::"LT Y19 Row", 3, 99, 'LT IM Dir D', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.nomatch.setdir.tryunused', true, Database::"LT Y19 Row", 3, 99, 'LT IM Dir D', 'tryunused', 'ok:', 'Dialog');
        Run('ref.nomatch.inhind.plain', true, Database::"LT IM Low D Row", 3, 99, 'LT IM None', 'plain', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.nomatch.inhind.tryused', true, Database::"LT IM Low D Row", 3, 99, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.nomatch.inhind.tryunused', true, Database::"LT IM Low D Row", 3, 99, 'LT IM None', 'tryunused', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('ref.nomatch.inhdir.plain', true, Database::"LT IM Up D Row", 3, 99, 'LT IM None', 'plain', 'ok:', 'Dialog');
        Run('ref.nomatch.inhdir.tryused', true, Database::"LT IM Up D Row", 3, 99, 'LT IM None', 'tryused', 'ok:trapped|Truncate is not supported in try functions.', 'Dialog');
        Run('ref.nomatch.inhdir.tryunused', true, Database::"LT IM Up D Row", 3, 99, 'LT IM None', 'tryunused', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the error a used TryFunction traps from Truncate has the code DB:Ok.
    [Test]
    procedure TryFunctionCode()
    begin
        ClearLastError();
        if TryTruncate(false, Database::"LT Y19 Row", 0) then
            Error('Truncate succeeded in a used TryFunction');
        Observer.Expect('code', 'DB:Ok');
        Observer.Observe('code', GetLastErrorCode());
        Observer.Verify();
    end;

    // Claim: without a mocked session, Truncate runs in a TryFunction whose result is not used.
    [Test]
    procedure UnusedTryWithoutPermissionMock()
    var
        Row: Record "LT Y19 Row";
        Ref: Boolean;
        i: Integer;
    begin
        for i := 0 to 1 do begin
            Ref := i = 1;
            Seed(Database::"LT Y19 Row", 1);
            TryTruncate(Ref, Database::"LT Y19 Row", 0);
            Observer.Expect(Format(i) + '|rows', '0');
            Observer.Observe(Format(i) + '|rows', Format(Row.Count(), 0, 9));
        end;
        Observer.Verify();
    end;

    local procedure Initialize() WasStarted: Boolean
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
    end;

    local procedure Run(Cell: Text; Ref: Boolean; TableNo: Integer; Rows: Integer; FilterId: Integer; SetName: Text; Wrap: Text; What: Text; Code: Text)
    var
        Seen: Text;
    begin
        Mock.ClearAssignments();
        Seed(TableNo, Rows);
        Mock.Set(SetName);
        asserterror Access(Ref, TableNo, FilterId, Wrap);
        Seen := Cells.ErrorAccess('');
        Observer.Expect(Cell + '|what', What);
        Observer.Expect(Cell + '|code', Code);
        Observer.Observe(Cell + '|what', Seen);
        Observer.Observe(Cell + '|code', GetLastErrorCode());
        ClearLastError();
        Mock.ClearAssignments();
    end;

    local procedure Seed(TableNo: Integer; Rows: Integer)
    var
        R: RecordRef;
        F: FieldRef;
        i: Integer;
    begin
        R.Open(TableNo);
        R.DeleteAll();
        for i := 1 to Rows do begin
            R.Init();
            F := R.Field(1);
            F.Value := i;
            R.Insert();
        end;
    end;

    // Ends with the own error 'ok:...' when the Truncate or its TryFunction let the code go on.
    local procedure Access(Ref: Boolean; TableNo: Integer; FilterId: Integer; Wrap: Text)
    begin
        case Wrap of
            'plain':
                Truncate(Ref, TableNo, FilterId);
            'tryunused':
                TryTruncate(Ref, TableNo, FilterId);
            'tryused':
                begin
                    if TryTruncate(Ref, TableNo, FilterId) then
                        Error('ok:true');
                    Error('ok:trapped|%1', GetLastErrorText());
                end;
        end;
        Error('ok:');
    end;

    [TryFunction]
    local procedure TryTruncate(Ref: Boolean; TableNo: Integer; FilterId: Integer)
    begin
        Truncate(Ref, TableNo, FilterId);
    end;

    // FilterId 0: no filter.
    local procedure Truncate(Ref: Boolean; TableNo: Integer; FilterId: Integer)
    var
        Plain: Record "LT Y19 Row";
        Low: Record "LT IM Low D Row";
        Up: Record "LT IM Up D Row";
        R: RecordRef;
        F: FieldRef;
    begin
        if Ref then begin
            R.Open(TableNo);
            if FilterId <> 0 then begin
                F := R.Field(1);
                F.SetRange(FilterId);
            end;
            R.Truncate();
            exit;
        end;
        case TableNo of
            Database::"LT Y19 Row":
                begin
                    if FilterId <> 0 then
                        Plain.SetRange(Id, FilterId);
                    Plain.Truncate();
                end;
            Database::"LT IM Low D Row":
                begin
                    if FilterId <> 0 then
                        Low.SetRange(Id, FilterId);
                    Low.Truncate();
                end;
            Database::"LT IM Up D Row":
                begin
                    if FilterId <> 0 then
                        Up.SetRange(Id, FilterId);
                    Up.Truncate();
                end;
        end;
    end;
}
