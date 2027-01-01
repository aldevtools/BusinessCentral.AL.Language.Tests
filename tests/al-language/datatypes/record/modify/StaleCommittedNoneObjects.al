// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-transactionmodel-attribute
// Scope: in-scope
// Fixtures used: none; own table 99611, codeunit 99639
// local object: the cells commit and need a row table of their own.
// Probe: al-runner issue 12735. Objects for StaleCommittedNoneTests.al.
// BC versions: 27+

table 99611 "SWN Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 99639 "SWN Cells"
{
    procedure Seed()
    var
        Row: Record "SWN Row";
    begin
        Row.DeleteAll();
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
        Commit();
    end;

    // B reads row A, A writes it, then B writes. Raises 'DONE n=11' when B's stale write is accepted.
    procedure Stale()
    var
        A: Record "SWN Row";
        B: Record "SWN Row";
    begin
        B.Get('A');
        A.Get('A');
        A.N += 1;
        A.Modify();
        B.N += 10;
        B.Modify();
        B.Get('A');
        Error('DONE n=%1', B.N);
    end;

    procedure VerifyAccepted()
    begin
        if GetLastErrorText() <> 'DONE n=11' then
            Error('expected [DONE n=11] but got [%1 %2]', GetLastErrorCode(), GetLastErrorText());
    end;

    procedure VerifyRecordChanged()
    var
        Actual: Text;
    begin
        Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        if Actual <> 'DB:RecordChanged The changes to the SWN Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''' then
            Error('expected DB:RecordChanged but got [%1]', Actual);
    end;

    // The error Stale() gets inside a TransactionModel None test: its first Modify has no transaction.
    procedure VerifyNoTransaction()
    var
        Actual: Text;
    begin
        Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        if Actual <> 'DB:BWTMissing A transaction must be started before changes can be made to the database.' then
            Error('expected DB:BWTMissing but got [%1]', Actual);
    end;
}
