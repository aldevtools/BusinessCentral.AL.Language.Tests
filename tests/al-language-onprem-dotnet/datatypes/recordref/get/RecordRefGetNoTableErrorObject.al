// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrorobject-method
// Scope: in-scope, but ONLY for a Target = OnPrem app, AL compiler 18.0 or newer (see GetLastErrorObject.al)
// Fixtures used: Probe Observer (69160) and table 92010 "ERK Code" from the AL Language Coverage Tests app
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: GetLastErrorObject after RecordRef.Get(R) where R comes from Evaluate(R, '98765') or Evaluate(R, '2000000000') (no table has the
//   number), on an unopened ref and on a ref open on ERK Code: the result used in the test, the result used in a TryFunction, and asserterror
//   around the statement. Each: IsNull, GetType().FullName, length and text of Message. Runner PR 10155, review round 1 (H5).
//   asserterror around the statement: the message names the calling object, which is the test runner route, not BC (the test codeunit
//   on 28.5 and 29.0, "Test Runner - Mgt" on 27.5). The helper ScrubCaller replaces it with <caller> (as RecordRefGetNoTableForms.al
//   does, see MissingObjectCaller.al), and the length of that message is not asserted. Corpus PR 1906 measures the unscrubbed caller.
// BC versions: 27, 28, 29
dotnet
{
    assembly("mscorlib")
    {
        type("System.Exception"; ErkRrExc) { }
    }
}

codeunit 95313 "ERK RecordRef Get Error Object"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every character below 32 and the backslash as {code} (as Y88XmlPortProbes.al does).
    local procedure Show(Value: Text): Text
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

    // GetLastErrorObject: IsNull, the class, and length and text of Message. A message that names the calling object gets <caller>
    // in its place and no length (the caller is the test runner route; header).
    local procedure ErrorObject(): Text
    var
        Ex: DotNet ErkRrExc;
        M: Text;
        Scrubbed: Text;
    begin
        Ex := GetLastErrorObject();
        if IsNull(Ex) then
            exit('null');
        M := Ex.Message;
        Scrubbed := ScrubCaller(M);
        if Scrubbed <> M then
            exit('class=' + Ex.GetType().FullName + ' message=' + Show(Scrubbed));
        exit('class=' + Ex.GetType().FullName + ' len=' + Format(StrLen(M)) + ' message=' + Show(M));
    end;

    // The calling object in 'You tried to invoke ... from the object X. An object with that ID ...' as <caller> (MissingObjectCaller.al).
    local procedure ScrubCaller(Value: Text): Text
    var
        StartPos: Integer;
        EndPos: Integer;
    begin
        StartPos := StrPos(Value, ' from the object ');
        EndPos := StrPos(Value, '. An object with that ID');
        if (StartPos = 0) or (EndPos < StartPos) then
            exit(Value);
        exit(CopyStr(Value, 1, StartPos - 1) + ' from the object <caller>' + CopyStr(Value, EndPos));
    end;

    [TryFunction]
    local procedure TryRefGet(var RR: RecordRef; R: RecordId; var Found: Boolean)
    begin
        Found := RR.Get(R);
    end;

    [Test]
    procedure RecordRefGet_N98765_UsedInTest_ErrorObject()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', ErrorObject());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', ErrorObject());
        O.Expect('unopened', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('open', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;



    [Test]
    procedure RecordRefGet_N98765_UsedInTry_ErrorObject()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then;
        O.Observe('unopened', ErrorObject());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then;
        O.Observe('open', ErrorObject());
        O.Expect('unopened', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('open', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=323 message={13}{10}      The metadata object Table 98765 was not found.{13}{10}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {13}{10}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;



    [Test]
    procedure RecordRefGet_N98765_AssertError_ErrorObject()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '98765');
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', ErrorObject());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', ErrorObject());
        O.Expect('unopened', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException message=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException message=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;



    [Test]
    procedure RecordRefGet_N2000000000_UsedInTest_ErrorObject()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', ErrorObject());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', ErrorObject());
        O.Expect('unopened', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('open', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;



    [Test]
    procedure RecordRefGet_N2000000000_UsedInTry_ErrorObject()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then;
        O.Observe('unopened', ErrorObject());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then;
        O.Observe('open', ErrorObject());
        O.Expect('unopened', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Expect('open', 'class=Microsoft.Dynamics.Nav.Types.NavMetadataNotFoundException len=277 message={13}{10}      The system metadata object Table 2000000000 was not found.{13}{10}      Your database is older than what the system application compiled with the current compiler supports.{13}{10}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{13}{10}    ');
        O.Verify();
    end;



    [Test]
    procedure RecordRefGet_N2000000000_AssertError_ErrorObject()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
    begin
        Evaluate(R, '2000000000');
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', ErrorObject());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', ErrorObject());
        O.Expect('unopened', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException message=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'class=Microsoft.Dynamics.Nav.Types.Exceptions.NavALException message=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;


}
