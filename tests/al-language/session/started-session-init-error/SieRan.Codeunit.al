// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionInitErrorTests.al. Used by no other test.
codeunit 96155 "LT SIE Ran"
{
    trigger OnRun()
    var
        Setup: Record "LT SIE Setup";
        State: Codeunit "LT SIE State";
    begin
        if not State.Armed(Setup) then
            exit;
        if Setup.Nest <> '' then begin
            State.Row('ID', 0, true);
            Commit();
            if Setup.Nest = 'RUN' then
                State.Next();
            exit;
        end;
        State.Reserve('RSID', SessionId());
        State.Mark('RUN');
        State.Row('RUN', 0, true);
    end;
}
