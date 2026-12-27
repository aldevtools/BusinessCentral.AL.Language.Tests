codeunit 99794 "Repro Checklist Banner Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure APageThatHoldsTheChecklistBannerOpens()
    var
        Host: TestPage "Repro Banner Host";
    begin
        Host.OpenView();
        Host.Close();
    end;
}
