// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CARR..." objects of ClearAllRunningReportObjects.al
// Probe: al-runner pull request 11990, measured on BC 28.5 first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() (or Clear() of the store) while a report held by a codeunit variable runs, in a handler, in a trigger,
//   in a subscriber raised by the report or in a procedure of the report. Where Run() goes on, the variable is new
//   afterwards. In OnPreDataItem, OnAfterGetRecord and a subscriber raised there, BC raises "The record is not open.".
// Not measured on BC 28.5 beforehand: ProcExitValue_None_Rows and ProcExit_None_Rows (the procedure ends with
//   exit(value), or leaves by a plain exit in the middle). Their expected value is that of Proc_None_Rows, and the CI
//   run of this pull request measures them first.
// Measured on BC 28.5, not asserted: each shape below ends in a CLR NullReferenceException that asserterror does not
//   catch. "Used" means a later field read, Insert, FindSet or Count of the report's temporary record. Not every
//   combination of clear form, use and rows was measured.
//   - RequestPageHandler of RunModal(), Run() and RunRequestPage(): ClearAll() and Clear(store), also without a use
//     and without rows.
//   - ReportHandler of RunModal(): ClearAll() or Clear(store), then the handler's report is used.
//   - OnPreReport: ClearAll() and Clear(store), used or not, with or without rows.
//   - OnPostDataItem: ClearAll(), used or not, with or without rows.
//   - OnPreDataItem, OnAfterGetRecord, OnPostReport and a subscriber raised in OnAfterGetRecord: ClearAll(), then used.
//   - A procedure of the report: ClearAll() or Clear(store), then used (Count also without rows).
//   - Report A runs and its OnPreReport calls a procedure of store report B that calls ClearAll(), then B is used; or B
//     runs with its OnPreReport calling ClearAll(), used or not.
// Not measured: Execute and SaveAs; a report without a data item or temporary record.

codeunit 67133 "CARRRunning Report Tests" implements "CARRClearer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CARRStore";
        UseClear: Boolean;
        Control: Boolean;
        NextControl: Boolean;
        BKind: Text;

    procedure DoClear()
    begin
        if Control then
            exit;
        if UseClear then
            Clear(S)
        else
            ClearAll();
    end;

    procedure CallStore()
    var
        Ctl: Codeunit "CARRCtl";
    begin
        S.Go(BKind);
        Ctl.Add('state ' + S.State());
    end;

    local procedure Cell(ActAt: Text; Kind: Text; Touch: Text; WithRows: Boolean; WithClear: Boolean): Text
    var
        Ctl: Codeunit "CARRCtl";
        Row: Record "CARRRow";
    begin
        Row."No." := 1;
        if Row.Insert() then;
        Commit();
        Clear(S);
        UseClear := WithClear;
        Control := NextControl;
        NextControl := false;
        Ctl.Start(this, ActAt, Touch);
        S.Prime(WithRows);
        S.Use(WithRows);
        S.Go(Kind);
        Ctl.Add('state ' + S.State());
        Ctl.Disarm();
        S.Go('silent');
        exit(Ctl.Read());
    end;

    local procedure Caught(ActAt: Text; WithRows: Boolean): Text
    var
        Ctl: Codeunit "CARRCtl";
        Row: Record "CARRRow";
    begin
        Row."No." := 1;
        if Row.Insert() then;
        Commit();
        Clear(S);
        UseClear := false;
        Control := false;
        Ctl.Start(this, ActAt, '');
        S.Prime(WithRows);
        S.Use(WithRows);
        asserterror S.Go('silent');
        Ctl.Add('caught=' + GetLastErrorText());
        Ctl.Add('state ' + S.State());
        Ctl.Disarm();
        S.Go('silent');
        exit(Ctl.Read());
    end;

    local procedure OuterCell(OuterAt: Text; BActAt: Text; Kind: Text; WithRows: Boolean): Text
    var
        Ctl: Codeunit "CARRCtl";
        Row: Record "CARRRow";
        A: Report "CARRReport";
    begin
        Row."No." := 1;
        if Row.Insert() then;
        Commit();
        Clear(S);
        UseClear := false;
        Control := false;
        BKind := Kind;
        Ctl.Start(this, BActAt, '');
        A.MakeOuter();
        A.SetNum(8);
        A.AddRow(8);
        S.Prime(WithRows);
        S.Use(WithRows);
        Ctl.SetOuter(OuterAt);
        A.UseRequestPage(false);
        A.Run();
        Ctl.Add('end A=' + A.State() + ' ' + S.State());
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
    [HandlerFunctions('ReqPage')]
    procedure Control_ReqOnly_Rows()
    begin
        NextControl := true;
        asserterror Cell('', 'reqpage', '', true, false);
        Check(GetLastErrorText(), 'The object has been run. Use the function CLEAR(Report).');
    end;

    [Test]
    [HandlerFunctions('RepHandler')]
    procedure Control_RepHandlerModal_Rows()
    begin
        NextControl := true;
        Check(Cell('', 'runmodal', 'count', true, false),
            'OnInitReport=0;handler.num=5;count[1];returned;state num=3 rows=2 r=5/1;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;returned;');
    end;

    [Test]
    [HandlerFunctions('RepHandler')]
    procedure RepHandlerModal_None_Rows()
    begin
        Check(Cell('', 'runmodal', '', true, false),
            'OnInitReport=0;handler.num=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    [HandlerFunctions('RepHandler')]
    procedure RepHandlerModal_None_NoRows()
    begin
        Check(Cell('', 'runmodal', '', false, false),
            'OnInitReport=0;handler.num=5;returned;OnInitReport=0;state num=0 rows=0 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    [HandlerFunctions('RepHandler')]
    procedure RepHandlerRun_None_Rows()
    begin
        Check(Cell('', 'run', '', true, false),
            'OnInitReport=0;handler.num=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure AfterGet_ClearStore_Rows()
    begin
        asserterror Cell('OnAfterGetRecord', 'silent', '', true, true);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure AfterGet_None_Rows()
    begin
        asserterror Cell('OnAfterGetRecord', 'silent', '', true, false);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure AfterGet_None_NoRows()
    begin
        asserterror Cell('OnAfterGetRecord', 'silent', '', false, false);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure Caught_AfterGet_Rows()
    begin
        Check(Caught('OnAfterGetRecord', true),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnAfterGetRecord:after=5;caught=The record is not open.;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Caught_PreItem_NoRows()
    begin
        Check(Caught('OnPreDataItem', false),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnPreDataItem:after=5;caught=The record is not open.;OnInitReport=0;state num=0 rows=0 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Init_None_Rows()
    begin
        Check(Cell('OnInitReport', 'silent', '', true, false),
            'OnInitReport=0;OnInitReport:after=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Init_None_NoRows()
    begin
        Check(Cell('OnInitReport', 'silent', '', false, false),
            'OnInitReport=0;OnInitReport:after=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;returned;OnInitReport=0;state num=0 rows=0 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Init_Read_Rows()
    begin
        Check(Cell('OnInitReport', 'silent', 'read', true, false),
            'OnInitReport=0;read[0];OnInitReport:after=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Init_Count_Rows()
    begin
        Check(Cell('OnInitReport', 'silent', 'count', true, false),
            'OnInitReport=0;count[0];OnInitReport:after=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure PreItem_None_Rows()
    begin
        asserterror Cell('OnPreDataItem', 'silent', '', true, false);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure PreItem_None_NoRows()
    begin
        asserterror Cell('OnPreDataItem', 'silent', '', false, false);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure Post_None_Rows()
    begin
        Check(Cell('OnPostReport', 'silent', '', true, false),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;OnPostReport:after=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Post_None_NoRows()
    begin
        Check(Cell('OnPostReport', 'silent', '', false, false),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;OnPostReport:after=5;returned;OnInitReport=0;state num=0 rows=0 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Proc_None_Rows()
    begin
        Check(Cell('proc', 'proc', '', true, false),
            'OnInitReport=0;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Proc_ClearStore_Rows()
    begin
        Check(Cell('proc', 'proc', '', true, true),
            'OnInitReport=0;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=0 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure ProcExitValue_None_Rows()
    begin
        Check(Cell('proc', 'procvalue', '', true, false),
            'OnInitReport=0;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure ProcExit_None_Rows()
    begin
        Check(Cell('proc', 'procexit', '', true, false),
            'OnInitReport=0;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure SubInPost_None_Rows()
    begin
        Check(Cell('subpost', 'silent', '', true, false),
            'OnInitReport=0;OnPreReport=5;OnPreDataItem=5;OnAfterGetRecord=5;OnPostDataItem=5;OnPostReport=5;sub:after=5;returned;OnInitReport=0;state num=0 rows=2 r=0/0;OnPreReport=0;OnPreDataItem=0;OnAfterGetRecord=0;OnPostDataItem=0;OnPostReport=0;returned;');
    end;

    [Test]
    procedure Sub_None_Rows()
    begin
        asserterror Cell('sub', 'silent', '', true, false);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure Sub_None_NoRows()
    begin
        asserterror Cell('sub', 'silent', '', false, false);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [Test]
    procedure APre_Proc_Rows()
    begin
        Check(OuterCell('OnPreReport', 'proc', 'proc', true),
            'OnInitReport=0;OnInitReport=0;A.OnPreReport;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=2 r=0/0;A.after=8/1;A.OnPreDataItem;A.OnAfterGetRecord;A.OnPostDataItem;A.OnPostReport;OnInitReport=0;end A=0/0 num=0 rows=2 r=0/0;');
    end;

    [Test]
    procedure APre_Proc_NoRows()
    begin
        Check(OuterCell('OnPreReport', 'proc', 'proc', false),
            'OnInitReport=0;OnInitReport=0;A.OnPreReport;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=0 r=0/0;A.after=8/1;A.OnPreDataItem;A.OnAfterGetRecord;A.OnPostDataItem;A.OnPostReport;OnInitReport=0;end A=0/0 num=0 rows=0 r=0/0;');
    end;

    [Test]
    procedure AAfterGet_Proc_Rows()
    begin
        Check(OuterCell('OnAfterGetRecord', 'proc', 'proc', true),
            'OnInitReport=0;OnInitReport=0;A.OnPreReport;A.OnPreDataItem;A.OnAfterGetRecord;proc=7;proc:after=7;returned;OnInitReport=0;state num=0 rows=2 r=0/0;A.after=8/1;A.OnPostDataItem;A.OnPostReport;OnInitReport=0;end A=0/0 num=0 rows=2 r=0/0;');
    end;

    [Test]
    procedure BAfterGet_None_Rows()
    begin
        asserterror OuterCell('OnPreReport', 'OnAfterGetRecord', 'silent', true);
        Check(GetLastErrorText(), 'The record is not open.');
    end;

    [RequestPageHandler]
    procedure ReqPage(var Page: TestRequestPage "CARRReport")
    var
        Ctl: Codeunit "CARRCtl";
    begin
        DoClear();
        Ctl.SetActed();
        Page.OK().Invoke();
    end;

    [ReportHandler]
    procedure RepHandler(var Rep: Report "CARRReport")
    var
        Ctl: Codeunit "CARRCtl";
    begin
        DoClear();
        Ctl.SetActed();
        Rep.InHandler();
    end;
}
