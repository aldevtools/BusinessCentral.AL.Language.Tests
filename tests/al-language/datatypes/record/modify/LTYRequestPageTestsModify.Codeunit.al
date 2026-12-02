// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), YRequestPage.al (table 75530, reports 75531-75540), RsRequestPageRec.al (reports 88560-88564, 88566)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YRequestPage.al.
// BC versions: 27-29

codeunit 56719 "LT Y Request Page Tests Modify"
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

    // ---- Rec of a request page with SourceTable: Modify and Insert in OnOpenPage, Rec in the report triggers (RsRequestPageRec.al, al-runner issue 5756)

    [RequestPageHandler]
    procedure RsUnpositionedHandler(var RP: TestRequestPage "LT RS RP Modify Unpositioned")
    begin
        Seen.Put('handler', 'shown');
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RsUnpositionedHandler')]
    procedure RS_RequestPageRec_ModifyUnpositioned_InOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.RunModal(Report::"LT RS RP Modify Unpositioned", true, false);
        ObserveSeen(Observer, 'open_rec,modify_bool,handler');
        Observer.Observe('rows', Rows());
        Observer.Expect('open_rec', '[/0] filters=[] count=3 temporary=No table=LT Y Line');
        Observer.Expect('modify_bool', 'No');
        Observer.Expect('handler', 'shown');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;B/10000/other;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RsFoundHandler(var RP: TestRequestPage "LT RS RP Modify Found")
    begin
        Seen.Put('docno', RP.DocNoCtl.Value());
        Seen.Put('descr', RP.DescrCtl.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RsFoundHandler')]
    procedure RS_RequestPageRec_ModifyAndInsert_InOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.RunModal(Report::"LT RS RP Modify Found", true, false);
        ObserveSeen(Observer, 'modify,insert,open_rec,docno,descr');
        Observer.Observe('rows', Rows());
        Observer.Expect('modify', 'Yes');
        Observer.Expect('insert', 'Yes');
        Observer.Expect('open_rec', '[N/1/inserted] count=4');
        Observer.Expect('docno', 'N');
        Observer.Expect('descr', 'inserted');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;B/10000/modified;N/1/inserted;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RsTempHandler(var RP: TestRequestPage "LT RS RP Temp Rec In Report")
    begin
        Seen.Put('docno', RP.DocNoCtl.Value());
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('RsTempHandler')]
    procedure RS_TemporaryRequestPageRec_ModifyInsertAndReportTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.RunModal(Report::"LT RS RP Temp Rec In Report", true, false);
        ObserveSeen(Observer, 'modify,insert,docno,pre_rec');
        Observer.Observe('rows', Rows());
        Observer.Expect('modify', 'error:The LT Y Line does not exist. Identification fields and values: DocNo='''',LineNo=''0''|DB:RecordNotFound');
        Observer.Expect('insert', 'Yes');
        Observer.Expect('docno', 'T');
        Observer.Expect('pre_rec', '[T/1] count=1 temporary=Yes');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;B/10000/other;');
        Observer.Verify();
    end;
}
