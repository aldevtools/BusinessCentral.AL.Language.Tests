// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-addnamespace-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: AddNamespace of the prefix xmlns raises a .NET exception that neither asserterror nor a TryFunction catches. In a
//   session StartSession started it ends the session as an error does (al-runner 10605): StartSession answers true, the
//   starter has no last error, what the session wrote since its last Commit is gone and what it committed stays. The same
//   in the function form and the statement form, with no Record and with a Record handed over. StartSession in a test
//   needs TestIsolation Disabled; BC 27 runs the test under 130450 and refuses it (the #else branches).
//   Every other boundary measured (if Codeunit.Run, a Codeunit.Run statement, an event, an isolated event, a page trigger,
//   a report trigger, a page background task) does not contain it: the test ends there, so no test can pin those.
//   Values: BC 28.5 (a standalone app); 27 and 29 by CI.
// Object ids: table 99946, codeunits 99946, 99947, 99948, 99949.
// BC versions: 27, 28, 29

table 99946 "LT UXS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 99946 "LT UXS Writes"
{
    procedure Add(RowCode: Code[20])
    var
        Row: Record "LT UXS Row";
    begin
        Row."Code" := RowCode;
        Row.Insert();
    end;

    procedure Has(RowCode: Code[20]): Text
    var
        Row: Record "LT UXS Row";
    begin
        exit(Format(Row.Get(RowCode)));
    end;

    procedure DeclareXmlns()
    var
        Manager: XmlNamespaceManager;
    begin
        Manager.AddNamespace('xmlns', 'urn:own');
    end;
}

codeunit 99947 "LT UXS Session Write"
{
    TableNo = "LT UXS Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT UXS Writes";
    begin
        Writes.Add('W');
        Writes.DeclareXmlns();
        Writes.Add('AFTER');
    end;
}

codeunit 99948 "LT UXS Session Commit"
{
    TableNo = "LT UXS Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT UXS Writes";
    begin
        Writes.Add('C');
        Commit();
        Writes.Add('W');
        Writes.DeclareXmlns();
        Writes.Add('AFTER');
    end;
}

codeunit 99949 "LT UXS Xmlns Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure FunctionNoRecord_UncommittedRowIsGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Write", false, true, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'No', 'No');
    end;

    [Test]
    procedure FunctionWithRecord_UncommittedRowIsGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Write", true, true, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'No', 'No');
    end;

    [Test]
    procedure StatementNoRecord_UncommittedRowIsGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Write", false, false, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'No', 'No');
    end;

    [Test]
    procedure StatementWithRecord_UncommittedRowIsGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Write", true, false, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'No', 'No');
    end;

    [Test]
    procedure FunctionNoRecord_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Commit", false, true, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'Yes', 'No');
    end;

    [Test]
    procedure FunctionWithRecord_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Commit", true, true, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'Yes', 'No');
    end;

    [Test]
    procedure StatementNoRecord_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Commit", false, false, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'Yes', 'No');
    end;

    [Test]
    procedure StatementWithRecord_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if Start(Codeunit::"LT UXS Session Commit", true, false, Observer) then
            ObserveRows(Observer);
        ExpectEnd(Observer, 'Yes', 'No');
    end;

    // Starts the session and waits up to 30 seconds for it to end. BC 27 refuses either form, so it asks the statement form.
    local procedure Start(CodeunitId: Integer; WithRecord: Boolean; AsFunction: Boolean; var Observer: Codeunit "Probe Observer"): Boolean
    var
        Row: Record "LT UXS Row";
        SessionId: Integer;
        Tries: Integer;
        Started: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        ClearLastError();
#if BC28PLUS
        Started := TryStart(SessionId, CodeunitId, WithRecord, AsFunction);
#else
        Started := TryStart(SessionId, CodeunitId, WithRecord, false);
#endif
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        if not Started then
            exit(false);
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        SelectLatestVersion();
        Observer.Observe('session_ended', Format(not Session.IsSessionActive(SessionId)));
        exit(true);
    end;

    // The function form's answer is the procedure's: the statement form has none.
    [TryFunction]
    local procedure TryStart(var SessionId: Integer; CodeunitId: Integer; WithRecord: Boolean; AsFunction: Boolean)
    var
        Row: Record "LT UXS Row";
        Answer: Boolean;
    begin
        if AsFunction then begin
            if WithRecord then
                Answer := Session.StartSession(SessionId, CodeunitId, CompanyName(), Row)
            else
                Answer := Session.StartSession(SessionId, CodeunitId);
            if not Answer then
                Error('StartSession answered false');
        end else
            if WithRecord then
                Session.StartSession(SessionId, CodeunitId, CompanyName(), Row)
            else
                Session.StartSession(SessionId, CodeunitId);
    end;

    local procedure ObserveRows(var Observer: Codeunit "Probe Observer")
    var
        Writes: Codeunit "LT UXS Writes";
    begin
        Observer.Observe('row_c', Writes.Has('C'));
        Observer.Observe('row_w', Writes.Has('W'));
        Observer.Observe('row_after', Writes.Has('AFTER'));
    end;

    local procedure ExpectEnd(var Observer: Codeunit "Probe Observer"; RowC: Text; RowW: Text)
    begin
#if BC28PLUS
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('row_c', RowC);
        Observer.Expect('row_w', RowW);
        Observer.Expect('row_after', 'No');
#else
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
#endif
        Observer.Verify();
    end;
}
