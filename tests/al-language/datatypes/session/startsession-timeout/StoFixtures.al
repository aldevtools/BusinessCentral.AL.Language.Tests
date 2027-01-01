// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: none
// Part of the probe in StartSessionTimeoutTests.al. Used by no other test.
// The subscriber does nothing unless a test of that codeunit wrote the setup row, never in the test's own session, and no
// longer than one minute after it was written.
// local object: the test must commit and run in another session
table 98808 "LT STO Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; "Open Fails"; Boolean) { }
        field(3; "Run Fails"; Boolean) { }
        field(4; "Test Session"; Integer) { }
        field(5; Deadline; DateTime) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

table 98809 "LT STO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[20]) { }
        field(2; Info; Text[50]) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 98810 "LT STO Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        Setup: Record "LT STO Setup";
    begin
        if not Setup.Get('A') then
            exit;
        if Setup."Test Session" = SessionId() then
            exit;
        if CurrentDateTime() > Setup.Deadline then
            exit;
        if Setup."Open Fails" then
            Error('plain subscriber error');
    end;
}

codeunit 98811 "LT STO Ran"
{
    trigger OnRun()
    var
        Setup: Record "LT STO Setup";
        R: Record "LT STO Row";
    begin
        R.PK := 'RUN';
        R.Info := CompanyName();
        R.Insert();
        if Setup.Get('A') then
            if Setup."Run Fails" then
                Error('plain worker error');
    end;
}

codeunit 98812 "LT STO Ran Rec"
{
    TableNo = "LT STO Row";

    trigger OnRun()
    var
        Setup: Record "LT STO Setup";
        R: Record "LT STO Row";
    begin
        R.PK := 'RUN ' + Rec.PK;
        R.Info := CompanyName();
        R.Insert();
        if Setup.Get('A') then
            if Setup."Run Fails" then
                Error('plain worker error');
    end;
}
