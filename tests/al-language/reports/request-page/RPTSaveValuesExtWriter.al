// What a report variable's next run starts from, when code, a builtin, a by-reference argument, RunRequestPage or SaveAs worked on the variable after an
// earlier run stored other request page values (SaveValues = true). The fields of the report and those of its extension are read in the same test.
// Fixtures used: the objects of RPTSaveValuesExtFixtures.al (87772, 87773, 87981 to 87986, 87993, 88004 to 88007), Probe Observer (codeunit 69160), Temp Blob (System Application).
codeunit 87981 "RPT SVX Writer Tests"
{
    // local object: each test commits, and runs the reports of this topic.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVX Writer Log";
        CloseBy: Option OK,Cancel,NoAction,Raise,SaveAsXml;
        DoSet: Boolean;
        CancelNext: Boolean;
        SetText: Text[30];
        SetBaseText: Text[30];
        SetFlag: Boolean;
        ShapeName: Text;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Write_RequestPage_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RequestPageOfCaller(Rep, 'page', false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure RequestPage_Write_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        RequestPageOfCaller(Rep, 'page', false);
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure RequestPage_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        RequestPageOfCaller(Rep, 'page', false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure RequestPageSets_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        RequestPageOfCaller(Rep, 'page', true);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Write_RequestPageSets_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RequestPageOfCaller(Rep, 'page', true);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure RequestPageSets_Write_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        RequestPageOfCaller(Rep, 'page', true);
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Write_RequestPageCancelled_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        CancelNext := true;
        RequestPageOfCaller(Rep, 'page', false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('page parameters', 'false');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Write_RequestPage_RunWithoutPage()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RequestPageOfCaller(Rep, 'page', false);
        Rep.UseRequestPage(false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure RunWithoutPage()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.UseRequestPage(false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Write_RunWithoutPage()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        Rep.UseRequestPage(false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure StaticRunWithoutPage()
    begin
        SeedCaller();
        Prepare(CloseBy::OK, false, 'run');
        Report.RunModal(Report::"RPT SVX WCaller", false);
        Obs.Observe('run log', Log.Take());
        LaterCaller();
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure BuiltinReads_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Obs.Observe('has', Format(Rep.BaseHas('q'), 0, 9) + ' ' + Format(Rep.ExtHas('q'), 0, 9));
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('has', 'false false');
        Obs.Expect('run shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure ByVarRead_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Obs.Observe('read', Format(Rep.BaseByVarRead(), 0, 9) + ' ' + Format(Rep.ExtByVarRead(), 0, 9));
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('read', 'true true');
        Obs.Expect('run shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure ByVarSame_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.BaseByVarSame();
        Rep.ExtByVarSame();
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure ByVarWrite_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.BaseByVarWrite('bcaller', false);
        Rep.ExtByVarWrite('caller', false);
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Expect('later shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure EvaluateSame_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Obs.Observe('evaluate', Format(Rep.BaseEvaluate('false'), 0, 9) + ' ' + Format(Rep.ExtEvaluate('false'), 0, 9));
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('evaluate', 'true true');
        Obs.Expect('run shown', 'base=bstored baseflag=No text=stored flag=No');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=false;ext OnPreReport text=stored flag=false;');
        Obs.Expect('later shown', 'base=bstored baseflag=No text=stored flag=No');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure EvaluateFails_RunModal()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Obs.Observe('evaluate', Format(Rep.BaseEvaluate('q'), 0, 9) + ' ' + Format(Rep.ExtEvaluate('q'), 0, 9));
        RunCaller(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('evaluate', 'false false');
        Obs.Expect('run shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('run RunModal', 'returned');
        Obs.Expect('run log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure SaveAs_RunModal()
    var
        Rep: Report "RPT SVX WData";
    begin
        SeedData();
        SaveData(Rep);
        RunData(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('SaveAs', 'true');
        Obs.Expect('SaveAs error|text', '');
        Obs.Expect('SaveAs error|code', '');
        Obs.Expect('SaveAs log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure SaveAs_Write_RunModal()
    var
        Rep: Report "RPT SVX WData";
    begin
        SeedData();
        SaveData(Rep);
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RunData(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('SaveAs', 'true');
        Obs.Expect('SaveAs error|text', '');
        Obs.Expect('SaveAs error|code', '');
        Obs.Expect('SaveAs log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Write_SaveAs_RunModal()
    var
        Rep: Report "RPT SVX WData";
    begin
        SeedData();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        SaveData(Rep);
        RunData(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('SaveAs', 'true');
        Obs.Expect('SaveAs error|text', '');
        Obs.Expect('SaveAs error|code', '');
        Obs.Expect('SaveAs log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Expect('run error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('run error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('run log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Write_RequestPage_SaveAs()
    var
        Rep: Report "RPT SVX WData";
    begin
        SeedData();
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        RequestPageOfData(Rep, 'page', false);
        SaveData(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('SaveAs', 'false');
        Obs.Expect('SaveAs error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('SaveAs error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('SaveAs log', '');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure RequestPageSets_SaveAs()
    var
        Rep: Report "RPT SVX WData";
    begin
        SeedData();
        RequestPageOfData(Rep, 'page', true);
        SaveData(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('page parameters', 'true');
        Obs.Expect('page log', '');
        Obs.Expect('SaveAs', 'false');
        Obs.Expect('SaveAs error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('SaveAs error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('SaveAs log', '');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure BuiltinReads_SaveAs()
    var
        Rep: Report "RPT SVX WData";
    begin
        SeedData();
        Obs.Observe('has', Format(Rep.BaseHas('q'), 0, 9) + ' ' + Format(Rep.ExtHas('q'), 0, 9));
        SaveData(Rep);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('has', 'false false');
        Obs.Expect('SaveAs', 'true');
        Obs.Expect('SaveAs error|text', '');
        Obs.Expect('SaveAs error|code', '');
        Obs.Expect('SaveAs log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure StaticSaveAs()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        SeedData();
        Prepare(CloseBy::Cancel, false, 'save');
        TempBlob.CreateOutStream(OutStr);
        Obs.Observe('SaveAs', Format(Report.SaveAs(Report::"RPT SVX WData", '', ReportFormat::Xml, OutStr), 0, 9));
        Obs.ObserveError('SaveAs error');
        Obs.Observe('SaveAs log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('SaveAs', 'true');
        Obs.Expect('SaveAs error|text', '');
        Obs.Expect('SaveAs error|code', '');
        Obs.Expect('SaveAs log', 'base OnPreReport text= flag=false;ext OnPreReport text= flag=false;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('LabelHandler')]
    procedure NoVariable_OK()
    begin
        Prepare(CloseBy::OK, true, 'seed');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::OK, true, 'shape');
        SetBaseText := 'bnew';
        Outcome(TryRunLabel());
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, false, 'next');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Expect('shape RunModal', 'returned');
        Obs.Expect('shape log', 'base OnPreReport text=bnew;ext OnPreReport;');
        Obs.Expect('next shown', 'base=bnew info=2030-02-01');
        Obs.Expect('next log', 'base OnPreReport text=bnew;ext OnPreReport;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('LabelHandler')]
    procedure NoVariable_Cancel()
    begin
        Prepare(CloseBy::OK, true, 'seed');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::Cancel, true, 'shape');
        SetBaseText := 'bnew';
        Outcome(TryRunLabel());
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, false, 'next');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Expect('shape RunModal', 'returned');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bstored info=2030-02-01');
        Obs.Expect('next log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('LabelHandler')]
    procedure NoVariable_HandlerError()
    begin
        Prepare(CloseBy::OK, true, 'seed');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::Raise, true, 'shape');
        SetBaseText := 'bnew';
        Outcome(TryRunLabel());
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, false, 'next');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bstored info=2030-02-01');
        Obs.Expect('next log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('LabelHandler')]
    procedure NoVariable_NoAction()
    begin
        Prepare(CloseBy::OK, true, 'seed');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::NoAction, true, 'shape');
        SetBaseText := 'bnew';
        Outcome(TryRunLabel());
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, false, 'next');
        Report.RunModal(Report::"RPT SVX Label");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Expect('shape RunModal', 'returned');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bstored info=2030-02-01');
        Obs.Expect('next log', 'base OnPreReport text=bstored;ext OnPreReport;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,PlainDataHandler')]
    procedure Plain_AfterRunRequestPage()
    begin
        Plain('RequestPage,RunModal,RunModal');
        Plain('RequestPage,Run,Run');
        Plain('RequestPage,RequestPage');
        Plain('RequestPage,Execute');
        PlainData('RequestPage,SaveAs');
        Obs.Expect('RequestPage,RunModal,RunModal', 'RequestPage parameters=true log=init;page marker=set; marker=set # RunModal error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # RunModal returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('RequestPage,Run,Run', 'RequestPage parameters=true log=init;page marker=set; marker=set # Run error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # Run returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('RequestPage,RequestPage', 'RequestPage parameters=true log=init;page marker=set; marker=set # RequestPage error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('RequestPage,Execute', 'RequestPage parameters=true log=init;page marker=set; marker=set # Execute error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('RequestPage,SaveAs', 'RequestPage parameters=true log=init;page marker=set; marker=set # SaveAs false The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainDataHandler')]
    procedure Plain_AfterSaveAs()
    begin
        PlainData('SaveAs,RunModal');
        PlainData('SaveAs,Run');
        PlainData('SaveAs,RequestPage');
        PlainData('SaveAs,Execute');
        PlainData('SaveAs,Clear,RequestPage');
        Obs.Expect('SaveAs,RunModal', 'SaveAs true log=init;pre marker=set; marker=set # RunModal error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # ');
        Obs.Expect('SaveAs,Run', 'SaveAs true log=init;pre marker=set; marker=set # Run error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # ');
        Obs.Expect('SaveAs,RequestPage', 'SaveAs true log=init;pre marker=set; marker=set # RequestPage error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('SaveAs,Execute', 'SaveAs true log=init;pre marker=set; marker=set # Execute error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('SaveAs,Clear,RequestPage', 'SaveAs true log=init;pre marker=set; marker=set # Clear returned log= marker= # RequestPage parameters=true log=init;page marker=; marker= # ');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,PlainDataHandler')]
    procedure Plain_AfterARun()
    begin
        Plain('RunModal,RunModal');
        Plain('RunModal,Run');
        Plain('RunModal,Execute');
        Plain('Run,RunModal');
        Plain('Execute,RunModal');
        Plain('Execute,Run');
        Plain('Execute,RequestPage');
        PlainData('Execute,SaveAs');
        PlainData('RunModal,SaveAs');
        PlainData('Run,SaveAs');
        // Not in this test: 'SaveAs,SaveAs'. Its result was never written down.
        Obs.Expect('RunModal,RunModal', 'RunModal returned log=init;page marker=set;pre marker=set; marker=set # RunModal error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # ');
        Obs.Expect('RunModal,Run', 'RunModal returned log=init;page marker=set;pre marker=set; marker=set # Run error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # ');
        Obs.Expect('RunModal,Execute', 'RunModal returned log=init;page marker=set;pre marker=set; marker=set # Execute error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('Run,RunModal', 'Run returned log=init;page marker=set;pre marker=set; marker= # RunModal returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('Execute,RunModal', 'Execute returned log=init;pre marker=set; marker=set # RunModal error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # ');
        Obs.Expect('Execute,Run', 'Execute returned log=init;pre marker=set; marker=set # Run error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # ');
        Obs.Expect('Execute,RequestPage', 'Execute returned log=init;pre marker=set; marker=set # RequestPage error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('Execute,SaveAs', 'Execute error Report 87984 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=init; marker=set # SaveAs false The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('RunModal,SaveAs', 'RunModal returned log=init;page marker=set;pre marker=set; marker=set # SaveAs false The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker=set # ');
        Obs.Expect('Run,SaveAs', 'Run returned log=init;page marker=set;pre marker=set; marker= # SaveAs true log=init;pre marker=; marker= # ');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,PlainDataHandler')]
    procedure Plain_ClearBetween()
    begin
        Plain('RequestPage,Clear,RunModal');
        Plain('RequestPage,Clear,Run');
        Plain('RequestPage,RunModal,Clear,RunModal');
        Plain('RunModal,Clear,RunModal');
        PlainData('RequestPage,Clear,SaveAs');
        Obs.Expect('RequestPage,Clear,RunModal', 'RequestPage parameters=true log=init;page marker=set; marker=set # Clear returned log= marker= # RunModal returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('RequestPage,Clear,Run', 'RequestPage parameters=true log=init;page marker=set; marker=set # Clear returned log= marker= # Run returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('RequestPage,RunModal,Clear,RunModal', 'RequestPage parameters=true log=init;page marker=set; marker=set # RunModal error The object has been run. Use the function CLEAR(Report).|ObjectHasAlreadyBeenRun log= marker= # Clear returned log=init; marker= # RunModal returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('RunModal,Clear,RunModal', 'RunModal returned log=init;page marker=set;pre marker=set; marker=set # Clear returned log= marker= # RunModal returned log=init;page marker=;pre marker=; marker= # ');
        Obs.Expect('RequestPage,Clear,SaveAs', 'RequestPage parameters=true log=init;page marker=set; marker=set # Clear returned log= marker= # SaveAs true log=init;pre marker=; marker= # ');
        Obs.Verify();
    end;

    // Execute with empty parameters, on a variable and static, after a run that stored other values.
    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure ExecuteWithoutParameters()
    var
        Rep: Report "RPT SVX WCaller";
        Written: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Rep.Execute('');
        Obs.Observe('variable log', Log.Take());
        Report.Execute(Report::"RPT SVX WCaller", '');
        Obs.Observe('static log', Log.Take());
        Written.SetBase('bcaller', false);
        Written.SetExt('caller', false);
        Written.Execute('');
        Obs.Observe('written log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('variable log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('static log', 'base OnPreReport text= flag=false;ext OnPreReport text= flag=false;');
        Obs.Expect('written log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Verify();
    end;

    // Other forms of SaveAs and Execute after a run that stored other values: another format, and a RecordRef.
    [Test]
    [HandlerFunctions('DataHandler')]
    procedure SaveAsAndExecute_OtherForms()
    begin
        SeedData();
        OtherForm('variable SaveAs Pdf');
        OtherForm('variable SaveAs Excel');
        OtherForm('variable SaveAs Xml RecordRef');
        OtherForm('static SaveAs Pdf');
        OtherForm('static SaveAs Xml RecordRef');
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('variable SaveAs Pdf', 'false log=');
        Obs.Expect('variable SaveAs Excel', 'false log=');
        Obs.Expect('variable SaveAs Xml RecordRef', 'true log=base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('static SaveAs Pdf', 'false log=');
        Obs.Expect('static SaveAs Xml RecordRef', 'true log=base OnPreReport text= flag=false;ext OnPreReport text= flag=false;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Execute_WithRecordRef()
    var
        Row: Record Integer;
        RowRef: RecordRef;
        Rep: Report "RPT SVX WCaller";
    begin
        SeedCaller();
        Row.SetRange(Number, 1);
        RowRef.GetTable(Row);
        Rep.Execute('', RowRef);
        Obs.Observe('variable log', Log.Take());
        Report.Execute(Report::"RPT SVX WCaller", '', RowRef);
        Obs.Observe('static log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('variable log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('static log', 'base OnPreReport text= flag=false;ext OnPreReport text= flag=false;');
        Obs.Verify();
    end;

    // The filter of a data item, in runs without the request page after a run that stored it.
    [Test]
    [HandlerFunctions('FilterHandler')]
    procedure StoredFilter_WithoutPage()
    var
        Rep: Report "RPT SVX Filter";
        Viewed: Report "RPT SVX Filter";
        Executed: Report "RPT SVX Filter";
        Row: Record Integer;
    begin
        Prepare(CloseBy::OK, true, 'seed');
        Report.RunModal(Report::"RPT SVX Filter");
        Obs.Observe('seed log', Log.Take());
        Commit();
        Report.RunModal(Report::"RPT SVX Filter", false);
        Obs.Observe('static log', Log.Take());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Obs.Observe('variable log', Log.Take());
        Commit();
        Row.SetRange(Number, 4);
        Viewed.SetTableView(Row);
        Viewed.UseRequestPage(false);
        Viewed.RunModal();
        Obs.Observe('viewed log', Log.Take());
        Commit();
        Executed.Execute('');
        Obs.Observe('variable Execute log', Log.Take());
        Commit();
        Report.Execute(Report::"RPT SVX Filter", '');
        Obs.Observe('static Execute log', Log.Take());
        Obs.Expect('seed log', 'ext flag=true;row filter=2..3;row 2;row 3;');
        Obs.Expect('static log', 'ext flag=true;row filter=2..3;row 2;row 3;');
        Obs.Expect('variable log', 'ext flag=true;row filter=2..3;row 2;row 3;');
        Obs.Expect('viewed log', 'ext flag=true;row filter=4;row 4;');
        Obs.Expect('variable Execute log', 'ext flag=true;row filter=2..3;row 2;row 3;');
        Obs.Expect('static Execute log', 'ext flag=false;row filter=;row 1;row 2;row 3;row 4;row 5;');
        Obs.Verify();
    end;

    local procedure OtherForm(Form: Text)
    var
        Answer: Text;
    begin
        Prepare(CloseBy::Cancel, false, Form);
        if not TryOtherForm(Form, Answer) then
            Answer := 'error ' + GetLastErrorText();
        Obs.Observe(Form, Answer + ' log=' + Log.Take());
    end;

    [TryFunction]
    local procedure TryOtherForm(Form: Text; var Answer: Text)
    var
        Rep: Report "RPT SVX WData";
        Row: Record Integer;
        RowRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Row.SetRange(Number, 1);
        RowRef.GetTable(Row);
        case Form of
            'variable SaveAs Pdf':
                Answer := Format(Rep.SaveAs('', ReportFormat::Pdf, OutStr), 0, 9);
            'variable SaveAs Excel':
                Answer := Format(Rep.SaveAs('', ReportFormat::Excel, OutStr), 0, 9);
            'variable SaveAs Xml RecordRef':
                Answer := Format(Rep.SaveAs('', ReportFormat::Xml, OutStr, RowRef), 0, 9);
            'static SaveAs Pdf':
                Answer := Format(Report.SaveAs(Report::"RPT SVX WData", '', ReportFormat::Pdf, OutStr), 0, 9);
            'static SaveAs Xml RecordRef':
                Answer := Format(Report.SaveAs(Report::"RPT SVX WData", '', ReportFormat::Xml, OutStr, RowRef), 0, 9);
        end;
    end;

    // What a report variable holds from its first use on, with an extension.
    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Ext_StoreBetweenGetterAndRun()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        StoreCaller('stored', true);
        Obs.Observe('read', Format(Rep.BaseByVarRead(), 0, 9) + ' ' + Format(Rep.ExtByVarRead(), 0, 9));
        StoreCaller('other', false);
        Obs.Observe('read again', Format(Rep.BaseByVarRead(), 0, 9) + ' ' + Format(Rep.ExtByVarRead(), 0, 9));
        Prepare(CloseBy::OK, false, 'run');
        Rep.RunModal();
        Obs.Expect('read', 'true true');
        Obs.Expect('read again', 'true true');
        Obs.Expect('run shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Ext_StoreBetweenExtWriteAndRun()
    var
        Rep: Report "RPT SVX WCaller";
    begin
        StoreCaller('stored', true);
        Rep.SetExt('caller', true);
        StoreCaller('other', false);
        Prepare(CloseBy::OK, false, 'run');
        Rep.RunModal();
        Obs.Expect('run shown', 'base=bstored baseflag=Yes text=caller flag=Yes');
        Obs.Verify();
    end;

    local procedure SeedCaller()
    begin
        Prepare(CloseBy::OK, true, 'seed');
        Report.RunModal(Report::"RPT SVX WCaller");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::OK, false, 'run');
    end;

    // The request page of report 87776 has no OK in a run, so its values are stored by SaveAsXml.
    local procedure SeedData()
    begin
        Prepare(CloseBy::SaveAsXml, true, 'seed');
        Report.RunModal(Report::"RPT SVX WData");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::OK, false, 'run');
    end;

    local procedure RequestPageOfCaller(var Rep: Report "RPT SVX WCaller"; NewShapeName: Text; NewDoSet: Boolean)
    var
        Parameters: Text;
    begin
        PrepareRequestPage(NewShapeName, NewDoSet);
        Parameters := Rep.RunRequestPage();
        Obs.Observe(NewShapeName + ' parameters', Format(Parameters <> '', 0, 9));
        Obs.Observe(NewShapeName + ' log', Log.Take());
    end;

    local procedure RequestPageOfData(var Rep: Report "RPT SVX WData"; NewShapeName: Text; NewDoSet: Boolean)
    var
        Parameters: Text;
    begin
        PrepareRequestPage(NewShapeName, NewDoSet);
        Parameters := Rep.RunRequestPage();
        Obs.Observe(NewShapeName + ' parameters', Format(Parameters <> '', 0, 9));
        Obs.Observe(NewShapeName + ' log', Log.Take());
    end;

    local procedure PrepareRequestPage(NewShapeName: Text; NewDoSet: Boolean)
    begin
        if CancelNext then
            Prepare(CloseBy::Cancel, NewDoSet, NewShapeName)
        else
            Prepare(CloseBy::OK, NewDoSet, NewShapeName);
        CancelNext := false;
        SetText := 'page';
        SetBaseText := 'bpage';
        SetFlag := false;
    end;

    local procedure RunCaller(var Rep: Report "RPT SVX WCaller")
    begin
        Prepare(CloseBy::OK, false, 'run');
        Outcome(TryRunCaller(Rep));
        Obs.Observe('run log', Log.Take());
        LaterCaller();
    end;

    [TryFunction]
    local procedure TryRunCaller(var Rep: Report "RPT SVX WCaller")
    begin
        Rep.RunModal();
    end;

    local procedure LaterCaller()
    begin
        Prepare(CloseBy::Cancel, false, 'later');
        Report.RunModal(Report::"RPT SVX WCaller");
    end;

    local procedure RunData(var Rep: Report "RPT SVX WData")
    begin
        Prepare(CloseBy::SaveAsXml, false, 'run');
        Outcome(TryRunData(Rep));
        Obs.Observe('run log', Log.Take());
        Prepare(CloseBy::Cancel, false, 'later');
        Report.RunModal(Report::"RPT SVX WData");
    end;

    [TryFunction]
    local procedure TryRunData(var Rep: Report "RPT SVX WData")
    begin
        Rep.RunModal();
    end;

    local procedure SaveData(var Rep: Report "RPT SVX WData")
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Prepare(CloseBy::Cancel, false, 'save');
        TempBlob.CreateOutStream(OutStr);
        Obs.Observe('SaveAs', Format(Rep.SaveAs('', ReportFormat::Xml, OutStr), 0, 9));
        Obs.ObserveError('SaveAs error');
        Obs.Observe('SaveAs log', Log.Take());
    end;

    [TryFunction]
    local procedure TryRunLabel()
    begin
        Report.RunModal(Report::"RPT SVX Label");
    end;

    local procedure Outcome(Ok: Boolean)
    begin
        if Ok then
            Obs.Observe(ShapeName + ' RunModal', 'returned')
        else
            Obs.ObserveError(ShapeName + ' error');
    end;

    // One variable of a report without SaveValues gets the calls one after the other: what each answers, what runs, and what the variable holds after it.
    local procedure Plain(Calls: Text)
    var
        Rep: Report "RPT SVX Plain";
        Call: Text;
        Seen: Text;
        Answer: Text;
    begin
        Prepare(CloseBy::OK, false, Calls);
        Rep.SetMarker('set');
        foreach Call in Calls.Split(',') do begin
            ClearLastError();
            Answer := 'returned';
            if Call = 'Clear' then
                Clear(Rep)
            else
                if not TryPlain(Rep, Call, Answer) then
                    Answer := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
            Seen += Call + ' ' + Answer + ' log=' + Log.Take() + ' marker=' + Rep.GetMarker() + ' # ';
        end;
        Obs.Observe(Calls, Seen);
    end;

    [TryFunction]
    local procedure TryPlain(var Rep: Report "RPT SVX Plain"; Call: Text; var Answer: Text)
    begin
        case Call of
            'RunModal':
                Rep.RunModal();
            'Run':
                Rep.Run();
            'Execute':
                Rep.Execute('');
            'RequestPage':
                Answer := 'parameters=' + Format(Rep.RunRequestPage() <> '', 0, 9);
        end;
    end;

    local procedure PlainData(Calls: Text)
    var
        Rep: Report "RPT SVX Plain Data";
        Call: Text;
        Seen: Text;
        Answer: Text;
    begin
        Prepare(CloseBy::OK, false, Calls);
        Rep.SetMarker('set');
        foreach Call in Calls.Split(',') do begin
            ClearLastError();
            Answer := 'returned';
            if Call = 'Clear' then
                Clear(Rep)
            else
                if not TryPlainData(Rep, Call, Answer) then
                    Answer := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
            Seen += Call + ' ' + Answer + ' log=' + Log.Take() + ' marker=' + Rep.GetMarker() + ' # ';
        end;
        Obs.Observe(Calls, Seen);
    end;

    [TryFunction]
    local procedure TryPlainData(var Rep: Report "RPT SVX Plain Data"; Call: Text; var Answer: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        // A run of a report with a layout has no OK action.
        if Call in ['RunModal', 'Run'] then
            CloseBy := CloseBy::SaveAsXml
        else
            CloseBy := CloseBy::OK;
        case Call of
            'RunModal':
                Rep.RunModal();
            'Run':
                Rep.Run();
            'Execute':
                Rep.Execute('');
            'RequestPage':
                Answer := 'parameters=' + Format(Rep.RunRequestPage() <> '', 0, 9);
            'SaveAs':
                begin
                    TempBlob.CreateOutStream(OutStr);
                    if Rep.SaveAs('', ReportFormat::Xml, OutStr) then
                        Answer := 'true'
                    else
                        Answer := 'false ' + GetLastErrorText() + '|' + GetLastErrorCode();
                end;
        end;
    end;

    local procedure StoreCaller(NewText: Text[30]; NewFlag: Boolean)
    begin
        Prepare(CloseBy::OK, true, 'store');
        SetText := NewText;
        SetBaseText := CopyStr('b' + NewText, 1, MaxStrLen(SetBaseText));
        SetFlag := NewFlag;
        Report.RunModal(Report::"RPT SVX WCaller");
        Commit();
        Log.Take();
    end;

    local procedure Prepare(NewClose: Option OK,Cancel,NoAction,Raise,SaveAsXml; NewDoSet: Boolean; NewShapeName: Text)
    begin
        Commit();
        ClearLastError();
        Log.Take();
        CloseBy := NewClose;
        DoSet := NewDoSet;
        SetText := 'stored';
        SetBaseText := 'bstored';
        SetFlag := true;
        ShapeName := NewShapeName;
    end;

    [RequestPageHandler]
    procedure CallerHandler(var RP: TestRequestPage "RPT SVX WCaller")
    begin
        if DoSet then begin
            RP.BaseText.SetValue(SetBaseText);
            RP.BaseFlag.SetValue(SetFlag);
            RP.ExtText.SetValue(SetText);
            RP.ExtFlag.SetValue(SetFlag);
        end else
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' baseflag=' + RP.BaseFlag.Value() + ' text=' + RP.ExtText.Value() + ' flag=' + RP.ExtFlag.Value());
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Cancel:
                RP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure DataHandler(var RP: TestRequestPage "RPT SVX WData")
    begin
        if DoSet then begin
            RP.BaseText.SetValue(SetBaseText);
            RP.BaseFlag.SetValue(SetFlag);
            RP.ExtText.SetValue(SetText);
            RP.ExtFlag.SetValue(SetFlag);
        end else
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' baseflag=' + RP.BaseFlag.Value() + ' text=' + RP.ExtText.Value() + ' flag=' + RP.ExtFlag.Value());
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Cancel:
                RP.Cancel().Invoke();
            CloseBy::SaveAsXml:
                RP.SaveAsXml(ShapeName + '-params.xml', ShapeName + '-data.xml');
        end;
    end;

    [RequestPageHandler]
    procedure LabelHandler(var RP: TestRequestPage "RPT SVX Label")
    begin
        if DoSet then
            RP.BaseText.SetValue(SetBaseText)
        else
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' info=' + RP.Info.Value());
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Cancel:
                RP.Cancel().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure PlainHandler(var RP: TestRequestPage "RPT SVX Plain")
    begin
        Log.Add('page marker=' + RP.Marker.Value());
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PlainDataHandler(var RP: TestRequestPage "RPT SVX Plain Data")
    begin
        Log.Add('page marker=' + RP.Marker.Value());
        if CloseBy = CloseBy::SaveAsXml then
            RP.SaveAsXml('plain-params.xml', 'plain-data.xml')
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure FilterHandler(var RP: TestRequestPage "RPT SVX Filter")
    begin
        RP.Row.SetFilter(Number, '2..3');
        RP.ExtFlag.SetValue(true);
        RP.OK().Invoke();
    end;
}
