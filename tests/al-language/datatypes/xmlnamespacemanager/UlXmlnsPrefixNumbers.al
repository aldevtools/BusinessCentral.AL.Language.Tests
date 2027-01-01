// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-next-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Facts: number sequence calls in a session StartSession started that then fails, by AddNamespace of the prefix xmlns, by
//   Error, or by the member read after a failed NavApp.GetModuleInfo (al-runner 10605). A number taken with Next or Range stays
//   taken wherever the call stands: with no write, before, between or after writes, around Commits, in a guarded Codeunit.Run
//   that fails, with an error asserterror caught, and when xmlns is raised inside a guarded run or asserterror. An Insert,
//   Restart or Delete of a sequence is undone with the session's transaction; a committed Insert stays. A sequence step the
//   starter has open is not touched by the session's end. Each answer is the same with no Record and with a Record handed over.
//   StartSession in a test needs TestIsolation Disabled; BC 27 runs the test under 130450 and refuses it (the #else branch).
//   Values: BC 28.5 (standalone apps); 27 and 29 by CI.
// Object ids: tables 99934, 99935, codeunits 99934, 99935, 99936, 99937, 99938.
// BC versions: 27, 28, 29

table 99934 "LT UXN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry"; Integer) { AutoIncrement = true; }
        field(2; "Mark"; Code[10]) { }
    }
    keys
    {
        key(PK; "Entry") { Clustered = true; }
    }
}

table 99935 "LT UXN Mode"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[10]) { }
        field(2; "Steps"; Code[20]) { }
        field(3; "Ending"; Code[10]) { }
    }
    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// Runs the steps of the mode row, one letter each, and then fails the way the mode row says.
codeunit 99934 "LT UXN Session"
{
    TableNo = "LT UXN Row";

    trigger OnRun()
    var
        Mode: Record "LT UXN Mode";
        Declare: Codeunit "LT UXN Declares";
        Info: ModuleInfo;
        Step: Integer;
    begin
        Mode.Get('');
        for Step := 1 to StrLen(Mode.Steps) do
            Take(CopyStr(Mode.Steps, Step, 1));
        case Mode.Ending of
            'XMLNS':
                Declare.Declare();
            'MODULEINFO':
                begin
                    if NavApp.GetModuleInfo('{0D6F1E2A-0000-4000-8000-0000000000AB}', Info) then;
                    if Info.Name() = '' then;
                end;
        end;
        Error('stop');
    end;

    local procedure Take(Step: Text)
    var
        Row: Record "LT UXN Row";
        Number: BigInteger;
    begin
        case Step of
            'N':
                Number := NumberSequence.Next('LTUXN-A');
            'M':
                Number := NumberSequence.Next('LTUXN-B');
            'S':
                Number := NumberSequence.Next('LTUXN-S', false);
            'R':
                Number := NumberSequence.Range('LTUXN-A', 3);
            'E':
                if NumberSequence.Exists('LTUXN-A') then;
            'U':
                Number := NumberSequence.Current('LTUXN-A');
            'I':
                NumberSequence.Insert('LTUXN-I', 1, 1);
            'J':
                Number := NumberSequence.Next('LTUXN-I');
            'Q':
                NumberSequence.Restart('LTUXN-A', 50);
            'D':
                NumberSequence.Delete('LTUXN-A');
            'F':
                if Codeunit.Run(Codeunit::"LT UXN Inner Fails") then;
            'K':
                if Codeunit.Run(Codeunit::"LT UXN Inner Clean") then;
            'G':
                if Codeunit.Run(Codeunit::"LT UXN Declares") then;
            'A':
                asserterror Codeunit.Run(Codeunit::"LT UXN Declares");
            'T':
                asserterror Error('caught');
            'C':
                Commit();
            'W':
                begin
                    Row.Mark := 'W';
                    Row.Insert();
                end;
        end;
    end;
}

codeunit 99935 "LT UXN Inner Fails"
{
    trigger OnRun()
    var
        Number: BigInteger;
    begin
        Number := NumberSequence.Next('LTUXN-A');
        Error('inner');
    end;
}

codeunit 99936 "LT UXN Inner Clean"
{
    trigger OnRun()
    var
        Row: Record "LT UXN Row";
        Number: BigInteger;
    begin
        Number := NumberSequence.Next('LTUXN-A');
        Row.Mark := 'IN';
        Row.Insert();
    end;
}

codeunit 99937 "LT UXN Declares"
{
    trigger OnRun()
    begin
        Declare();
    end;

    procedure Declare()
    var
        Manager: XmlNamespaceManager;
    begin
        Manager.AddNamespace('xmlns', 'urn:own');
    end;
}

codeunit 99938 "LT UXN Xmlns Number Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure Number_NoWrite()
    begin
        XmlnsAndError('N', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('N', 'A2 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_BeforeWrite()
    begin
        XmlnsAndError('NW', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('NW', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NNW', 'A3 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_AroundWrite()
    begin
        XmlnsAndError('NWN', 'A3 B1 S1 I-gone rows');
        ModuleInfoError('NWN', 'A3 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_AfterWrite()
    begin
        XmlnsAndError('WN', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('WNN', 'A3 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_ThenCommit()
    begin
        XmlnsAndError('NC', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NCW', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NWC', 'A2 B1 S1 I-gone rowsW;');
        XmlnsAndError('NWCW', 'A2 B1 S1 I-gone rowsW;');
        ModuleInfoError('NC', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('NWCW', 'A2 B1 S1 I-gone rowsW;');
    end;

    [Test]
    procedure Number_TwoTransactions()
    begin
        XmlnsAndError('NCNW', 'A3 B1 S1 I-gone rows');
        XmlnsAndError('WNCWN', 'A3 B1 S1 I-gone rowsW;');
        XmlnsAndError('WNCW', 'A2 B1 S1 I-gone rowsW;');
        XmlnsAndError('WCN', 'A2 B1 S1 I-gone rowsW;');
        XmlnsAndError('WCWN', 'A2 B1 S1 I-gone rowsW;');
        ModuleInfoError('WNCWN', 'A3 B1 S1 I-gone rowsW;');
    end;

    [Test]
    procedure Number_TwoSequences()
    begin
        XmlnsAndError('NMW', 'A2 B2 S1 I-gone rows');
        XmlnsAndError('WNM', 'A2 B2 S1 I-gone rows');
        XmlnsAndError('NWM', 'A2 B2 S1 I-gone rows');
        ModuleInfoError('NWM', 'A2 B2 S1 I-gone rows');
    end;

    [Test]
    procedure Number_SharedSequence()
    begin
        XmlnsAndError('SW', 'A1 B1 S2 I-gone rows');
        ModuleInfoError('SW', 'A1 B1 S2 I-gone rows');
    end;

    [Test]
    procedure Number_Range()
    begin
        XmlnsAndError('RW', 'A4 B1 S1 I-gone rows');
        ModuleInfoError('RW', 'A4 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_ExistsAndCurrent()
    begin
        XmlnsAndError('EW', 'A1 B1 S1 I-gone rows');
        XmlnsAndError('UW', 'A1 B1 S1 I-gone rows');
        ModuleInfoError('EW', 'A1 B1 S1 I-gone rows');
        ModuleInfoError('UW', 'A1 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_InnerRunFails()
    begin
        XmlnsAndError('FW', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('FW', 'A2 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_InnerRunClean()
    begin
        XmlnsAndError('KW', 'A2 B1 S1 I-gone rowsIN;');
    end;

    [Test]
    procedure Number_InsertRestartDelete()
    begin
        XmlnsAndError('IW', 'A1 B1 S1 I-gone rows');
        XmlnsAndError('WI', 'A1 B1 S1 I-gone rows');
        XmlnsAndError('IJW', 'A1 B1 S1 I-gone rows');
        XmlnsAndError('QW', 'A1 B1 S1 I-gone rows');
        XmlnsAndError('DW', 'A1 B1 S1 I-gone rows');
        XmlnsAndError('ICW', 'A1 B1 S1 I1 rows');
        XmlnsAndError('IJCW', 'A1 B1 S1 I2 rows');
        XmlnsAndError('ICJW', 'A1 B1 S1 I2 rows');
    end;

    [Test]
    procedure Number_ThenCaughtError()
    begin
        XmlnsAndError('NT', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('TN', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NTN', 'A3 B1 S1 I-gone rows');
        XmlnsAndError('NWT', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NCT', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('NT', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('TN', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('NTN', 'A3 B1 S1 I-gone rows');
        ModuleInfoError('NWT', 'A2 B1 S1 I-gone rows');
        ModuleInfoError('NCT', 'A2 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_ThenXmlnsNested()
    begin
        XmlnsAndError('NG', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NWCG', 'A2 B1 S1 I-gone rowsW;');
        XmlnsAndError('NA', 'A2 B1 S1 I-gone rows');
        XmlnsAndError('NWCA', 'A2 B1 S1 I-gone rowsW;');
    end;

    [Test]
    procedure Number_StarterHasTakenANumber()
    begin
        One('N', 'XMLNS', false, 'NEXT', 'A2 B2 S1 I-gone rows');
        One('N', 'ERROR', false, 'NEXT', 'A2 B2 S1 I-gone rows');
    end;

    [Test]
    procedure Number_StarterHasAnOpenInsert()
    begin
        One('N', 'XMLNS', false, 'INSERT', 'A2 B1 S1 I-gone rows');
        One('N', 'ERROR', false, 'INSERT', 'A2 B1 S1 I-gone rows');
    end;

    [Test]
    procedure Number_StarterHasAnOpenRestart()
    begin
        One('N', 'XMLNS', false, 'RESTART', 'A2 B5 S1 I-gone rows');
        One('N', 'ERROR', false, 'RESTART', 'A2 B5 S1 I-gone rows');
    end;

    local procedure XmlnsAndError(Steps: Code[20]; Expected: Text)
    begin
        One(Steps, 'XMLNS', false, '', Expected);
        One(Steps, 'XMLNS', true, '', Expected);
        One(Steps, 'ERROR', false, '', Expected);
        One(Steps, 'ERROR', true, '', Expected);
    end;

    local procedure ModuleInfoError(Steps: Code[20]; Expected: Text)
    begin
        One(Steps, 'MODULEINFO', false, '', Expected);
        One(Steps, 'MODULEINFO', true, '', Expected);
    end;

    // One session: the sequences start anew, the starter takes its own step (none when empty), the session runs the steps and
    // fails, and the next value of each sequence and the rows left are compared. BC 27 refuses the start.
    local procedure One(Steps: Code[20]; Ending: Code[10]; WithRecord: Boolean; StarterStep: Code[10]; Expected: Text)
    var
        Row: Record "LT UXN Row";
        Mode: Record "LT UXN Mode";
        SessionId: Integer;
        Tries: Integer;
        Found: Text;
        Number: BigInteger;
    begin
        Row.DeleteAll();
        Mode.DeleteAll();
        Mode.Steps := Steps;
        Mode.Ending := Ending;
        Mode.Insert();
        Fresh('LTUXN-A', true);
        Fresh('LTUXN-B', true);
        Fresh('LTUXN-S', false);
        if NumberSequence.Exists('LTUXN-I') then
            NumberSequence.Delete('LTUXN-I');
        if NumberSequence.Exists('LTUXN-O') then
            NumberSequence.Delete('LTUXN-O');
        Commit();
        case StarterStep of
            'NEXT':
                Number := NumberSequence.Next('LTUXN-B');
            'INSERT':
                NumberSequence.Insert('LTUXN-O', 1, 1);
            'RESTART':
                NumberSequence.Restart('LTUXN-B', 5);
        end;
        ClearLastError();
#if BC28PLUS
        if WithRecord then begin
            if not StartSession(SessionId, Codeunit::"LT UXN Session", CompanyName(), Row) then
                Error('%1 %2: StartSession answered false', Steps, Ending);
        end else
            if not StartSession(SessionId, Codeunit::"LT UXN Session") then
                Error('%1 %2: StartSession answered false', Steps, Ending);
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        if Session.IsSessionActive(SessionId) then
            Error('%1 %2: the session is still active', Steps, Ending);
        if GetLastErrorText() <> '' then
            Error('%1 %2: the starter has the error %3', Steps, Ending, GetLastErrorText());
        SelectLatestVersion();
        Found := StrSubstNo('A%1 B%2 S%3 I%4 rows', NumberSequence.Next('LTUXN-A'), NumberSequence.Next('LTUXN-B'),
          NumberSequence.Next('LTUXN-S', false), NextOfInserted());
        if Row.FindSet() then
            repeat
                Found += Row.Mark + ';';
            until Row.Next() = 0;
        if Found <> Expected then
            Error('%1 %2 record %3: <%4>, expected <%5>', Steps, Ending, WithRecord, Found, Expected);
#else
        asserterror StartSession(SessionId, Codeunit::"LT UXN Session");
        if GetLastErrorText() <> 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.' then
            Error('%1 %2: <%3>', Steps, Ending, GetLastErrorText());
#endif
    end;

    local procedure NextOfInserted(): Text
    begin
        if not NumberSequence.Exists('LTUXN-I') then
            exit('-gone');
        exit(Format(NumberSequence.Next('LTUXN-I')));
    end;

    local procedure Fresh(Name: Text; CompanySpecific: Boolean)
    begin
        if NumberSequence.Exists(Name, CompanySpecific) then
            NumberSequence.Delete(Name, CompanySpecific);
        NumberSequence.Insert(Name, 1, 1, CompanySpecific);
    end;
}
