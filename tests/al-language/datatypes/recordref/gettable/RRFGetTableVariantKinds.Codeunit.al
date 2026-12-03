// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-gettable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALT Universal (60000); self-contained codeunit 97435
// Probe: from al-runner issue 7586 item 2 (RecordRef.GetTable of an unassigned Variant, met in Microsoft's test apps).
// Area: RecordRef.GetTable(Variant) by what the Variant holds:
//   - nothing (never assigned), nothing after Clear, the copy of an unassigned Variant, an unassigned Variant received as a parameter;
//   - a value that is not a record: Integer, Text, Boolean, Guid, Date, RecordId of an existing row;
//   - a Record (the control case).
//   For the unassigned Variant the call is written two ways, one test each: under asserterror and in a TryFunction. The plain
//   statement form was measured too (BC 27.5, 28.5 and 29.0, CI batch runs 42826078233, 42826192322, 42826312960): it raises the same
//   error ("Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.") and ends the test, so its test was removed; the
//   asserterror test pins that error with its code.
//   Also read: what a RecordRef that was open on a table holds after a GetTable that failed, and Record := Variant for an unassigned
//   Variant.
// Already pinned elsewhere, not repeated: GetTable of a Variant that holds a Record (TestRecordRefVariantGetTable.al) or a RecordRef
//   (AsRecRefGetTable.al), the temporary flag and the company (TestRecordVariantIsTemporary.al, CwVariantChangeCompany.al).
// The values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

codeunit 97435 "RRF GetTable Variant Kinds"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryGetTable(var RecRef: RecordRef; V: Variant)
    begin
        RecRef.GetTable(V);
    end;

    [TryFunction]
    local procedure TryNumber(var RecRef: RecordRef; var Number: Integer)
    begin
        Number := RecRef.Number();
    end;

    [TryFunction]
    local procedure TryRecordFromVariant(var Row: Record "ALT Universal"; V: Variant)
    begin
        Row := V;
    end;

    local procedure State(var RecRef: RecordRef): Text
    var
        Number: Integer;
    begin
        if TryNumber(RecRef, Number) then
            exit('number=' + Format(Number));
        exit('number raises ' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure Outcome(V: Variant): Text
    var
        RecRef: RecordRef;
        Result: Text;
    begin
        ClearLastError();
        if TryGetTable(RecRef, V) then
            Result := 'ok'
        else
            Result := 'error:' + GetLastErrorCode() + '|' + GetLastErrorText();
        exit(Result + '|' + State(RecRef));
    end;

    local procedure OutcomeOfParameter(V: Variant): Text
    begin
        exit(Outcome(V));
    end;

    [Test]
    procedure GetTable_UnassignedVariant_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        asserterror RecRef.GetTable(V);
        Observer.ObserveError('gettable');
        Observer.Observe('after asserterror', State(RecRef));
        Observer.Expect('gettable|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('gettable|code', 'NotInitialized');
        Observer.Expect('after asserterror', 'number=0');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_UnassignedVariant_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Copy: Variant;
        Cleared: Variant;
    begin
        Initialize();
        Observer.Observe('never assigned', Outcome(V));
        Copy := V;
        Observer.Observe('copy of unassigned', Outcome(Copy));
        Cleared := 5;
        Clear(Cleared);
        Observer.Observe('cleared', Outcome(Cleared));
        Observer.Observe('as parameter', OutcomeOfParameter(V));
        Observer.Expect('never assigned', 'error:NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.|number=0');
        Observer.Expect('copy of unassigned', 'error:NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.|number=0');
        Observer.Expect('cleared', 'error:NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.|number=0');
        Observer.Expect('as parameter', 'error:NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.|number=0');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_VariantWithAValue_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        V: Variant;
        G: Guid;
    begin
        Initialize();
        Row."Entry No." := 1;
        Row.Insert();
        V := 5;
        Observer.Observe('integer', Outcome(V));
        V := 'ALT Universal';
        Observer.Observe('text', Outcome(V));
        V := true;
        Observer.Observe('boolean', Outcome(V));
        V := G;
        Observer.Observe('guid', Outcome(V));
        V := DMY2Date(1, 2, 2020);
        Observer.Observe('date', Outcome(V));
        V := Row.RecordId();
        Observer.Observe('recordid', Outcome(V));
        V := Row;
        Observer.Observe('record', Outcome(V));
        Observer.Expect('integer', 'error:Conversion|Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.|number=0');
        Observer.Expect('text', 'error:Conversion|Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.|number=0');
        Observer.Expect('boolean', 'error:Conversion|Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.|number=0');
        Observer.Expect('guid', 'error:Conversion|Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.|number=0');
        Observer.Expect('date', 'error:Conversion|Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDate to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.|number=0');
        Observer.Expect('recordid', 'error:Conversion|Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.|number=0');
        Observer.Expect('record', 'ok|number=60000');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_UnassignedVariant_OnAnOpenRecordRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RecRef.Open(Database::"ALT Universal");
        Observer.Observe('before', State(RecRef));
        ClearLastError();
        if TryGetTable(RecRef, V) then
            Observer.Observe('gettable', 'ok')
        else
            Observer.Observe('gettable', 'error:' + GetLastErrorCode() + '|' + GetLastErrorText());
        Observer.Observe('after', State(RecRef));
        Observer.Expect('before', 'number=60000');
        Observer.Expect('gettable', 'error:NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('after', 'number=60000');
        Observer.Verify();
    end;

    [Test]
    procedure RecordFromVariant_UnassignedVariant()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        V: Variant;
    begin
        Initialize();
        Row."Entry No." := 7;
        ClearLastError();
        if TryRecordFromVariant(Row, V) then
            Observer.Observe('assign', 'ok')
        else
            Observer.Observe('assign', 'error:' + GetLastErrorCode() + '|' + GetLastErrorText());
        Observer.Observe('entry no after', Format(Row."Entry No."));
        Observer.Expect('assign', 'error:NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('entry no after', '7');
        Observer.Verify();
    end;

    local procedure Start()
    var
        Row: Record "LT XRM Three";
        Driver: Record "LT XRM Three Driver";
    begin
        Row.DeleteAll();
        Driver.DeleteAll();
        Log.Reset();
    end;

    local procedure NewRow(var Row: Record "LT XRM Three"; EntryNo: Integer; Serial: Integer; Name: Text[30])
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    [Test]
    procedure Insert_True_ThreeExt_RecordRefGetTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        RecRef: RecordRef;
    begin
        Start();
        NewRow(Row, 1, 42, 'G');
        RecRef.GetTable(Row);
        RecRef.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l2', 'E2.BI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l3', 'E3.BI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l4', 'T.I r=1/42/G x=1/42/G rp=1/42/G');
        Observer.Expect('l5', 'E1.I r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l6', 'E2.I r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l7', 'E3.I r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l8', 'E1.AI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l9', 'E2.AI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l10', 'E3.AI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT XRM Three Log";
}
