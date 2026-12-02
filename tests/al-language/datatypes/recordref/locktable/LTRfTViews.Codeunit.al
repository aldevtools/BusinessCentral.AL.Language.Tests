// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-setview-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// SetView/GetView, SetRecFilter, Mark/MarkedOnly/ClearMarks, Copy, SetTable/GetTable, Reset, filter group, CopyFilters, HasFilter, GetFilters.
// BC versions: 29 (27 and 28 by CI)

codeunit 73023 "LT RfT Views"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LockTable_And_ReadPermission()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RecRef.Open(73001);
        RecRef.LockTable();
        Observer.Observe('locktable', 'ok');
        Observer.Observe('readperm', Format(RecRef.ReadPermission()));
        Observer.Observe('writeperm', Format(RecRef.WritePermission()));
        Observer.Observe('hasfilter', Format(RecRef.HasFilter()));
        Observer.Expect('locktable', 'ok');
        Observer.Expect('readperm', 'Yes');
        Observer.Expect('writeperm', 'Yes');
        Observer.Expect('hasfilter', 'No');
        Observer.Verify();
    end;

    // Corpus issue 668 item 52 (writer br): RecordRef.LockTable with the Wait and VersionCheck arguments.
    [Test]
    procedure LockTable_WaitArgument_Overloads()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        // RecordRef.LockTable(true, true) raises the Wait = FALSE error (AL:LockTableBadParm) on 27.5, 28.5 and 29.0, as the lead
        // reports; LockTable(true) and LockTable(true, false) do not. Each call runs in its own asserterror block with a marker error.
        RecRef.Open(73001);
        Observer.Observe('wait true', LockOutcome(RecRef, 1));
        Observer.Observe('wait true versioncheck true', LockOutcome(RecRef, 2));
        Observer.Observe('wait true versioncheck false', LockOutcome(RecRef, 3));
        Observer.Expect('wait true', 'no error|Dialog');
        Observer.Expect('wait true versioncheck true', 'The request to lock the LT RfT Data table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Expect('wait true versioncheck false', 'no error|Dialog');
        Observer.Verify();
    end;

    // Corpus issue 668 item 52 (writer br): each Wait = false form alone on a fresh RecordRef (no earlier LockTable in the test).
    [Test]
    procedure LockTable_WaitFalse_OneArgument()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RecRef.Open(73001);
        Observer.Observe('wait false', LockOutcome(RecRef, 4));
        Observer.Expect('wait false', 'The request to lock the LT RfT Data table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_WaitFalse_VersionCheckTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RecRef.Open(73001);
        Observer.Observe('wait false versioncheck true', LockOutcome(RecRef, 5));
        Observer.Expect('wait false versioncheck true', 'The request to lock the LT RfT Data table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_WaitFalse_VersionCheckFalse()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RecRef.Open(73001);
        Observer.Observe('wait false versioncheck false', LockOutcome(RecRef, 6));
        Observer.Expect('wait false versioncheck false', 'The request to lock the LT RfT Data table with a Wait parameter of FALSE is not supported.|AL:LockTableBadParm');
        Observer.Verify();
    end;

    local procedure LockOutcome(var RecRef: RecordRef; Arm: Integer): Text
    begin
        ClearLastError();
        asserterror begin
            case Arm of
                1:
                    RecRef.LockTable(true);
                2:
                    RecRef.LockTable(true, true);
                3:
                    RecRef.LockTable(true, false);
                4:
                    RecRef.LockTable(false);
                5:
                    RecRef.LockTable(false, true);
                6:
                    RecRef.LockTable(false, false);
            end;
            Error('no error');
        end;
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;
}
