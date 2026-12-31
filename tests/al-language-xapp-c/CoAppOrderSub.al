// Fixture of the company-open app order probe (tests/al-language/events/subscriber-order/CompanyOpenAppOrderTests.Codeunit.al,
// al-runner issue 12125). Notes this app's turn in both company-open events.
// BC versions: 27 - 29

codeunit 79964 "LT CO Order Sub C"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Note(1);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        Note(2);
    end;

    // Codeunit 50293 of fixture app O, by id: this app does not depend on O. No database access but the AllObj read.
    local procedure Note(EventNo: Integer)
    var
        AllObj: Record AllObj;
        Cell: Record Integer;
    begin
        if not AllObj.Get(AllObj."Object Type"::Codeunit, 50293) then
            exit;
        Cell.Number := EventNo * 100 + 7;
        Codeunit.Run(50293, Cell);
    end;
}
