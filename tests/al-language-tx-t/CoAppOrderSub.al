// Fixture of the company-open app order probe (tests/al-language/events/subscriber-order/CompanyOpenAppOrderTests.Codeunit.al,
// al-runner issue 12125). This app (b000) notes its turn. App TX V (0d00) has no company-open subscriber and depends on it.
// BC versions: 27 - 29

codeunit 65016 "LT CO Order Sub TXT"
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
        Cell.Number := EventNo * 100 + 13;
        Codeunit.Run(50293, Cell);
    end;
}
