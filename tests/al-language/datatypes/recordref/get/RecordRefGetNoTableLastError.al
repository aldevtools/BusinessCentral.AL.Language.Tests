// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-get-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 92010 "ERK Code" (EvaluateRecordIdEmptyKeyValues.al)
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: the full last error that RecordRef.Get(R) leaves when R comes from Evaluate(R, '<number>: E1') and no table has that number
//   (1, 98765, 99999, 1999999999, 2000000000, 2000000001, 2147483647): code, length, position of the sentence, the text with control
//   characters shown as {code}, and the frames of this codeunit in the call stack. With the result used and as a statement, on an unopened
//   ref and on a ref open on a table. Controls: an empty RecordId, and a RecordId of an existing table with no such row.
//   Runner issue 10128, section 1 (EvaluateRecordIdTableNumberReaders.al reduces these texts to a marker).
// BC versions: 27, 28, 29

codeunit 92055 "ERK RecordRef Get No Table"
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

    // The last error in full: code, length, position of "metadata object Table", the text with control characters shown, the frames of this codeunit.
    local procedure Full(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        exit('code=' + GetLastErrorCode() + ' len=' + Format(StrLen(T)) + ' at=' + Format(StrPos(T, 'metadata object Table')) + ' text=' + Show(T) + ' frames=' + OwnFrames() + ' stack=' + Format(GetLastErrorCallStack() <> ''));
    end;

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
            if StrPos(Frame, '(CodeUnit 92055)') > 0 then begin
                if StrPos(Frame, ' - ') > 0 then
                    Frame := CopyStr(Frame, 1, StrPos(Frame, ' - ') - 1);
                if Result <> '' then
                    Result += ' / ';
                Result += Frame;
            end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRefGet(var RR: RecordRef; R: RecordId; var Found: Boolean)
    begin
        Found := RR.Get(R);
    end;

    [TryFunction]
    local procedure TryRefGetStmt(var RR: RecordRef; R: RecordId)
    begin
        RR.Get(R);
    end;

    // RecordRef.Get(R) with the result used, on an unopened ref and on a ref open on ERK Code: found, RR.Number and the full last error.
    local procedure Used(var O: Codeunit "Probe Observer"; R: RecordId)
    var
        RR: RecordRef;
        Found: Boolean;
    begin
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('used unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('used unopened', 'raised|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe('used open', Format(Found) + '|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('used open', 'raised|' + Full());
        RR.Close();
    end;

    // RecordRef.Get(R) as a statement, on an unopened ref and on a ref open on ERK Code.
    local procedure Stmt(var O: Codeunit "Probe Observer"; R: RecordId)
    var
        RR: RecordRef;
    begin
        ClearLastError();
        if TryRefGetStmt(RR, R) then
            O.Observe('stmt unopened', 'ok|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('stmt unopened', 'raised|' + Full());
        Clear(RR);
        RR.Open(Database::"ERK Code");
        ClearLastError();
        if TryRefGetStmt(RR, R) then
            O.Observe('stmt open', 'ok|' + Format(RR.Number()) + '|' + Full())
        else
            O.Observe('stmt open', 'raised|' + Full());
        RR.Close();
    end;

    [Test]
    procedure RecordRefGet_NoTable1_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '1: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|Table 1');
        O.Expect('used unopened', 'No|0|code=MetadataNotFound len=311 at=12 text={92}      The metadata object Table 1 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 1 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Expect('used open', 'No|92010|code=MetadataNotFound len=311 at=12 text={92}      The metadata object Table 1 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 1 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable1_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '1: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|Table 1');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=193 at=0 text=You tried to invoke the Table object with the ID 1 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=193 at=0 text=You tried to invoke the Table object with the ID 1 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable98765_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('used unopened', 'No|0|code=MetadataNotFound len=319 at=12 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Expect('used open', 'No|92010|code=MetadataNotFound len=319 at=12 text={92}      The metadata object Table 98765 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 98765 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable98765_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '98765: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|Table 98765');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=197 at=0 text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=197 at=0 text=You tried to invoke the Table object with the ID 98765 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable99999_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '99999: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|Table 99999');
        O.Expect('used unopened', 'No|0|code=MetadataNotFound len=319 at=12 text={92}      The metadata object Table 99999 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Expect('used open', 'No|92010|code=MetadataNotFound len=319 at=12 text={92}      The metadata object Table 99999 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable99999_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '99999: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|Table 99999');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=197 at=0 text=You tried to invoke the Table object with the ID 99999 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=197 at=0 text=You tried to invoke the Table object with the ID 99999 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable1999999999_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '1999999999: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|Table 1999999999');
        O.Expect('used unopened', 'No|0|code=MetadataNotFound len=329 at=12 text={92}      The metadata object Table 1999999999 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 1999999999 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Expect('used open', 'No|92010|code=MetadataNotFound len=329 at=12 text={92}      The metadata object Table 1999999999 was not found.{92}      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 1999999999 and republish it. {92}      Or, run a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable1999999999_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '1999999999: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|Table 1999999999');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=202 at=0 text=You tried to invoke the Table object with the ID 1999999999 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=202 at=0 text=You tried to invoke the Table object with the ID 1999999999 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable2000000000_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('used unopened', 'No|0|code=MetadataNotFound len=273 at=19 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Expect('used open', 'No|92010|code=MetadataNotFound len=273 at=19 text={92}      The system metadata object Table 2000000000 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable2000000000_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000000: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|Table 2000000000');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=202 at=0 text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=202 at=0 text=You tried to invoke the Table object with the ID 2000000000 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable2000000001_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000001: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'No|');
        O.Expect('used unopened', 'No|0|code= len=0 at=0 text= frames= stack=No');
        O.Expect('used open', 'No|92010|code= len=0 at=0 text= frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable2000000001_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2000000001: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'No|');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=193 at=0 text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=193 at=0 text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable2147483647_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2147483647: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|Table 2147483647');
        O.Expect('used unopened', 'No|0|code=MetadataNotFound len=273 at=19 text={92}      The system metadata object Table 2147483647 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Expect('used open', 'No|92010|code=MetadataNotFound len=273 at=19 text={92}      The system metadata object Table 2147483647 was not found.{92}      Your database is older than what the system application compiled with the current compiler supports.{92}      Please trigger a technical upgrade of the application database with the ''Force'' flag set.{92}     frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_NoTable2147483647_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        O.Observe('evaluate', Format(Evaluate(R, '2147483647: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|Table 2147483647');
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=202 at=0 text=You tried to invoke the Table object with the ID 2147483647 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=202 at=0 text=You tried to invoke the Table object with the ID 2147483647 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_EmptyRecordId_Used()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        Used(O, R);
        O.Expect('used unopened', 'No|0|code= len=0 at=0 text= frames= stack=No');
        O.Expect('used open', 'No|92010|code= len=0 at=0 text= frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_ExistingTableNoRow_Used()
    var
        O: Codeunit "Probe Observer";
        Row: Record "ERK Code";
        R: RecordId;
    begin
        Row.DeleteAll();
        O.Observe('evaluate', Format(Evaluate(R, '92010: E1')) + '|' + Format(R));
        Used(O, R);
        O.Expect('evaluate', 'Yes|ERK Code: E1');
        O.Expect('used unopened', 'No|0|code= len=0 at=0 text= frames= stack=No');
        O.Expect('used open', 'No|92010|code= len=0 at=0 text= frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_EmptyRecordId_Stmt()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        Stmt(O, R);
        O.Expect('stmt unopened', 'raised|code=AL:MetadataNotFound len=193 at=0 text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Expect('stmt open', 'raised|code=AL:MetadataNotFound len=193 at=0 text=You tried to invoke the Table object with the ID 0 from the object ERK RecordRef Get No Table. An object with that ID does not exist in the current application compiled with emit version n. frames= stack=No');
        O.Verify();
    end;

    [Test]
    procedure RecordRefGet_ExistingTableNoRow_Stmt()
    var
        O: Codeunit "Probe Observer";
        Row: Record "ERK Code";
        R: RecordId;
    begin
        Row.DeleteAll();
        O.Observe('evaluate', Format(Evaluate(R, '92010: E1')) + '|' + Format(R));
        Stmt(O, R);
        O.Expect('evaluate', 'Yes|ERK Code: E1');
        O.Expect('stmt unopened', 'raised|code=DB:RecordNotFound len=70 at=0 text=The ERK Code does not exist. Identification fields and values: F1=''E1'' frames="ERK RecordRef Get No Table"(CodeUnit 92055).TryRefGetStmt line 2 / "ERK RecordRef Get No Table"(CodeUnit 92055).Stmt line 5 / "ERK RecordRef Get No Table"(CodeUnit 92055).RecordRefGet_ExistingTableNoRow_Stmt line 8 stack=Yes');
        O.Expect('stmt open', 'raised|code=DB:RecordNotFound len=70 at=0 text=The ERK Code does not exist. Identification fields and values: F1=''E1'' frames="ERK RecordRef Get No Table"(CodeUnit 92055).TryRefGetStmt line 2 / "ERK RecordRef Get No Table"(CodeUnit 92055).Stmt line 12 / "ERK RecordRef Get No Table"(CodeUnit 92055).RecordRefGet_ExistingTableNoRow_Stmt line 8 stack=Yes');
        O.Verify();
    end;
}
