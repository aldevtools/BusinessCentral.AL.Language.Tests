// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), YRequestPage.al (table 75530, reports 75531-75540), RsRequestPageRec.al (reports 88560-88564, 88566)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YRequestPage.al.
// BC versions: 27-29

codeunit 56724 "LT Y Request PopulateAllFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";
        Seen: Codeunit "LT Y Seen";

    local procedure Seed()
    var
        Line: Record "LT Y Line";
    begin
        Line.DeleteAll();
        Seen.Reset();
        InsertLine('A', 10000, 'first');
        InsertLine('A', 20000, 'second');
        InsertLine('B', 10000, 'other');
        Commit();
    end;

    local procedure InsertLine(DocNo: Code[10]; LineNo: Integer; Descr: Text[30])
    var
        Line: Record "LT Y Line";
    begin
        Line.Init();
        Line.DocNo := DocNo;
        Line.LineNo := LineNo;
        Line.Descr := Descr;
        Line.Insert();
    end;

    local procedure ObserveSeen(var Observer: Codeunit "Probe Observer"; Names: Text)
    var
        Name: Text;
    begin
        foreach Name in Names.Split(',') do
            Observer.Observe(Name, Seen.Get(Name));
    end;

    // ---- CardPageId, LinksAllowed, PopulateAllFields, HelpLink

    [RequestPageHandler]
    procedure MiscHandler(var RP: TestRequestPage "LT Y RP Misc")
    begin
        Seen.Put('caption', RP.Caption());
        Seen.Put('docno', RP.DocNoCtl.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('MiscHandler')]
    procedure CardPageIdLinksAllowedPopulateAllFields_RequestPage_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP Misc");
        ObserveSeen(Observer, 'caption,docno');
        Observer.Expect('caption', 'LT Y RP Misc');
        Observer.Expect('docno', 'A');
        Observer.Verify();
    end;
}
