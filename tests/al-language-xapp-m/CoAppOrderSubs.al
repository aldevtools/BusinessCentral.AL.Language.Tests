// Fixture of the company-open app order probe (tests/al-language/events/subscriber-order/CompanyOpenAppOrderTests.Codeunit.al,
// al-runner issue 12125). Two subscriber codeunits in one app; the higher id is declared first and its name sorts first.
// BC versions: 27 - 29

codeunit 61196 "LT CO Order Sub M Aaa"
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
        Cell.Number := EventNo * 100 + 4;
        Codeunit.Run(50293, Cell);
    end;
}

codeunit 61195 "LT CO Order Sub M Zzz"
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
        Cell.Number := EventNo * 100 + 3;
        Codeunit.Run(50293, Cell);
    end;
}
