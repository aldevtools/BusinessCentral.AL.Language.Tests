// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: none
// Part of the probe in StartSessionOpenErrorTests.al. Used by no other test.
// The subscribers do nothing unless a test of that codeunit wrote the setup row, only in a background session (the one
// StartSession opens), never in the test's own session, and no longer than one minute after it was written. A test that stops
// leaves the committed row behind; without these limits every later company open would raise.
// local object: the test must commit and run in another session
table 99975 "LT SOE Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Ev; Code[10]) { }
        field(3; How; Code[10]) { }
        field(4; "Test Session"; Integer) { }
        field(5; Must; Text[30]) { }
        field(6; Deadline; DateTime) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

table 99976 "LT SOE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[20]) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 99959 "LT SOE State"
{
    procedure Step(Ev: Code[10])
    var
        Setup: Record "LT SOE Setup";
        R: Record "LT SOE Row";
        Info: ErrorInfo;
        N: Integer;
    begin
        if CurrentClientType() <> ClientType::Background then
            exit;
        if not Setup.Get('A') then
            exit;
        if Setup."Test Session" = SessionId() then
            exit;
        if CurrentDateTime() > Setup.Deadline then
            exit;
        if Setup.Ev <> Ev then
            exit;
        case Setup.How of
            'ERR':
                Error('plain subscriber error');
            'DIV':
                N := 1 div N;
            'GET':
                R.Get('NOPE');
            'TESTF':
                Setup.TestField(Must);
            'NL':
                Error('first\second');
            'EMPTY':
                Error('');
            'INFO':
                begin
                    Info.Message('info message');
                    Info.DetailedMessage('details');
                    Error(Info);
                end;
            'INS':
                begin
                    R.PK := 'W';
                    R.Insert();
                    Error('plain subscriber error');
                end;
            'COM':
                begin
                    R.PK := 'W';
                    R.Insert();
                    Commit();
                    Error('plain subscriber error');
                end;
        end;
    end;
}

codeunit 99961 "LT SOE Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure OnInit()
    var
        State: Codeunit "LT SOE State";
    begin
        State.Step('INIT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        State: Codeunit "LT SOE State";
    begin
        State.Step('OPEN');
    end;
}

codeunit 99963 "LT SOE Ran"
{
    trigger OnRun()
    var
        R: Record "LT SOE Row";
    begin
        R.PK := 'RUN';
        R.Insert();
    end;
}

codeunit 99964 "LT SOE Ran Rec"
{
    TableNo = "LT SOE Row";

    trigger OnRun()
    var
        R: Record "LT SOE Row";
    begin
        R.PK := 'RUN';
        R.Insert();
    end;
}

codeunit 99965 "LT SOE Starts"
{
    trigger OnRun()
    var
        Id: Integer;
    begin
        StartSession(Id, Codeunit::"LT SOE Ran");
    end;
}
