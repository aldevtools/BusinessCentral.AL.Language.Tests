// A report extension adds request page fields to a report with SaveValues = true. The cells: one close by OK, by an error in the handler and without an action
// for two and three extensions and for an extension on a report of another app; a procedure called on a report variable when nothing is stored yet; and a
// second RunModal on the same report variable.
// Fixtures used: the objects of RPTSaveValuesExtMatrixFixtures.al (87932 to 87948), report 79960 (AL Language XApp A), Probe Observer (codeunit 69160).
codeunit 87949 "RPT SVX Matrix Tests"
{
    // local object: each test commits, and runs the reports of this topic.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVX Matrix Log";
        CloseBy: Option OK,NoAction,Raise;
        SetText: Text[30];
        SetInt: Integer;
        ShapeName: Text;
        InstanceAction: Integer;

    [Test]
    [HandlerFunctions('TwoHandler')]
    procedure Matrix_Two_OK()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::OK, 'new', 2, 'shape');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;');
        Obs.Expect('shape shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11');
        Obs.Expect('shape log', 'base OnPreReport text=bnew;ext A OnPreReport text=newA int=2;ext B OnPreReport text=newB int=12;');
        Obs.Expect('next shown', 'base=bnew textA=newA intA=2 textB=newB intB=12');
        Obs.Expect('next log', 'base OnPreReport text=bnew;ext A OnPreReport text=newA int=2;ext B OnPreReport text=newB int=12;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoHandler')]
    procedure Matrix_Two_HandlerError()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::Raise, 'new', 2, 'shape');
        asserterror Report.RunModal(Report::"RPT SVX Two");
        Obs.ObserveError('shape error');
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;');
        Obs.Expect('shape shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoHandler')]
    procedure Matrix_Two_NoAction()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::NoAction, 'new', 2, 'shape');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"RPT SVX Two");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;');
        Obs.Expect('shape shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Matrix_Three_OK()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::OK, 'new', 2, 'shape');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;ext C OnPreReport text=oldC int=21;');
        Obs.Expect('shape shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11 textC=oldC intC=21');
        Obs.Expect('shape log', 'base OnPreReport text=bnew;ext A OnPreReport text=newA int=2;ext B OnPreReport text=newB int=12;ext C OnPreReport text=newC int=22;');
        Obs.Expect('next shown', 'base=bnew textA=newA intA=2 textB=newB intB=12 textC=newC intC=22');
        Obs.Expect('next log', 'base OnPreReport text=bnew;ext A OnPreReport text=newA int=2;ext B OnPreReport text=newB int=12;ext C OnPreReport text=newC int=22;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Matrix_Three_HandlerError()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::Raise, 'new', 2, 'shape');
        asserterror Report.RunModal(Report::"RPT SVX Three");
        Obs.ObserveError('shape error');
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;ext C OnPreReport text=oldC int=21;');
        Obs.Expect('shape shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11 textC=oldC intC=21');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11 textC=oldC intC=21');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;ext C OnPreReport text=oldC int=21;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Matrix_Three_NoAction()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::NoAction, 'new', 2, 'shape');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"RPT SVX Three");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;ext C OnPreReport text=oldC int=21;');
        Obs.Expect('shape shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11 textC=oldC intC=21');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold textA=oldA intA=1 textB=oldB intB=11 textC=oldC intC=21');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext A OnPreReport text=oldA int=1;ext B OnPreReport text=oldB int=11;ext C OnPreReport text=oldC int=21;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DependencyHandler')]
    procedure Matrix_Dependency_OK()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::OK, 'new', 2, 'shape');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'ext D OnPreReport text=oldD int=1;');
        Obs.Expect('shape shown', 'base=bold textD=oldD intD=1');
        Obs.Expect('shape log', 'ext D OnPreReport text=newD int=2;');
        Obs.Expect('next shown', 'base=bnew textD=newD intD=2');
        Obs.Expect('next log', 'ext D OnPreReport text=newD int=2;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DependencyHandler')]
    procedure Matrix_Dependency_HandlerError()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::Raise, 'new', 2, 'shape');
        asserterror Report.RunModal(Report::"XA SVX Dep");
        Obs.ObserveError('shape error');
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'ext D OnPreReport text=oldD int=1;');
        Obs.Expect('shape shown', 'base=bold textD=oldD intD=1');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold textD=oldD intD=1');
        Obs.Expect('next log', 'ext D OnPreReport text=oldD int=1;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DependencyHandler')]
    procedure Matrix_Dependency_NoAction()
    begin
        Prepare(CloseBy::OK, 'old', 1, 'seed');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('seed log', Log.Take());
        Prepare(CloseBy::NoAction, 'new', 2, 'shape');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('shape log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'next');
        Report.RunModal(Report::"XA SVX Dep");
        Obs.Observe('next log', Log.Take());
        Obs.Expect('seed log', 'ext D OnPreReport text=oldD int=1;');
        Obs.Expect('shape shown', 'base=bold textD=oldD intD=1');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold textD=oldD intD=1');
        Obs.Expect('next log', 'ext D OnPreReport text=oldD int=1;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('FreshRaiseHandler')]
    procedure NothingStored_HandlerError_ThenCaller()
    var
        Rep: Report "RPT SVX Fresh Raise";
    begin
        Prepare(CloseBy::Raise, '', 0, 'first');
        asserterror Report.RunModal(Report::"RPT SVX Fresh Raise");
        Obs.ObserveError('first error');
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'caller');
        Rep.SetQty(5);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Fresh Raise");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('first shown', 'base= textF= intF=0');
        Obs.Expect('first error|text', 'handler stops');
        Obs.Expect('first error|code', 'Dialog');
        Obs.Expect('first log', '');
        Obs.Expect('caller shown', 'base= textF= intF=5');
        Obs.Expect('caller log', 'base OnPreReport text=;ext F OnPreReport text= int=5;');
        Obs.Expect('later shown', 'base= textF= intF=5');
        Obs.Expect('later log', 'base OnPreReport text=;ext F OnPreReport text= int=5;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('FreshNoActionHandler')]
    procedure NothingStored_NoAction_ThenCaller()
    var
        Rep: Report "RPT SVX Fresh NoAction";
    begin
        Prepare(CloseBy::NoAction, '', 0, 'first');
        Report.RunModal(Report::"RPT SVX Fresh NoAction");
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'caller');
        Rep.SetQty(5);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Fresh NoAction");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('first shown', 'base= textF= intF=0');
        Obs.Expect('first log', '');
        Obs.Expect('caller shown', 'base= textF= intF=5');
        Obs.Expect('caller log', 'base OnPreReport text=;ext F OnPreReport text= int=5;');
        Obs.Expect('later shown', 'base= textF= intF=5');
        Obs.Expect('later log', 'base OnPreReport text=;ext F OnPreReport text= int=5;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('FreshCallerHandler')]
    procedure NothingStored_ProcedureThenRunModal()
    var
        Rep: Report "RPT SVX Fresh Caller";
    begin
        Prepare(CloseBy::OK, '', 0, 'caller');
        Rep.SetName('caller');
        Rep.SetQty(5);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Fresh Caller");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('caller shown', 'base= textF=caller intF=5');
        Obs.Expect('caller log', 'base OnPreReport text=;ext F OnPreReport text=caller int=5;');
        Obs.Expect('later shown', 'base= textF=caller intF=5');
        Obs.Expect('later log', 'base OnPreReport text=;ext F OnPreReport text=caller int=5;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterError_ProcedureWrite()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::Raise, '', 0, 'first');
        InstanceAction := 1;
        asserterror Rep.RunModal();
        Obs.ObserveError('first error');
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        Rep.RunModal();
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('first error|text', 'handler stops');
        Obs.Expect('first error|code', 'Dialog');
        Obs.Expect('first log', '');
        Obs.Expect('second shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('second log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Expect('later shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterError_DirectWrite()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::Raise, '', 0, 'first');
        InstanceAction := 2;
        asserterror Rep.RunModal();
        Obs.ObserveError('first error');
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        Rep.RunModal();
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('first error|text', 'handler stops');
        Obs.Expect('first error|code', 'Dialog');
        Obs.Expect('first log', '');
        Obs.Expect('second shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('second log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Expect('later shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterError_TypedValue()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::Raise, '', 0, 'first');
        InstanceAction := 3;
        asserterror Rep.RunModal();
        Obs.ObserveError('first error');
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        Rep.RunModal();
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('first error|text', 'handler stops');
        Obs.Expect('first error|code', 'Dialog');
        Obs.Expect('first log', '');
        Obs.Expect('second shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('second log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Expect('later shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterError_CallerBeforeFirst()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::Raise, '', 0, 'first');
        InstanceAction := 0;
        Rep.SetByCaller('caller');
        asserterror Rep.RunModal();
        Obs.ObserveError('first error');
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        Rep.RunModal();
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=caller trig=1 direct=No note=snote');
        Obs.Expect('first error|text', 'handler stops');
        Obs.Expect('first error|code', 'Dialog');
        Obs.Expect('first log', '');
        Obs.Expect('second shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('second log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Expect('later shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterError_CallerBetween()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::Raise, '', 0, 'first');
        InstanceAction := 1;
        asserterror Rep.RunModal();
        Obs.ObserveError('first error');
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        Rep.SetByCaller('between');
        Rep.RunModal();
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('first error|text', 'handler stops');
        Obs.Expect('first error|code', 'Dialog');
        Obs.Expect('first log', '');
        Obs.Expect('second shown', 'base=bstored text=between trig=1 direct=No note=snote');
        Obs.Expect('second log', 'base OnPreReport text=bstored;ext OnPreReport text=between trig=1 direct=false note=snote hidden=between;');
        Obs.Expect('later shown', 'base=bstored text=between trig=1 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=between trig=1 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterNoAction_ProcedureWrite()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::NoAction, '', 0, 'first');
        InstanceAction := 1;
        Rep.RunModal();
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        asserterror Rep.RunModal();
        Obs.ObserveError('second error');
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'cleared');
        Clear(Rep);
        Rep.RunModal();
        Obs.Observe('cleared log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('first log', '');
        Obs.Expect('second error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('second error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('second log', '');
        Obs.Expect('cleared shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('cleared log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Expect('later shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('InstanceHandler')]
    procedure SameVariable_AfterOk_ProcedureWrite()
    var
        Rep: Report "RPT SVX Instance";
    begin
        InstanceSeed();
        Prepare(CloseBy::OK, '', 0, 'first');
        InstanceAction := 1;
        Rep.RunModal();
        Obs.Observe('first log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'second');
        InstanceAction := 0;
        asserterror Rep.RunModal();
        Obs.ObserveError('second error');
        Obs.Observe('second log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'cleared');
        Clear(Rep);
        Rep.RunModal();
        Obs.Observe('cleared log', Log.Take());
        Prepare(CloseBy::OK, '', 0, 'later');
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('later log', Log.Take());
        Obs.Expect('seed log', 'base OnPreReport text=bstored;ext OnPreReport text=stored trig=1 direct=false note=snote hidden=byproc1;');
        Obs.Expect('first shown', 'base=bstored text=stored trig=1 direct=No note=snote');
        Obs.Expect('first log', 'base OnPreReport text=bstored;ext OnPreReport text=byproc2 trig=2 direct=false note=snote hidden=byproc2;');
        Obs.Expect('second error|text', 'The object has been run. Use the function CLEAR(Report).');
        Obs.Expect('second error|code', 'ObjectHasAlreadyBeenRun');
        Obs.Expect('second log', '');
        Obs.Expect('cleared shown', 'base=bstored text=byproc2 trig=2 direct=No note=snote');
        Obs.Expect('cleared log', 'base OnPreReport text=bstored;ext OnPreReport text=byproc2 trig=2 direct=false note=snote hidden=;');
        Obs.Expect('later shown', 'base=bstored text=byproc2 trig=2 direct=No note=snote');
        Obs.Expect('later log', 'base OnPreReport text=bstored;ext OnPreReport text=byproc2 trig=2 direct=false note=snote hidden=;');
        Obs.Verify();
    end;

    local procedure Prepare(NewClose: Option OK,NoAction,Raise; NewText: Text[30]; NewInt: Integer; NewShapeName: Text)
    begin
        Commit();
        ClearLastError();
        Log.Take();
        CloseBy := NewClose;
        SetText := NewText;
        SetInt := NewInt;
        ShapeName := NewShapeName;
    end;

    local procedure InstanceSeed()
    begin
        Prepare(CloseBy::OK, '', 0, 'seed');
        InstanceAction := 4;
        Report.RunModal(Report::"RPT SVX Instance");
        Obs.Observe('seed log', Log.Take());
    end;

    [RequestPageHandler]
    procedure TwoHandler(var RP: TestRequestPage "RPT SVX Two")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' textA=' + RP.ExtTextA.Value() + ' intA=' + RP.ExtIntA.Value() + ' textB=' + RP.ExtTextB.Value() + ' intB=' + RP.ExtIntB.Value());
        if SetText <> '' then begin
            RP.BaseText.SetValue('b' + SetText);
            RP.ExtTextA.SetValue(SetText + 'A');
            RP.ExtIntA.SetValue(SetInt + 0);
            RP.ExtTextB.SetValue(SetText + 'B');
            RP.ExtIntB.SetValue(SetInt + 10);
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure ThreeHandler(var RP: TestRequestPage "RPT SVX Three")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' textA=' + RP.ExtTextA.Value() + ' intA=' + RP.ExtIntA.Value() + ' textB=' + RP.ExtTextB.Value() + ' intB=' + RP.ExtIntB.Value() + ' textC=' + RP.ExtTextC.Value() + ' intC=' + RP.ExtIntC.Value());
        if SetText <> '' then begin
            RP.BaseText.SetValue('b' + SetText);
            RP.ExtTextA.SetValue(SetText + 'A');
            RP.ExtIntA.SetValue(SetInt + 0);
            RP.ExtTextB.SetValue(SetText + 'B');
            RP.ExtIntB.SetValue(SetInt + 10);
            RP.ExtTextC.SetValue(SetText + 'C');
            RP.ExtIntC.SetValue(SetInt + 20);
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure DependencyHandler(var RP: TestRequestPage "XA SVX Dep")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' textD=' + RP.ExtTextD.Value() + ' intD=' + RP.ExtIntD.Value());
        if SetText <> '' then begin
            RP.BaseText.SetValue('b' + SetText);
            RP.ExtTextD.SetValue(SetText + 'D');
            RP.ExtIntD.SetValue(SetInt + 0);
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure FreshRaiseHandler(var RP: TestRequestPage "RPT SVX Fresh Raise")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' textF=' + RP.ExtTextF.Value() + ' intF=' + RP.ExtIntF.Value());
        if SetText <> '' then begin
            RP.BaseText.SetValue('b' + SetText);
            RP.ExtTextF.SetValue(SetText + 'F');
            RP.ExtIntF.SetValue(SetInt + 0);
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure FreshNoActionHandler(var RP: TestRequestPage "RPT SVX Fresh NoAction")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' textF=' + RP.ExtTextF.Value() + ' intF=' + RP.ExtIntF.Value());
        if SetText <> '' then begin
            RP.BaseText.SetValue('b' + SetText);
            RP.ExtTextF.SetValue(SetText + 'F');
            RP.ExtIntF.SetValue(SetInt + 0);
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure FreshCallerHandler(var RP: TestRequestPage "RPT SVX Fresh Caller")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' textF=' + RP.ExtTextF.Value() + ' intF=' + RP.ExtIntF.Value());
        if SetText <> '' then begin
            RP.BaseText.SetValue('b' + SetText);
            RP.ExtTextF.SetValue(SetText + 'F');
            RP.ExtIntF.SetValue(SetInt + 0);
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure InstanceHandler(var RP: TestRequestPage "RPT SVX Instance")
    begin
        if ShapeName <> 'seed' then
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' text=' + RP.ExtText.Value() + ' trig=' + RP.ExtTrig.Value() +
              ' direct=' + RP.ExtDirect.Value() + ' note=' + RP.ExtNote.Value());
        case InstanceAction of
            1:
                RP.ExtTrig.SetValue(2);
            2:
                RP.ExtDirect.SetValue(true);
            3:
                RP.ExtText.SetValue('typed');
            4:
                begin
                    RP.BaseText.SetValue('bstored');
                    RP.ExtTrig.SetValue(1);
                    RP.ExtText.SetValue('stored');
                    RP.ExtDirect.SetValue(false);
                    RP.ExtNote.SetValue('snote');
                end;
        end;
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;
}
