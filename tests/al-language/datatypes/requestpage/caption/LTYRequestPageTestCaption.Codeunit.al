// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), YRequestPage.al (table 75530, reports 75531-75540), RsRequestPageRec.al (reports 88560-88564, 88566)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YRequestPage.al.
// BC versions: 27-29

codeunit 56721 "LT Y Request Page Test Caption"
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

    // ---- DataCaptionFields / DataCaptionExpression

    [RequestPageHandler]
    procedure CaptionFieldsHandler(var RP: TestRequestPage "LT Y RP Caption Fields")
    begin
        Seen.Put('caption', RP.Caption());
        RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure CaptionExprHandler(var RP: TestRequestPage "LT Y RP Caption Expr")
    begin
        Seen.Put('caption', RP.Caption());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('CaptionFieldsHandler')]
    procedure DataCaptionFields_RequestPage_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP Caption Fields");
        ObserveSeen(Observer, 'caption');
        Observer.Expect('caption', 'LT Y request');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CaptionExprHandler')]
    procedure DataCaptionExpression_RequestPage_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP Caption Expr");
        ObserveSeen(Observer, 'caption');
        Observer.Expect('caption', 'LT Y request');
        Observer.Verify();
    end;
}
