// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-next-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Facts: a number a started session takes with NumberSequence.Next stays taken when a duplicate key Insert then fails: at the
//   commit of the session's own run (a table without a Blob field), at the Insert (a table with one), and at the commit of a
//   Codeunit.Run inside the session, whether the session then ends clean or with Error. The rows of the failed transaction are
//   gone; a committed row stays. Each answer is the same with no Record and with a Record handed over.
//   StartSession in a test needs TestIsolation Disabled; BC 27 runs the test under 130450 and refuses it (the #else branch).
//   Values: BC 28.5 (standalone app); 27 and 29 by CI.
// Object ids: tables 99936, 99937, codeunits 99939, 99940, 99941, 99942.
// BC versions: 27, 28, 29

table 99936 "LT SCF Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[10]) { }
    }
    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

table 99937 "LT SCF Blob Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[10]) { }
        field(2; "Data"; Blob) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// Runs the steps the key row 'MODE' of the Record-less setup names, one letter each. The mode is the code of the only key row
// whose key starts with '='.
codeunit 99939 "LT SCF Session"
{
    TableNo = "LT SCF Key Row";

    trigger OnRun()
    var
        Mode: Record "LT SCF Key Row";
        Steps: Code[10];
        Step: Integer;
    begin
        Mode.SetFilter("Key", '=*');
        Mode.FindFirst();
        Steps := CopyStr(Mode."Key", 3);
        for Step := 1 to StrLen(Steps) do
            Take(CopyStr(Steps, Step, 1));
        if CopyStr(Mode."Key", 2, 1) = 'E' then
            Error('stop');
    end;

    local procedure Take(Step: Text)
    var
        BlobRow: Record "LT SCF Blob Row";
        Number: BigInteger;
    begin
        case Step of
            'N':
                Number := NumberSequence.Next('LTSCF-A');
            'K':
                AddKey('A');
            'B':
                begin
                    BlobRow."Key" := 'A';
                    BlobRow.Insert();
                end;
            'H':
                if Codeunit.Run(Codeunit::"LT SCF Duplicate") then;
            'J':
                if Codeunit.Run(Codeunit::"LT SCF Duplicate Only") then;
            'C':
                Commit();
        end;
    end;

    procedure AddKey(KeyCode: Code[10])
    var
        KeyRow: Record "LT SCF Key Row";
    begin
        KeyRow."Key" := KeyCode;
        KeyRow.Insert();
    end;
}

codeunit 99940 "LT SCF Duplicate"
{
    trigger OnRun()
    var
        Session: Codeunit "LT SCF Session";
        Number: BigInteger;
    begin
        Number := NumberSequence.Next('LTSCF-A');
        Session.AddKey('B');
        Session.AddKey('B');
    end;
}

// The same failed commit in a run that takes no number of its own.
codeunit 99942 "LT SCF Duplicate Only"
{
    trigger OnRun()
    var
        Session: Codeunit "LT SCF Session";
    begin
        Session.AddKey('B');
        Session.AddKey('B');
    end;
}

codeunit 99941 "LT SCF Number Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    // The mode is '=', the ending (C clean, E Error) and the steps. Expected: the next number, the key rows without the mode
    // row, and the blob rows.

    [Test]
    procedure OwnCommitFails()
    begin
        Both('=CKNK', 'A2 K0 B0');
        Both('=CKKN', 'A2 K0 B0');
        Both('=CNKK', 'A2 K0 B0');
    end;

    [Test]
    procedure OwnCommitFailsAfterACommit()
    begin
        Both('=CKCNK', 'A2 K1 B0');
    end;

    [Test]
    procedure DuplicateOnATableWithABlob()
    begin
        Both('=CBNB', 'A2 K0 B0');
    end;

    [Test]
    procedure NestedCommitFails()
    begin
        Both('=CH', 'A2 K0 B0');
        Both('=CNH', 'A3 K0 B0');
        Both('=ENH', 'A3 K0 B0');
    end;

    [Test]
    procedure NestedCommitFailsBeforeTheFirstNumber()
    begin
        Both('=CJN', 'A2 K0 B0');
        Both('=EJN', 'A2 K0 B0');
    end;

    local procedure Both(ModeCode: Code[10]; Expected: Text)
    begin
        One(ModeCode, false, Expected);
        One(ModeCode, true, Expected);
    end;

    local procedure One(ModeCode: Code[10]; WithRecord: Boolean; Expected: Text)
    var
        KeyRow: Record "LT SCF Key Row";
        BlobRow: Record "LT SCF Blob Row";
        SessionId: Integer;
        Tries: Integer;
        Found: Text;
    begin
        KeyRow.DeleteAll();
        BlobRow.DeleteAll();
        KeyRow."Key" := ModeCode;
        KeyRow.Insert();
        if NumberSequence.Exists('LTSCF-A') then
            NumberSequence.Delete('LTSCF-A');
        NumberSequence.Insert('LTSCF-A', 1, 1);
        Commit();
        ClearLastError();
#if BC28PLUS
        if WithRecord then begin
            if not StartSession(SessionId, Codeunit::"LT SCF Session", CompanyName(), KeyRow) then
                Error('%1: StartSession answered false', ModeCode);
        end else
            if not StartSession(SessionId, Codeunit::"LT SCF Session") then
                Error('%1: StartSession answered false', ModeCode);
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        if Session.IsSessionActive(SessionId) then
            Error('%1: the session is still active', ModeCode);
        if GetLastErrorText() <> '' then
            Error('%1: the starter has the error %2', ModeCode, GetLastErrorText());
        SelectLatestVersion();
        KeyRow.Reset();
        Found := StrSubstNo('A%1 K%2 B%3', NumberSequence.Next('LTSCF-A'), KeyRow.Count() - 1, BlobRow.Count());
        if Found <> Expected then
            Error('%1 record %2: <%3>, expected <%4>', ModeCode, WithRecord, Found, Expected);
#else
        asserterror StartSession(SessionId, Codeunit::"LT SCF Session");
        if GetLastErrorText() <> 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.' then
            Error('%1: <%2>', ModeCode, GetLastErrorText());
#endif
    end;
}
