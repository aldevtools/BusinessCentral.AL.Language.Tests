// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
codeunit 96088 "LT SHV Ran"
{
    trigger OnRun()
    var
        Arm: Record "LT SHV Arm";
        State: Codeunit "LT SHV State";
        Collect: Codeunit "LT SHV Collect";
        CaseNo: Code[20];
        Depth: Integer;
        Id: Integer;
        Place: Code[20];
    begin
        if not State.Get(CaseNo, Depth) then
            exit;
        Place := State.Place('RUN', Depth);
        Collect.Values(CaseNo, Place);
        if (CaseNo = 'NESTVAR') and (Depth = 1) then begin
            WorkDate(DMY2Date(2, 2, 2018));
            GlobalLanguage(1030);
            ApplicationArea('#Suite');
        end;
        if (CaseNo in ['NESTRUN', 'NESTVAR']) and (Depth = 1) then begin
            Arm.Get('A');
            Arm.Depth := 2;
            Arm.Modify();
            Commit();
            ClearLastError();
            if StartSession(Id, Codeunit::"LT SHV Ran") then
                Collect.Put(CaseNo, Place, 'NESTSTART', 'true')
            else
                Collect.Put(CaseNo, Place, 'NESTSTART', 'false ' + GetLastErrorText());
        end;
        Collect.Put(CaseNo, Place, 'END', 'end');
    end;
}
