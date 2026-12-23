// Split from W3ReportTransactions.al (corpus restructure): the tests of this file that belong to objects/report/properties/transactiontype.

codeunit 50124 "W3 Tx Probe Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Runner: Codeunit "W3 Runner";

    local procedure Seed()
    var
        Row: Record "W3 Row";
        Marker: Record "W3 Marker";
    begin
        Row.DeleteAll();
        Marker.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    local procedure Markers(): Text
    var
        Marker: Record "W3 Marker";
        Result: Text;
    begin
        if Marker.FindSet() then
            repeat
                Result += Format(Marker.Id) + ':' + Marker.Tag + ',';
            until Marker.Next() = 0;
        exit(Result);
    end;

    local procedure RunWithWrite(ReportId: Integer; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
        Ok: Boolean;
    begin
        Seed();
        Ok := Runner.Exec(ReportId, 0, '', Result);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Observe('markers after run', Markers());
        asserterror Error('rollback');
        ClearLastError();
        Observer.Observe('markers after rollback', Markers());
    end;

    [Test]
    procedure TransactionTypeBrowse_ReportThatWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunWithWrite(Report::"W3 Tx Browse", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers after run', '');
        Observer.Expect('markers after rollback', '');
        Observer.Verify();
    end;

    [Test]
    procedure TransactionTypeReport_ReportThatWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunWithWrite(Report::"W3 Tx Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers after run', '');
        Observer.Expect('markers after rollback', '');
        Observer.Verify();
    end;

    [Test]
    procedure TransactionTypeSnapshot_ReportThatWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunWithWrite(Report::"W3 Tx Snapshot", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers after run', '');
        Observer.Expect('markers after rollback', '');
        Observer.Verify();
    end;
}
