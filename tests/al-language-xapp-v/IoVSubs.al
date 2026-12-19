// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Order-rule probe (al-runner issue 10774; tests: tests/al-language/install-upgrade/IeOrderRuleTests.al). Fixture V: logs OnCompanyOpen and
//   OnCompanyOpenCompleted into fixture O's table. No install code. App id, name, publisher and codeunit id and name are fixed on purpose.
// BC versions: 27 - 29

codeunit 74492 "LT IO Ord Bravo"
{
    var
        Writer: Codeunit "LT IO Writer";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Writer.Write('V', 'OnCompanyOpen');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        Writer.Write('V', 'OnCompanyOpenCompleted');
    end;
}
