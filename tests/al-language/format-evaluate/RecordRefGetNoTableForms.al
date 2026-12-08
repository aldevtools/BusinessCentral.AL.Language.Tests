// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-get-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 92010 "ERK Code" (EvaluateRecordIdEmptyKeyValues.al)
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: RecordRef.Get(R) where R comes from Evaluate(R, '98765'), '98765: E1', '2000000000' or '2000000000: E1' (no table has the number), and
//   with an empty RecordId, on an unopened ref and on a ref open on ERK Code, in six forms: the result used directly in the test, "if Get then;"
//   in the test, the result used in a normal local procedure, the result used in a TryFunction, asserterror around the statement, and the
//   statement in the OnRun of codeunit "ERK RecordRef Get Run" called with Codeunit.Run. Each form: RR.Number after, the last error code, text,
//   frames of these codeunits, call stack not empty, and GetLastErrorText(true). RecordRefGetNoTableLastError.al has the TryFunction form of
//   more table numbers. Runner PR 10155, review round 1 (H3, H4, H5).
// Results: every used form (in the test, "if Get then;", a local procedure, a TryFunction) returns false, leaves RR.Number as it was and sets the
//   last error MetadataNotFound "The metadata object Table N was not found. ..." (2000000000: "The system metadata object Table ...") with no
//   call stack; an empty RecordId sets no last error.
//   asserterror and Codeunit.Run raise AL:MetadataNotFound "You tried to invoke the Table object with the ID N from the object <caller>. ..."
//   (the object named is the test method's caller, so the runner decides: "Test Runner - Mgt" on 130450, the test codeunit on the
//   hub; the helper ScrubCaller replaces it with <caller>, see MissingObjectCaller.al), no call stack, RR.Number unchanged; an empty RecordId gives the same with ID 0.
//   GetLastErrorText(true) equals GetLastErrorText() in every form. The same statement with no asserterror ends the test with that text.
// BC versions: 27, 28, 29

codeunit 92065 "ERK RecordRef Get Forms"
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

    // The frames of this probe's codeunits in the last error call stack, each cut before " - " (the app name and version).
    local procedure OwnFrames(): Text
    var
        Stack: Text;
        Frame: Text;
        Result: Text;
        Lf: Text[1];
        Cr: Text[1];
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        Stack := GetLastErrorCallStack().Replace(Cr, '\').Replace(Lf, '\');
        foreach Frame in Stack.Split('\') do
            if (StrPos(Frame, '(CodeUnit 92065)') > 0) or (StrPos(Frame, '(CodeUnit 92066)') > 0) then begin
                if StrPos(Frame, ' - ') > 0 then
                    Frame := CopyStr(Frame, 1, StrPos(Frame, ' - ') - 1);
                if Result <> '' then
                    Result += ' / ';
                Result += Frame;
            end;
        exit(Result);
    end;

    // The last error in full: code, length, the text with control characters shown, the frames of this probe, call stack not empty,
    // and GetLastErrorText(true): length and text.
    local procedure Full(): Text
    var
        T: Text;
        T2: Text;
    begin
        T := GetLastErrorText();
        T2 := GetLastErrorText(true);
        exit('code=' + GetLastErrorCode() + ' len=' + Format(StrLen(T)) + ' text=' + Show(T) + ' frames=' + OwnFrames() + ' stack=' + Format(GetLastErrorCallStack() <> '') +
             ' true.len=' + Format(StrLen(T2)) + ' true.same=' + Format(T2 = T) + ' true.text=' + Show(T2));
    end;

    // The same as Full(), with the object that the "tried to invoke" text names as the caller replaced by <caller>. Under asserterror in the
    // test method that object is the test method's caller, which depends on the test runner (corpus-writer rule 2; MissingObjectCaller.al
    // pins which object BC names).
    local procedure FullScrubbed(): Text
    var
        T: Text;
        T2: Text;
    begin
        T := ScrubCaller(GetLastErrorText());
        T2 := ScrubCaller(GetLastErrorText(true));
        exit('code=' + GetLastErrorCode() + ' len=' + Format(StrLen(T)) + ' text=' + Show(T) + ' frames=' + OwnFrames() + ' stack=' + Format(GetLastErrorCallStack() <> '') +
             ' true.len=' + Format(StrLen(T2)) + ' true.same=' + Format(T2 = T) + ' true.text=' + Show(T2));
    end;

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

    local procedure GetInProc(var RR: RecordRef; R: RecordId): Boolean
    var
        Found: Boolean;
    begin
        Found := RR.Get(R);
        exit(Found);
    end;

    [TryFunction]
    local procedure TryRefGet(var RR: RecordRef; R: RecordId; var Found: Boolean)
    begin
        Found := RR.Get(R);
    end;

    [Test]
    procedure RecordRefGet_N98765_UsedInTest()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765_UsedIfThen()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('unopened', Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('open', Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', '0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', '92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765_UsedInProcedure()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765_UsedInTry()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('unopened', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('unopened', 'raised|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('open', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('open', 'raised|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'ok|No|0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'ok|No|92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', Format(RR.Number()) + '|' + FullScrubbed());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', Format(RR.Number()) + '|' + FullScrubbed());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', '0|code=AL:MetadataNotFound len=179 text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=179 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', '92010|code=AL:MetadataNotFound len=179 text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=179 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765_CodeunitRun()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        Ok := Runner.Run();
        O.Observe('unopened', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, true);
        Ok := Runner.Run();
        O.Observe('open', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'No|-1|code=AL:MetadataNotFound len=194 text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=194 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'No|-1|code=AL:MetadataNotFound len=194 text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=194 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765E1_UsedInTest()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765E1_UsedIfThen()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('unopened', Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('open', Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', '0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', '92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765E1_UsedInProcedure()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765E1_UsedInTry()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('unopened', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('unopened', 'raised|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('open', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('open', 'raised|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'ok|No|0|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'ok|No|92010|code=MetadataNotFound len=319 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=319 true.same=Yes true.text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765E1_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', Format(RR.Number()) + '|' + FullScrubbed());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', Format(RR.Number()) + '|' + FullScrubbed());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', '0|code=AL:MetadataNotFound len=179 text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=179 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', '92010|code=AL:MetadataNotFound len=179 text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=179 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N98765E1_CodeunitRun()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        Ok := Runner.Run();
        O.Observe('unopened', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, true);
        Ok := Runner.Run();
        O.Observe('open', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('unopened', 'No|-1|code=AL:MetadataNotFound len=194 text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=194 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'No|-1|code=AL:MetadataNotFound len=194 text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=194 true.same=Yes true.text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000_UsedInTest()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000_UsedIfThen()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('unopened', Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('open', Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', '0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', '92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000_UsedInProcedure()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000_UsedInTry()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('unopened', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('unopened', 'raised|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('open', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('open', 'raised|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'ok|No|0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'ok|No|92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', Format(RR.Number()) + '|' + FullScrubbed());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', Format(RR.Number()) + '|' + FullScrubbed());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', '0|code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=184 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', '92010|code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=184 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000_CodeunitRun()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        Ok := Runner.Run();
        O.Observe('unopened', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, true);
        Ok := Runner.Run();
        O.Observe('open', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'No|-1|code=AL:MetadataNotFound len=199 text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=199 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'No|-1|code=AL:MetadataNotFound len=199 text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=199 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000E1_UsedInTest()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000E1_UsedIfThen()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('unopened', Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('open', Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', '0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', '92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000E1_UsedInProcedure()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'No|0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'No|92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000E1_UsedInTry()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('unopened', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('unopened', 'raised|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('open', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('open', 'raised|' + Format(RR.Number()) + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'ok|No|0|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Expect('open', 'ok|No|92010|code=MetadataNotFound len=273 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No true.len=273 true.same=Yes true.text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}    ');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000E1_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', Format(RR.Number()) + '|' + FullScrubbed());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', Format(RR.Number()) + '|' + FullScrubbed());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', '0|code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=184 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', '92010|code=AL:MetadataNotFound len=184 text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=184 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_N2000000000E1_CodeunitRun()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        Ok := Runner.Run();
        O.Observe('unopened', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, true);
        Ok := Runner.Run();
        O.Observe('open', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('unopened', 'No|-1|code=AL:MetadataNotFound len=199 text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=199 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'No|-1|code=AL:MetadataNotFound len=199 text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=199 true.same=Yes true.text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_Blank_UsedInTest()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := RR.Get(R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('unopened', 'No|0|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Expect('open', 'No|92010|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_Blank_UsedIfThen()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('unopened', Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if RR.Get(R) then;
        O.Observe('open', Format(RR.Number()) + '|' + Full());
        O.Expect('unopened', '0|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Expect('open', '92010|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_Blank_UsedInProcedure()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        Found := GetInProc(RR, R);
        O.Observe('open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full());
        O.Expect('unopened', 'No|0|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Expect('open', 'No|92010|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_Blank_UsedInTry()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('unopened', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('unopened', 'raised|' + Format(RR.Number()) + '|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('open', 'ok|' + Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('open', 'raised|' + Format(RR.Number()) + '|' + Full());
        O.Expect('unopened', 'ok|No|0|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Expect('open', 'ok|No|92010|code= len=0 text= frames= stack=No true.len=0 true.same=Yes true.text=');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_Blank_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('unopened', Format(RR.Number()) + '|' + FullScrubbed());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        asserterror RR.Get(R);
        O.Observe('open', Format(RR.Number()) + '|' + FullScrubbed());
        O.Expect('unopened', '0|code=AL:MetadataNotFound len=175 text=You tried to invoke the Table object with the ID 0 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=175 true.same=Yes true.text=You tried to invoke the Table object with the ID 0 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', '92010|code=AL:MetadataNotFound len=175 text=You tried to invoke the Table object with the ID 0 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=175 true.same=Yes true.text=You tried to invoke the Table object with the ID 0 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;





    [Test]
    procedure RecordRefGet_Blank_CodeunitRun()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        RR: RecordRef;
        Found: Boolean;
        Ok: Boolean;
        Runner: Codeunit "ERK RecordRef Get Run";
    begin
        Clear(R);
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, false);
        Ok := Runner.Run();
        O.Observe('unopened', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        Clear(RR);
        ClearLastError();
        Runner.SetUp(R, true);
        Ok := Runner.Run();
        O.Observe('open', Format(Ok) + '|' + Runner.Number() + '|' + Full());
        O.Expect('unopened', 'No|-1|code=AL:MetadataNotFound len=190 text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=190 true.same=Yes true.text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Expect('open', 'No|-1|code=AL:MetadataNotFound len=190 text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No true.len=190 true.same=Yes true.text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get Forms. An object with that ID does not exist in the current application compiled with emit version n.');
        O.Verify();
    end;




}

// Runs RecordRef.Get(R) as a statement in its OnRun, so the error ends a Codeunit.Run call.
codeunit 92066 "ERK RecordRef Get Run"
{
    var
        Rid: RecordId;
        OpenRef: Boolean;
        RefNumber: Integer;

    trigger OnRun()
    var
        RR: RecordRef;
    begin
        RefNumber := -1;
        if OpenRef then
            RR.Open(Database::"ERK Code");
        RR.Get(Rid);
        RefNumber := RR.Number();
    end;

    procedure SetUp(NewRid: RecordId; NewOpenRef: Boolean)
    begin
        Rid := NewRid;
        OpenRef := NewOpenRef;
        RefNumber := -2;
    end;

    procedure Number(): Text
    begin
        exit(Format(RefNumber));
    end;
}
