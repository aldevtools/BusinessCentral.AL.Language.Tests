// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures for al-language-install-session/NciNamedCompanyTests.al: a per-company table of a dependency app, filled by this
//   app's own per-company install code: rows A and B in the first company of the Company table, row C in the last one
//   (ChangeCompany + Insert). The writes are `if Insert() then;`, so a later run of the event changes nothing and cannot
//   fail the publish. A subscriber, not a Subtype = Install codeunit (check-install-triggers.py).
// BC versions: 27 - 29

table 88570 "LT NCI XA Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Amount; Integer) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

codeunit 88571 "LT NCI XA Seed"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Company: Record Company;
        First: Text[30];
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        Company.FindFirst();
        First := Company.Name;
        Company.FindLast();
        if (CompanyName() <> First) or (Company.Name = First) then
            exit;
        Seed88570(Company.Name);
    end;

    local procedure Seed88570(Other: Text[30])
    var
        R: Record "LT NCI XA Rows";
    begin
        R.K := 'A';
        R.Amount := 10;
        if R.Insert() then;
        R.K := 'B';
        R.Amount := 20;
        if R.Insert() then;
        Clear(R);
        R.ChangeCompany(Other);
        R.K := 'C';
        R.Amount := 30;
        if R.Insert() then;
    end;
}
