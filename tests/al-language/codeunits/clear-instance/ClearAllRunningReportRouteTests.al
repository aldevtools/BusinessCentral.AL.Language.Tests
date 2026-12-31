// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CARM..." objects of ClearAllRunningReportRouteObjects.al
// Probe: al-runner pull request 11990, measured on BC 28.5 first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() while the report variable runs or is called, by site, route, end of the trigger and report shape.
//   In OnPreDataItem, OnAfterGetRecord and the request page's OnQueryClosePage BC raises "The record is not open.", also
//   when the trigger exits or calls CurrReport.Skip. After CurrReport.Quit, in OnInitReport, OnPostReport, a procedure
//   of the report and a report procedure called by a ReportHandler there is no error. The variable is new afterwards.
//   For a static Report.Run or Report.RunModal the variable is not the running report: no error, and the variable is new.
//   "r=" is the report variable's number/temporary rows, "num=" and "rows=" are the store's own.
//   After a finished Run() the variable is new also without ClearAll() (L1_run_Ctl), so a reset is proven by the
//   RunModal, Execute, SaveAs and Print cells, each next to its control without ClearAll() (the "_Ctl" tests).
// Left out, measured on BC 28.5, because each ends in a CLR NullReferenceException that asserterror does not catch:
//   ClearAll() in OnPreReport, in OnPostDataItem, in the request page's OnOpenPage, in OnAfterGetRecord of a data item
//   with a column or of the outer of two nested data items, and in an item trigger that then calls CurrReport.Break.
// Not asserted: CurrReport.Quit in a report procedure (BC raises an internal error), SaveAs Html with this layout.
// Not measured: CurrReport.Skip, Break and Quit on routes other than Run; CurrReport.Skip and Break in request page
//   triggers; a report procedure called while the report runs; a later use of the old temporary record.

codeunit 67030 "CARMRunning Route Tests" implements "CARMClearer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CARMStore";
        Base: Codeunit "CARMBase";

    procedure DoClear()
    begin
        ClearAll();
    end;

    // One trigger or procedure of a report: how it ends, the report's temporary row and the table rows.
    local procedure Site(Rep: Text; Route: Text; At: Text; Ending: Text; WithRows: Boolean; Rows: Integer): Text
    var
        Ctl: Codeunit "CARMCtl";
    begin
        Base.Setup(Rows);
        Clear(S);
        Ctl.Start(this, Ending);
        if At = 'OnInitReport' then
            Ctl.Arm(At);
        S.Use(Rep, WithRows);
        Ctl.Arm(At);
        if not Route.StartsWith('req') then
            S.NoRequestPage(Rep);
        if At = 'proc' then
            asserterror
            begin
                S.Proc(Rep);
                Error('returned');
            end
        else
            asserterror
            begin
                S.Go(Rep, Route);
                Error('returned');
            end;
        Ctl.Add('end:' + GetLastErrorText());
        Ctl.Arm('');
        Ctl.Add('state ' + S.State(Rep));
        exit(Ctl.Read());
    end;

    // One way of running the report. With At = 'proc' a procedure of the report calls ClearAll() after the run.
    local procedure Route(Rep: Text; How: Text; At: Text): Text
    var
        Ctl: Codeunit "CARMCtl";
    begin
        Base.Setup(1);
        Clear(S);
        Ctl.Start(this, '');
        S.Use(Rep, true);
        Ctl.Arm(At);
        S.NoRequestPage(Rep);
        asserterror
        begin
            S.Go(Rep, How);
            Error('returned');
        end;
        Ctl.Add('end:' + GetLastErrorText());
        if At = 'proc' then begin
            asserterror
            begin
                S.Proc(Rep);
                Error('returned');
            end;
            Ctl.Add('procend:' + GetLastErrorText());
        end;
        Ctl.Arm('');
        Ctl.Add('state ' + S.State(Rep));
        exit(Ctl.Read());
    end;

    // The request page stays on, so the ReportHandler gets the report.
    local procedure RequestPageOn(How: Text; At: Text): Text
    var
        Ctl: Codeunit "CARMCtl";
    begin
        Base.Setup(1);
        Clear(S);
        Ctl.Start(this, '');
        S.Use('P1', true);
        Ctl.Arm(At);
        asserterror
        begin
            S.Go('P1', How);
            Error('returned');
        end;
        Ctl.Add('end:' + GetLastErrorText());
        Ctl.Arm('');
        Ctl.Add('state ' + S.State('P1'));
        exit(Ctl.Read());
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('log', Actual);
        O.Expect('log', Expected);
        O.Verify();
    end;

    [Test]
    procedure Site_Init()
    begin
        Check(Site('P1', 'run', 'OnInitReport', '', true, 1),
            'OnInitReport=0;OnInitReport:after=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Site_PreItem()
    begin
        Check(Site('P1', 'run', 'OnPreDataItem', '', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Site_AfterGet()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', '', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Site_PostReport()
    begin
        Check(Site('P1', 'run', 'OnPostReport', '', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;OnPostReport:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Site_Proc()
    begin
        Check(Site('P1', 'none', 'proc', '', true, 1),
            'OnInitReport=0;proc=7;proc:after=7;value=0;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('ReqPage')]
    procedure Site_ReqClose_Run()
    begin
        Check(Site('P1', 'reqrun', 'ReqClose', '', true, 1),
            'OnInitReport=0;ReqOpen=5;ReqClose=5;ReqClose:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('ReqPage')]
    procedure Control_Req()
    begin
        Check(Site('P1', 'reqrun', '', '', true, 1),
            'OnInitReport=0;ReqOpen=5;ReqClose=5;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;end:returned;OnInitReport=0;state num=3 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_AfterGet_Exit()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', 'exit', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_AfterGet_Skip()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', 'skip', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_AfterGet_Quit()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', 'quit', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_PreItem_Exit()
    begin
        Check(Site('P1', 'run', 'OnPreDataItem', 'exit', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_PreItem_Skip()
    begin
        Check(Site('P1', 'run', 'OnPreDataItem', 'skip', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_PreItem_Quit()
    begin
        Check(Site('P1', 'run', 'OnPreDataItem', 'quit', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_Init_Exit()
    begin
        Check(Site('P1', 'run', 'OnInitReport', 'exit', true, 1),
            'OnInitReport=0;OnInitReport:after=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_Init_Quit()
    begin
        Check(Site('P1', 'run', 'OnInitReport', 'quit', true, 1),
            'OnInitReport=0;OnInitReport:after=0;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_PostReport_Exit()
    begin
        Check(Site('P1', 'run', 'OnPostReport', 'exit', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;OnPostReport:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_PostReport_Quit()
    begin
        Check(Site('P1', 'run', 'OnPostReport', 'quit', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;OnPostReport:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_Proc_Exit()
    begin
        Check(Site('P1', 'none', 'proc', 'exit', true, 1),
            'OnInitReport=0;proc=7;proc:after=7;value=0;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure End_Proc_ExitValue()
    begin
        Check(Site('P1', 'none', 'proc', 'exitvalue', true, 1),
            'OnInitReport=0;proc=7;proc:after=7;value=7;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Rows2_AfterGet()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', '', true, 2),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Rows2_AfterGet_Skip()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', 'skip', true, 2),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Rows0_PreItem()
    begin
        Check(Site('P1', 'run', 'OnPreDataItem', '', true, 0),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Unused_AfterGet()
    begin
        Check(Site('P1', 'run', 'OnAfterGetRecord', '', false, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Unused_PreItem()
    begin
        Check(Site('P1', 'run', 'OnPreDataItem', '', false, 1),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Unused_Proc()
    begin
        Check(Site('P1', 'none', 'proc', '', false, 1),
            'OnInitReport=0;proc=7;proc:after=7;value=0;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P0_Init()
    begin
        Check(Site('P0', 'run', 'OnInitReport', '', true, 1),
            'OnInitReport=0;OnInitReport:after=0;OnPreReport=5;OnPostReport=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P0_PostReport()
    begin
        Check(Site('P0', 'run', 'OnPostReport', '', true, 1),
            'OnInitReport=0;OnPreReport=5;OnPostReport=5;OnPostReport:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P0_Proc()
    begin
        Check(Site('P0', 'none', 'proc', '', true, 1),
            'OnInitReport=0;proc=7;proc:after=7;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2N_PreItem()
    begin
        Check(Site('P2N', 'run', 'OnPreDataItem', '', true, 1),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2N_B_PreItem()
    begin
        Check(Site('P2N', 'run', 'B.OnPreDataItem', '', true, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;B.OnPreDataItem=5;B.OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2N_B_AfterGet()
    begin
        Check(Site('P2N', 'run', 'B.OnAfterGetRecord', '', true, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;B.OnPreDataItem=5;B.OnAfterGetRecord=5;B.OnAfterGetRecord:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2N_Proc()
    begin
        Check(Site('P2N', 'none', 'proc', '', true, 1),
            'proc=7;proc:after=7;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2S_PreItem()
    begin
        Check(Site('P2S', 'run', 'OnPreDataItem', '', true, 1),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2S_AfterGet()
    begin
        Check(Site('P2S', 'run', 'OnAfterGetRecord', '', true, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2S_B_PreItem()
    begin
        Check(Site('P2S', 'run', 'B.OnPreDataItem', '', true, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;B.OnPreDataItem=5;B.OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2S_B_AfterGet()
    begin
        Check(Site('P2S', 'run', 'B.OnAfterGetRecord', '', true, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;B.OnPreDataItem=5;B.OnAfterGetRecord=5;B.OnAfterGetRecord:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P2S_Proc()
    begin
        Check(Site('P2S', 'none', 'proc', '', true, 1),
            'proc=7;proc:after=7;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1X_PreItem()
    begin
        Check(Site('P1X', 'run', 'OnPreDataItem', '', true, 1),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1X_AfterGet()
    begin
        Check(Site('P1X', 'run', 'OnAfterGetRecord', '', true, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1X_Proc()
    begin
        Check(Site('P1X', 'none', 'proc', '', true, 1),
            'proc=7;proc:after=7;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure N1_PreItem()
    begin
        Check(Site('N1', 'run', 'OnPreDataItem', '', false, 1),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/-;');
    end;

    [Test]
    procedure N1_AfterGet()
    begin
        Check(Site('N1', 'run', 'OnAfterGetRecord', '', false, 1),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;state num=0 rows=1 r=0/-;');
    end;

    [Test]
    procedure N1_Proc()
    begin
        Check(Site('N1', 'none', 'proc', '', false, 1),
            'proc=7;proc:after=7;end:returned;state num=0 rows=1 r=0/-;');
    end;

    [Test]
    procedure L1_run_Ctl()
    begin
        Check(Route('L1', 'run', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_run_PreItem()
    begin
        Check(Route('L1', 'run', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_runmodal_Ctl()
    begin
        Check(Route('L1', 'runmodal', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_runmodal_PreItem()
    begin
        Check(Route('L1', 'runmodal', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_runmodal_Proc()
    begin
        Check(Route('L1', 'runmodal', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_execute_Ctl()
    begin
        Check(Route('L1', 'execute', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_execute_PreItem()
    begin
        Check(Route('L1', 'execute', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_execute_Proc()
    begin
        Check(Route('L1', 'execute', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_xml_Ctl()
    begin
        Check(Route('L1', 'xml', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_xml_PreItem()
    begin
        Check(Route('L1', 'xml', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_xml_Proc()
    begin
        Check(Route('L1', 'xml', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_pdf_Ctl()
    begin
        Check(Route('L1', 'pdf', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_pdf_PreItem()
    begin
        Check(Route('L1', 'pdf', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_pdf_Proc()
    begin
        Check(Route('L1', 'pdf', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_excel_Ctl()
    begin
        Check(Route('L1', 'excel', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_excel_PreItem()
    begin
        Check(Route('L1', 'excel', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_excel_Proc()
    begin
        Check(Route('L1', 'excel', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_word_Ctl()
    begin
        Check(Route('L1', 'word', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_word_PreItem()
    begin
        Check(Route('L1', 'word', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_word_Proc()
    begin
        Check(Route('L1', 'word', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_print_Ctl()
    begin
        Check(Route('L1', 'print', ''),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_print_PreItem()
    begin
        Check(Route('L1', 'print', 'OnPreDataItem'),
            'OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_print_Proc()
    begin
        Check(Route('L1', 'print', 'proc'),
            'OnPreDataItem=5;OnAfterGetRecord=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('HandlerL1')]
    procedure L1_runmodal_Handler()
    begin
        Check(Route('L1', 'runmodal', 'handler'),
            'handler=5;handler:after=5;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('HandlerL1')]
    procedure L1_execute_Handler()
    begin
        Check(Route('L1', 'execute', 'handler'),
            'handler=5;handler:after=5;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_srun_Ctl()
    begin
        Check(Route('L1', 'srun', ''),
            'OnPreDataItem=0;OnAfterGetRecord=0;OnPostReport=0;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_srun_PreItem()
    begin
        Check(Route('L1', 'srun', 'OnPreDataItem'),
            'OnPreDataItem=0;OnPreDataItem:after=0;OnAfterGetRecord=0;OnPostReport=0;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure L1_srunmodal_Ctl()
    begin
        Check(Route('L1', 'srunmodal', ''),
            'OnPreDataItem=0;OnAfterGetRecord=0;OnPostReport=0;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure L1_srunmodal_PreItem()
    begin
        Check(Route('L1', 'srunmodal', 'OnPreDataItem'),
            'OnPreDataItem=0;OnPreDataItem:after=0;OnAfterGetRecord=0;OnPostReport=0;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1_runmodal_PreItem()
    begin
        Check(Route('P1', 'runmodal', 'OnPreDataItem'),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1_runmodal_AfterGet()
    begin
        Check(Route('P1', 'runmodal', 'OnAfterGetRecord'),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1_runmodal_Proc()
    begin
        Check(Route('P1', 'runmodal', 'proc'),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1_execute_PreItem()
    begin
        Check(Route('P1', 'execute', 'OnPreDataItem'),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1_execute_AfterGet()
    begin
        Check(Route('P1', 'execute', 'OnAfterGetRecord'),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;end:The record is not open.;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure P1_execute_Proc()
    begin
        Check(Route('P1', 'execute', 'proc'),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;end:returned;proc=7;proc:after=7;value=0;procend:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('HandlerP1')]
    procedure RpOn_Site_Handler()
    begin
        Check(RequestPageOn('run', 'handler'),
            'OnInitReport=0;handler=5;handler:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('HandlerP1')]
    procedure RpOn_P1_runmodal_Ctl()
    begin
        Check(RequestPageOn('runmodal', ''),
            'OnInitReport=0;handler=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    [HandlerFunctions('HandlerP1')]
    procedure RpOn_P1_runmodal_Handler()
    begin
        Check(RequestPageOn('runmodal', 'handler'),
            'OnInitReport=0;handler=5;handler:after=5;end:returned;OnInitReport=0;state num=0 rows=1 r=0/0;');
    end;

    [ReportHandler]
    procedure HandlerL1(var R: Report "CARM L1")
    begin
        R.InHandler();
    end;

    [ReportHandler]
    procedure HandlerP1(var R: Report "CARM P1")
    begin
        if R.InHandler() then
            exit;
    end;

    [RequestPageHandler]
    procedure ReqPage(var R: TestRequestPage "CARM P1")
    begin
        R.OK().Invoke();
    end;
}
