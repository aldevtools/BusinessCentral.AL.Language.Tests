// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-execute-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Temp Blob (System Application); own log and manual subscriber codeunits 96790 and 96791 (ReportEventsMoreCallFormsFixtures.al);
//   report "LT V Report A" (RDLC layout) from events/platform-triggers/PeVFixtures.al;
//   table "Probe Rep Parent" (text/TestReportSaveAsDatasetContracts.al); report "LT AM Word Rpt" (reports/layouts-saveas, a Word layout);
//   own codeunit 96630.
// Probe: from the code-sweep issues al-runner 7634 and 7608 (cell d): which Reporting Triggers events the call forms raise that
//   events/platform-triggers/PeVTests.al does not pin, and the RecordRef SubstituteReport gets. The expected values are what the corpus CI legs (BC 27.5, 28.5, 29.0) returned.
// Area (Xml only, so the Linux tier renders nothing):
//   - Report.Execute(Number, '', RecordRef) and Report.Execute(Number, Parameters, RecordRef): SubstituteReport's RunMode, RequestPageXml and
//     RecordRef.Number, then the events raised;
//   - the variable form ReportVariable.SaveAs(Parameters, Xml, OutStream) with the parameters RunRequestPage returned;
//   - Report.SaveAs Xml of a report whose default layout is Word.
// BC versions: 27.5, 28.5, 29.0 (to be measured by the corpus CI)

codeunit 96630 "LT REV More Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT REV Log";
        L: Codeunit "LT PnH Ext Log";
        Helper: Codeunit "LT PnH Helper";

    local procedure Seed()
    var
        Parent: Record "Probe Rep Parent";
    begin
        Parent.DeleteAll();
        Parent.Id := 1;
        Parent.Name := 'one';
        Parent.Insert();
        Parent.Id := 2;
        Parent.Name := 'two';
        Parent.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryCall(Which: Text; Parameters: Text)
    var
        Rep: Report "LT V Report A";
        Parent: Record "Probe Rep Parent";
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Parent.SetRange(Id, 1);
        RecRef.GetTable(Parent);
        case Which of
            'execute static empty recref':
                Report.Execute(Report::"LT V Report A", '', RecRef);
            'execute static params recref':
                Report.Execute(Report::"LT V Report A", Parameters, RecRef);
            'saveas var params xml':
                Rep.SaveAs(Parameters, ReportFormat::Xml, OutStr);
            'saveas static word layout xml':
                Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Xml, OutStr);
        end;
    end;

    local procedure CallCase(var Observer: Codeunit "Probe Observer"; Which: Text; Parameters: Text)
    var
        ArgSubs: Codeunit "LT REV Subs";
        Ok: Boolean;
    begin
        BindSubscription(ArgSubs);
        Log.Start();
        Log.SetValue('pwcollect', 'yes');
        ClearLastError();
        Ok := TryCall(Which, Parameters);
        Observer.Observe(Which + ' ok', Format(Ok));
        if not Ok then
            Observer.ObserveError(Which);
        Observer.Observe(Which + ' args', Log.GetValue('pwargs'));
        Observer.Observe(Which + ' events', Log.Take());
        Log.Stop();
        UnbindSubscription(ArgSubs);
    end;

    [Test]
    [HandlerFunctions('RequestPageA')]
    procedure REV_Execute_WithRecordRef_SubstituteArgsAndEvents()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT V Report A");
        CallCase(Observer, 'execute static empty recref', '');
        CallCase(Observer, 'execute static params recref', Parameters);
        Observer.Expect('execute static empty recref ok', 'Yes');
        Observer.Expect('execute static empty recref args', 'Sub(Execute,xmlLen>0=No,xmlHasDataItem=No,xmlHasPrefix=No,recNo=68300);Ready(keys=filterviews,version,objectname,objectid,documenttype,invokedby,invokeddatetime,companyname,printername,duplex,color,defaultcopies,papertray,intent,layoutmodel,layoutname,layoutmimetype,layoutapplicationid,reportrunid, documenttype=application/pdf head=%PDF-1.3);');
        Observer.Expect('execute static empty recref events', 'SubstituteReport(69860,Execute,in=-1);SelectReportLayoutCode(69860,in=/None/No);HasCustomLayout(Report,69860,in=None);SelectedBuiltinLayoutType(69860,in=None);GetPrinterName(69860,in=);GetPaperTrayForReport(69860,in=0/0/0);ApplicationReportMergeStrategy(69860,Rdlc,in=No);SetupPrinters(in=0);OnDocumentReady(69860,in=No);OnDocumentDownload(69860,in=No);');
        Observer.Expect('execute static params recref ok', 'Yes');
        Observer.Expect('execute static params recref args', 'Sub(Execute,xmlLen>0=Yes,xmlHasDataItem=Yes,xmlHasPrefix=Yes,recNo=68300);Ready(keys=filterviews,version,objectname,objectid,documenttype,invokedby,invokeddatetime,companyname,printername,duplex,color,defaultcopies,papertray,intent,layoutmodel,layoutname,layoutmimetype,layoutapplicationid,reportrunid, documenttype=application/pdf head=%PDF-1.3);');
        Observer.Expect('execute static params recref events', 'SubstituteReport(69860,Execute,in=-1);SelectReportLayoutCode(69860,in=/None/No);HasCustomLayout(Report,69860,in=None);SelectedBuiltinLayoutType(69860,in=None);GetPrinterName(69860,in=);GetPaperTrayForReport(69860,in=0/0/0);ApplicationReportMergeStrategy(69860,Rdlc,in=No);SetupPrinters(in=0);OnDocumentReady(69860,in=No);OnDocumentDownload(69860,in=No);');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestPageA')]
    procedure REV_SaveAs_VariableWithParameters_AndWordLayoutXml()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT V Report A");
        CallCase(Observer, 'saveas var params xml', Parameters);
        CallCase(Observer, 'saveas static word layout xml', '');
        Observer.Expect('saveas var params xml ok', 'Yes');
        Observer.Expect('saveas var params xml args', 'Ready(keys=filterviews,version,objectname,objectid,documenttype,invokedby,invokeddatetime,companyname,printername,duplex,color,defaultcopies,papertray,intent,layoutmodel,layoutname,layoutmimetype,layoutapplicationid,reportrunid, documenttype=text/xml head=Ù‹<?xml version="1.0" standalone="yes"?);');
        Observer.Expect('saveas var params xml events', 'OnDocumentReady(69860,in=No);');
        Observer.Expect('saveas static word layout xml ok', 'Yes');
        Observer.Expect('saveas static word layout xml args', 'Sub(SaveAs,xmlLen>0=No,xmlHasDataItem=No,xmlHasPrefix=No,recNo=0);Ready(keys=filterviews,version,objectname,objectid,documenttype,invokedby,invokeddatetime,companyname,printername,duplex,color,defaultcopies,papertray,intent,layoutmodel,layoutname,layoutmimetype,layoutapplicationid,reportrunid, documenttype=text/xml head=Ù‹<?xml version="1.0" standalone="yes"?);');
        Observer.Expect('saveas static word layout xml events', 'SubstituteReport(79251,SaveAs,in=-1);OnDocumentReady(79251,in=No);');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RequestPageA(var Request: TestRequestPage "LT V Report A")
    begin
        Request.OK().Invoke();
    end;

    local procedure Start()
    begin
        Helper.Seed();
        L.Take();
        L.SetMode('');
    end;

    [Test]
    procedure One_Extension_FullOrder_Execute_And_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start();
        Report.Execute(Report::"LT PnH ExtBase", '');
        Observer.Observe('execute', L.Take());
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('saveas', Format(Report.SaveAs(Report::"LT PnH ExtBase", '', ReportFormat::Xml, OutS)));
        Observer.Observe('saveas log', L.Take());
        Observer.Expect('execute', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;base row 2;ext after get 2;base child pre;base child 12;base child post;ext child pre;ext child 12;ext child post;ext before get 3;base row 3;ext after get 3;base child pre;base child 13;base child post;ext child pre;ext child 13;ext child post;ext before post;base row post;ext after post;base post;ext post global=1;');
        Observer.Expect('saveas', 'No');
        Observer.Expect('saveas log', 'base init;');
        Observer.Verify();
    end;
}
