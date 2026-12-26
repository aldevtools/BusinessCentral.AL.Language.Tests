// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
codeunit 96087 "LT SHV Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    begin
        Sub('OPEN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    begin
        Sub('LOGIN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompleted()
    begin
        Sub('COMPL');
    end;

    local procedure Sub(Base: Text)
    var
        Arm: Record "LT SHV Arm";
        State: Codeunit "LT SHV State";
        Collect: Codeunit "LT SHV Collect";
        CaseNo: Code[20];
        Depth: Integer;
        Id: Integer;
    begin
        if not State.Get(CaseNo, Depth) then
            exit;
        Collect.Values(CaseNo, State.Place(Base, Depth));
        if (CaseNo = 'SETOPEN') and (Base = 'OPEN') then begin
            WorkDate(DMY2Date(3, 3, 2019));
            GlobalLanguage(1030);
            Collect.Put(CaseNo, 'OPEN', 'SETNOW', Format(WorkDate(), 0, 9) + ' ' + Format(GlobalLanguage()));
        end;
        if (CaseNo = 'NEST' + Base) and (Depth = 1) then begin
            Arm.Get('A');
            if Arm.Depth <> 1 then
                exit;
            Arm.Depth := 2;
            Arm.Modify();
            Commit();
            ClearLastError();
            if StartSession(Id, Codeunit::"LT SHV Ran") then
                Collect.Put(CaseNo, State.Place(Base, Depth), 'NESTSTART', 'true')
            else
                Collect.Put(CaseNo, State.Place(Base, Depth), 'NESTSTART', 'false ' + GetLastErrorText());
        end;
    end;
}
