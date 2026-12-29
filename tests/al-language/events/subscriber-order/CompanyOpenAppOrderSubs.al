// Subscribers of the main test app for the company-open app order probe (CompanyOpenAppOrderTests.Codeunit.al, al-runner issue 12125).
// The test app notes its own turn (tag 12). The OnAfterInitialization and OnAfterLogin calls of codeunit "System Initialization" mark
// where Microsoft's company-open subscriber ran (tag 1): they are raised from inside it.
// BC versions: 27 - 29

codeunit 68900 "LT CO Order Sub Main"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Note(112);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        Note(212);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure AfterInitialization()
    begin
        Note(101);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    begin
        Note(201);
    end;

    local procedure Note(Value: Integer)
    var
        AllObj: Record AllObj;
        Cell: Record Integer;
    begin
        if not AllObj.Get(AllObj."Object Type"::Codeunit, 50293) then
            exit;
        Cell.Number := Value;
        Codeunit.Run(50293, Cell);
    end;
}
