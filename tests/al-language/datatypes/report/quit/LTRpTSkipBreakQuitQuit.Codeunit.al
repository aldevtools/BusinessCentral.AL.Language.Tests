// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/reportinstance/reportinstance-data-type
// Scope: in-scope
// Fixtures used: tables and helper of RptFixtures.al; SingleInstance log 73820 is used only by test codeunit 73825
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// CurrReport.Skip, CurrReport.Break and CurrReport.Quit from the data item triggers and the report triggers (which later triggers still run),
// and the CurrReport members Language, FormatRegion, ShowOutput and Preview.
// BC versions: 29 (27 and 28 by CI)

codeunit 56718 "LT RpT Skip Break Quit Quit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT RpT Skip Log";

    local procedure Seed()
    var
        Row: Record "LT RpT Row";
        Child: Record "LT RpT Child";
        I: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        L.Take();
        L.SetMode('');
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Grp := 1;
            Row.Insert();
        end;
        for I := 10 to 12 do begin
            Child.Id := I;
            Child.ParentId := 1;
            Child.Insert();
        end;
        Commit();
    end;

    local procedure RunMode(Mode: Text; var Observer: Codeunit "Probe Observer")
    begin
        Seed();
        L.SetMode(Mode);
        Report.Run(Report::"LT RpT Skip");
        Observer.Observe(Mode, L.Take());
        L.SetMode('');
    end;

    [Test]
    procedure Quit_InAfterGetRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunMode('QuitId2', Observer);
        Observer.Expect('QuitId2', 'PreReport;Row pre;Row get 1;Row done 1;Child pre of 1;Child get 10;Child get 11;Child get 12;Child post of 1;Row get 2;');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_Quit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunMode('PreReportQuit', Observer);
        Observer.Expect('PreReportQuit', 'PreReport;');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_Quit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunMode('PostReportQuit', Observer);
        Observer.Expect('PostReportQuit', 'PreReport;Row pre;Row get 1;Row done 1;Child pre of 1;Child get 10;Child get 11;Child get 12;Child post of 1;Row get 2;Row done 2;Child pre of 2;Child post of 2;Row get 3;Row done 3;Child pre of 3;Child post of 3;Row post;PostReport;');
        Observer.Verify();
    end;
}
