// Shared helper for the install-session tests: tells the test session apart from a session that wrote rows earlier.
// A session NUMBER does not identify a session: BC hands the number of an ended session to a later one (corpus CI, BC 28.5: the test
// session had the number of the install session of XApp A that had ended long before). A session that logged in after a row was written
// cannot have written that row, whatever its number is. The install session has no "Active Session" row, so the install side is told
// by the time its rows were written (SystemCreatedAt of the row, set by the platform), the test side by the login time of its own
// "Active Session" row.
// Measured (standalone app, BC 27.5, 28.5, 29.0): the install session has no "Active Session" row in any of its install triggers or
// company-open and login subscribers; the test session has one, and its "Login Datetime" is later than the rows the install wrote.
// BC versions: 27 - 29
codeunit 96011 "LT Session Identity"
{
    // 'Yes': the session running this test logged in after `LastRowWritten`, so it did not write rows at or before that time.
    // Anything else names what was missing.
    procedure TestSessionLoggedInAfter(LastRowWritten: DateTime): Text
    var
        ActiveSession: Record "Active Session";
    begin
        if LastRowWritten = 0DT then
            exit('no row time');
        if not ActiveSession.Get(ServiceInstanceId(), SessionId()) then
            exit('no Active Session row');
        exit(Format(ActiveSession."Login Datetime" > LastRowWritten));
    end;
}
