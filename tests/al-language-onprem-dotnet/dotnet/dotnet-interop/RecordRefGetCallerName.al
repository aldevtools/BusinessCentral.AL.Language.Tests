// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-get-method
// Scope: in-scope, but ONLY for a Target = OnPrem app, AL compiler 18.0 or newer (GetLastErrorObject, see GetLastErrorObject.al)
// Fixtures used: Probe Observer (69160); objects 95314-95319 below (self-contained)
// local object: the table, the helper codeunits and the two test codeunits below are the call shapes under test
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: RecordRef.Get(R) where R comes from Evaluate(R, '98765'), Evaluate(R, '2000000000') (no table has the number) or Clear(R)
//   (blank RecordId), on an unopened ref and on a ref open on "RecRef Get Caller Tab", in five forms: asserterror around the statement
//   in the test method, asserterror around a local procedure of the test codeunit that does the statement, asserterror around a
//   procedure of another codeunit that does the statement, the statement in the OnRun of a codeunit the test runs with
//   "if not Codeunit.Run", and the result used ("Found := RR.Get(R)"). Each: GetLastErrorCode, GetLastErrorText (length, text, and
//   whether GetLastErrorText(true) is the same), GetLastErrorObject (class, length and text of Message) and Format(GetLastErrorObject())
//   (the text before the first .NET stack frame line, and whether frame lines follow; the frames are BC internals). The caller name is
//   NOT scrubbed. Runner PR 10155, review round 3 (H9, H10).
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

codeunit 95315 "RecRef Get Caller Reads"
{
    procedure Show(Value: Text): Text
    var
        i: Integer;
        Code: Integer;
        Result: Text;
    begin
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            if (Code < 32) or (Code = 92) then
                Result += '{' + Format(Code) + '}'
            else
                Result += CopyStr(Value, i, 1);
        end;
        exit(Result);
    end;

    procedure LastError(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        exit('code=' + GetLastErrorCode() + ' len=' + Format(StrLen(T)) + ' text=' + Show(T) + ' true.same=' + Format(GetLastErrorText(true) = T));
    end;

    procedure ErrorObject(): Text
    var
        Ex: DotNet RecRefGetCallerExc;
        M: Text;
    begin
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            exit('null');
        M := Ex.Message;
        exit('class=' + Ex.GetType().FullName + ' len=' + Format(StrLen(M)) + ' message=' + Show(M));
    end;

    procedure FormatErrorObject(): Text
    var
        Ex: DotNet RecRefGetCallerExc;
        F: Text;
        Lf: Text[1];
        Pos: Integer;
    begin
        Ex := GetLastErrorObject();
        F := Format(Ex);
        // Exception.ToString(): the head before the first .NET stack frame line, and whether frame lines follow
        // (the frames are BC internals, not asserted).
        Lf[1] := 10;
        Pos := StrPos(F, Lf + '   at ');
        if Pos = 0 then
            exit('frames=No text=' + Show(F));
        exit('frames=Yes head=' + Show(CopyStr(F, 1, Pos - 1)));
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
    procedure RRGet_InTest_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
#if BC28PLUS
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#else
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
#if BC28PLUS
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#else
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
#if BC28PLUS
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#else
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=193 text=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=193 message=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
#if BC28PLUS
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#else
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=193 text=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=193 message=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
#if BC28PLUS
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#else
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=184 message=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
#if BC28PLUS
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#else
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=184 message=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
#endif
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=197 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=197 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Hub. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code= len=0 text= true.same=Yes');
        O.Expect('errorobject', 'null');
        O.Expect('format', 'frames=No text=null');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code= len=0 text= true.same=Yes');
        O.Expect('errorobject', 'null');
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
    procedure RRGet_InTest_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=188 text=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=188 message=You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=193 text=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=193 message=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=193 text=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=193 message=You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=184 message=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_InTest_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=184 message=You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=196 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=196 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=196 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=196 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=201 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=201 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=201 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=201 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_LocalProc_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror DoGetLocal(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=196 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=196 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=196 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=196 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=201 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=201 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=201 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=201 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_OtherCu_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        asserterror Helper.DoGet(RR, R);
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=196 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=196 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=196 text=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=196 message=You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 98765 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=201 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=201 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=201 text=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=201 message=You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 2000000000 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_CodeunitRun_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Runner.SetUp(R, true);
        if not Runner.Run() then
            O.Observe('run', 'false')
        else
            O.Observe('run', 'true');
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('run', 'false');
        O.Expect('lasterror', 'code=AL:MetadataNotFound len=192 text=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n. true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException len=192 message=You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException: You tried to invoke the Table object with the ID 0 from the object RecRef Get Caller Classic. An object with that ID does not exist in the current application compiled with emit version n.{10} ---> Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 0 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N98765_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '98765');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_N2000000000_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Evaluate(R, '2000000000');
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     true.same=Yes');
        O.Expect('errorobject', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('format', 'frames=Yes head=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException: {13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Unopened()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code= len=0 text= true.same=Yes');
        O.Expect('errorobject', 'null');
        O.Expect('format', 'frames=No text=null');
        O.Verify();
    end;

    [Test]
    procedure RRGet_Used_Blank_Open()
    var
        O: Codeunit "Probe Observer";
        Reads: Codeunit "RecRef Get Caller Reads";
        Helper: Codeunit "RecRef Get Caller Helper";
        Runner: Codeunit "RecRef Get Caller Run";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        // routed to the classic runner: Test Runner - Mgt.
        Clear(R);
        Clear(RR);
        RR.Open(Database::"RecRef Get Caller Tab");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('found', Format(Found));
        O.Observe('lasterror', Reads.LastError());
        O.Observe('errorobject', Reads.ErrorObject());
        O.Observe('format', Reads.FormatErrorObject());
        O.Expect('found', 'No');
        O.Expect('lasterror', 'code= len=0 text= true.same=Yes');
        O.Expect('errorobject', 'null');
        O.Expect('format', 'frames=No text=null');
        O.Verify();
    end;

}
