// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
codeunit 96089 "LT SHV Ran Rec"
{
    TableNo = "LT SHV Rec";

    trigger OnRun()
    var
        State: Codeunit "LT SHV State";
        Collect: Codeunit "LT SHV Collect";
        CaseNo: Code[20];
        Depth: Integer;
    begin
        if not State.Get(CaseNo, Depth) then
            exit;
        Collect.Values(CaseNo, 'RUN');
        Collect.Put(CaseNo, 'RUN', 'REC', Rec.PK + ' ' + Rec.Txt);
        Collect.Put(CaseNo, 'RUN', 'END', 'end');
    end;
}
