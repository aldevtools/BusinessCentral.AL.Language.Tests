// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), YRequestPage.al (table 75530, reports 75531-75540), RsRequestPageRec.al (reports 88560-88564, 88566)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YRequestPage.al.
// BC versions: 27-29

codeunit 75512 "LT Y Request Page Tests"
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

    local procedure Rows(): Text
    var
        Line: Record "LT Y Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line.DocNo + '/' + Format(Line.LineNo) + '/' + Line.Descr + ';';
            until Line.Next() = 0;
        exit(Result);
    end;

    local procedure ObserveSeen(var Observer: Codeunit "Probe Observer"; Names: Text)
    var
        Name: Text;
    begin
        foreach Name in Names.Split(',') do
            Observer.Observe(Name, Seen.Get(Name));
    end;

    // ---- SourceTableView

    [RequestPageHandler]
    procedure ViewHandler(var RP: TestRequestPage "LT Y RP View")
    begin
        Seen.Put('caption', RP.Caption());
        Seen.Put('docno', RP.DocNoCtl.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ViewHandler')]
    procedure SourceTableView_RequestPageRecord_HasTheView()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP View");
        ObserveSeen(Observer, 'view,filters,count,temporary,caption,docno');
        Observer.Expect('view', 'VERSION(1) SORTING(DocNo,LineNo)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('temporary', 'No');
        Observer.Expect('caption', 'LT Y RP View');
        Observer.Expect('docno', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure RequestPageReports_MetadataRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('misc', Helper.ReportFacts(Report::"LT Y RP Misc"));
        Observer.Observe('misc_items', Helper.DataItemRows(Report::"LT Y RP Misc"));
#if BC29PLUS
        Observer.Expect('misc', 'UseRequestPage=Yes;ProcessingOnly=Yes;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=RDLC;DefaultLayoutName=;FormatRegion=;ExcelLayoutMultipleDataSheets=No;DefaultHeaderFooterPartName=;DefaultThemePartName=;');
#else
        Observer.Expect('misc', 'UseRequestPage=Yes;ProcessingOnly=Yes;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=RDLC;DefaultLayoutName=;FormatRegion=;ExcelLayoutMultipleDataSheets=No;DefaultHeaderFooterPartName=absent;DefaultThemePartName=absent;');
#endif
        Observer.Expect('misc_items', '[Line filter_fields= view=]');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RsInReportHandler(var RP: TestRequestPage "LT RS RP Rec In Report")
    begin
        Seen.Put('docno', RP.DocNoCtl.Value());
        Seen.Put('descr', RP.DescrCtl.Value());
        RP.DescrCtl.SetValue('typed');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('RsInReportHandler')]
    procedure RS_RequestPageRec_ReadInReportTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.RunModal(Report::"LT RS RP Rec In Report", true, false);
        ObserveSeen(Observer, 'open_rec,docno,descr,pre_rec,dataitem_rec,post_rec,proc_rec');
        Observer.Observe('rows', Rows());
        Observer.Expect('open_rec', '[A/20000/second]');
        Observer.Expect('docno', 'A');
        Observer.Expect('descr', 'second');
        Observer.Expect('pre_rec', '[A/20000/typed] filters=[] count=3 temporary=No');
        Observer.Expect('dataitem_rec', '[A/20000/typed]');
        Observer.Expect('post_rec', '[A/20000/typed]');
        Observer.Expect('proc_rec', '[A/20000/typed]');
        Observer.Expect('rows', 'A/10000/first;A/20000/typed;B/10000/other;');
        Observer.Verify();
    end;

    [Test]
    procedure RS_RequestPageRec_ReadInReportTriggers_WithoutRequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.RunModal(Report::"LT RS RP Rec In Report", false, false);
        ObserveSeen(Observer, 'open_rec,pre_rec,dataitem_rec,post_rec,proc_rec');
        Observer.Observe('rows', Rows());
        Observer.Expect('open_rec', '<none>');
        Observer.Expect('pre_rec', '[/0/] filters=[] count=3 temporary=No');
        Observer.Expect('dataitem_rec', '[/0/]');
        Observer.Expect('post_rec', '[/0/]');
        Observer.Expect('proc_rec', '[/0/]');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;B/10000/other;');
        Observer.Verify();
    end;

    [Test]
    procedure RS_RequestPageRec_ReadInOnInitReport_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        asserterror Report.RunModal(Report::"LT RS RP Rec In Init", false, false);
        Observer.Observe('error', GetLastErrorText() + '|' + GetLastErrorCode());
        ObserveSeen(Observer, 'init_before,init_rec,init_after');
        Observer.Expect('error', 'You cannot call the RequestPage from the OnInitReport Trigger in Report ID "88566" because the RequestPage is not yet initialized.|ReportRequestPageNotInitialized');
        Observer.Expect('init_before', 'reached');
        Observer.Expect('init_rec', '<none>');
        Observer.Expect('init_after', '<none>');
        Observer.Verify();
    end;
}
