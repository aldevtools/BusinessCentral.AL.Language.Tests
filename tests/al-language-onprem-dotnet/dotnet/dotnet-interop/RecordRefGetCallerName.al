// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-get-method
// Scope: in-scope, but ONLY for a Target = OnPrem app, AL compiler 18.0 or newer (GetLastErrorObject, see GetLastErrorObject.al)
// Fixtures used: Probe Observer (69160); objects 95314-95319 below (self-contained)
// local object: the table, the helper codeunits and the two test codeunits below are the call shapes under test
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: RecordRef.Get(R) where R comes from Evaluate(R, '98765'), Evaluate(R, '2000000000') (no table has the number) or Clear(R)
//   (blank RecordId), on an unopened ref and on a ref open on "RecRef Get Caller Tab", in five forms: asserterror around the statement
//   in the test method, asserterror around a local procedure of the test codeunit that does the statement, asserterror around a
//   procedure of another codeunit that does the statement, the statement in the OnRun of a codeunit the test runs with
//   "if not Codeunit.Run", and the result used (Format(RR.Get(R))). Each AL-visible read has its own test, so a runner can serve them
//   one by one: *_Text (GetLastErrorCode and GetLastErrorText, read in the test method right after the statement; for the asserterror
//   forms this is the asserterror error text), *_TextTrue (GetLastErrorText(true)) and *_Message (GetLastErrorObject: class name and the
//   Message property, read through a DotNet variable, no Format). A small separate set, the tests named *_FormatErrorObject_NetFrames,
//   reads Format(GetLastErrorObject()): that value is .NET Exception.ToString() with stack frames, so only the text before the first
//   frame line is asserted, and whether frame lines follow. A runner that cannot produce .NET frames skips those tests by that name.
//   The caller name is NOT scrubbed. Runner PR 10155, review round 3 (H9, H10).
// Results: every raising form gives AL:MetadataNotFound "You tried to invoke the Table object with the ID N from the object X. ..."
//   (ID 0 for the blank RecordId); the error object is a NavALException with the same Message, and Format of it is
//   "<class>: <Message>" + LF + " ---> " + the inner NavMetadataNotFoundException with its own text, then stack frames.
//   X is the test codeunit for the local procedure, the other codeunit's procedure and Codeunit.Run, on every version and runner.
//   For asserterror directly in the test method X is the test method's caller, so the test runner decides it: "Test Runner - Mgt."
//   under the classic runner (codeunit 130450; every BC 27 test, and "RecRef Get Caller Classic" on 28 and 29, which the comment
//   naming that codeunit routes there) and the test codeunit on the TestRunnerHub ("RecRef Get Caller Hub" on 28 and 29). Measured
//   on 28.5 with both runners: the difference is the runner, not the BC version.
//   The used form returns false and sets MetadataNotFound "The metadata object Table N was not found. ..." (2000000000: "The system
//   metadata object ..."), whose error object is the NavMetadataNotFoundException itself; a blank RecordId sets no last error
//   (error object null, Format 'null').
// BC versions: 27, 28, 29
dotnet
{
    assembly("mscorlib")
    {
        type("System.Exception"; RecRefGetCallerExc) { }
    }
}

table 95314 "RecRef Get Caller Tab"
{
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

// Format(GetLastErrorObject()) is .NET Exception.ToString(): only the text before the first stack frame line is read here, and whether
// frame lines follow (the frames are BC internals, not asserted).
codeunit 95315 "RecRef Get Caller Reads"
{
    procedure FormatHead(): Text
    var
        Ex: DotNet RecRefGetCallerExc;
        F: Text;
        Lf: Text[1];
        Pos: Integer;
    begin
        Ex := GetLastErrorObject();
        F := Format(Ex);
        Lf[1] := 10;
        Pos := StrPos(F, Lf + '   at ');
        if Pos = 0 then
            exit('frames=No text=' + F);
        exit('frames=Yes head=' + CopyStr(F, 1, Pos - 1));
    end;
}

codeunit 95316 "RecRef Get Caller Helper"
{
    procedure DoGet(var RR: RecordRef; R: RecordId)
    begin
        RR.Get(R);
    end;
}

codeunit 95317 "RecRef Get Caller Run"
{
    var
        Rid: RecordId;
        OpenIt: Boolean;

    trigger OnRun()
    var
        RR: RecordRef;
    begin
        if OpenIt then
            RR.Open(Database::"RecRef Get Caller Tab");
        RR.Get(Rid);
    end;

    procedure SetUp(R: RecordId; DoOpen: Boolean)
    begin
        Rid := R;
        OpenIt := DoOpen;
    end;
}

codeunit 95318 "RecRef Get Caller Hub"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure DoGetLocal(var RR: RecordRef; R: RecordId)
    begin
        RR.Get(R);
    end;

    [Test]
    procedure RRGet_InTest_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
#if BC28PLUS
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
#if BC28PLUS
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
#if BC28PLUS
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
#if BC28PLUS
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
#if BC28PLUS
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
#if BC28PLUS
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
#if BC28PLUS
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
#if BC28PLUS
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
#if BC28PLUS
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
#if BC28PLUS
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
#if BC28PLUS
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
#if BC28PLUS
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
#if BC28PLUS
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
#if BC28PLUS
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
#if BC28PLUS
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
#if BC28PLUS
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
#if BC28PLUS
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
#if BC28PLUS
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
#else
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The system metadata object Table 2000000000 was not found.\r\n      Your database is older than what the system application compiled with the current compiler supports.\r\n      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The system metadata object Table 2000000000 was not found.\r\n      Your database is older than what the system application compiled with the current compiler supports.\r\n      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', '');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('errorobject', 'null');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', '');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('errorobject', 'null');
        O.Verify();
    end;

    // Format(GetLastErrorObject()) cells: the value is .NET Exception.ToString() with stack frames; only the head before the
    // first frame line is asserted. A runner that cannot produce .NET frames skips the tests named *_FormatErrorObject_NetFrames.

    [Test]
    procedure RRGet_InTest_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('format', Reads.FormatHead());
#if BC28PLUS
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
#else
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('format', Reads.FormatHead());
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('format', Reads.FormatHead());
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('format', Reads.FormatHead());
        O.Expect('run', 'No');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('format', Reads.FormatHead());
        O.Expect('found', 'No');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('format', Reads.FormatHead());
        O.Expect('found', 'No');
        O.Expect('format', 'frames=No text=null');
        O.Verify();
    end;
}

codeunit 95319 "RecRef Get Caller Classic"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure DoGetLocal(var RR: RecordRef; R: RecordId)
    begin
        RR.Get(R);
    end;

    [Test]
    procedure RRGet_InTest_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('text', GetLastErrorText(true));
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        Runner.SetUp(R, false);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('run', 'No');
        O.Expect('code', 'AL:MetadataNotFound');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('run', 'No');
        O.Expect('text', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('run', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.Exceptions.NavALException');
        O.Expect('message', 'You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The metadata object Table 98765 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The system metadata object Table 2000000000 was not found.\r\n      Your database is older than what the system application compiled with the current compiler supports.\r\n      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', 'MetadataNotFound');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '\      The system metadata object Table 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('class', 'Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException');
        O.Expect('message', '\r\n      The system metadata object Table 2000000000 was not found.\r\n      Your database is older than what the system application compiled with the current compiler supports.\r\n      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', '');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('errorobject', 'null');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_Text()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Expect('found', 'No');
        O.Expect('code', '');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_TextTrue()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('text', GetLastErrorText(true));
        O.Expect('found', 'No');
        O.Expect('text', '');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_Message()
    var
        O: Codeunit "Probe Observer";
        Ex: DotNet RecRefGetCallerExc;
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            O.Observe('errorobject', 'null')
        else begin
            O.Observe('class', Ex.GetType().FullName);
            O.Observe('message', Ex.Message);
        end;
        O.Expect('found', 'No');
        O.Expect('errorobject', 'null');
        O.Verify();
    end;

    // Format(GetLastErrorObject()) cells: the value is .NET Exception.ToString() with stack frames; only the head before the
    // first frame line is asserted. A runner that cannot produce .NET frames skips the tests named *_FormatErrorObject_NetFrames.

    [Test]
    procedure RRGet_InTest_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('format', Reads.FormatHead());
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('format', Reads.FormatHead());
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('format', Reads.FormatHead());
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        O.Observe('run', Format(Runner.Run()));
        O.Observe('format', Reads.FormatHead());
        O.Expect('run', 'No');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.\n ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('format', Reads.FormatHead());
        O.Expect('found', 'No');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: \r\n      The metadata object Table 98765 was not found.\r\n      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. \r\n      Or, run a technical upgrade of the application database with the ''Force'' flag set.\r\n    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open_FormatErrorObject_NetFrames()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        R: RecordId;
        RR: RecordRef;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        O.Observe('found', Format(RR.Get(R)));
        O.Observe('format', Reads.FormatHead());
        O.Expect('found', 'No');
        O.Expect('format', 'frames=No text=null');
        O.Verify();
    end;
}
