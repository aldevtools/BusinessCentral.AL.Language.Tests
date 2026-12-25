// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-saveasxml-method
// Scope: in-scope, but ONLY for a Target = OnPrem app (File, TemporaryPath, TestRequestPage.SaveAs*)
// Fixtures used: Assert (60021), from the AL Language Coverage Tests app; self-contained tables 98650-98651, reports 98650-98652,
//                codeunits 98650 (log) and 98651 (tests); layout RequestPageSaveRunOrder.rdl
// Probe: every expected string is what a real BC 28.5 tier started by bc-linux produced.
// Related: TestRequestPageSaveAsXmlContracts.al pins the files' content, "the report runs once" and the second save call.
//
// WHEN the report runs that a request page handler saves, with TestRequestPage.SaveAsXml, SaveAsPdf, SaveAsExcel and SaveAsWord:
//  - The save call does not run the report. It closes the request page (OnQueryClosePage, OnClosePage) and returns. The handler runs to
//    its end. Only then do OnPreReport, the data items and OnPostReport run, and the files appear after the report ran.
//  - So an asserterror around the save call catches nothing when the report fails: the error comes out of the call that runs the report (Report.Run, or a report variable's Run).
//  - After the save the page is closed: a field or filter change raises "The TestPage is not open." and the report does not see it.
//    A second save raises the same error, but its file name replaces the first one; the format stays that of the first save.
//  - A database write in the request page handler raises "A transaction must be started before changes can be made to the database.",
//    before the save, after it, after a Commit, and with OK or Cancel. The report's own writes work.
//  - On a report with a layout, Report.Run, RunModal and a report variable's Run have no OK on the request page; RunRequestPage has OK and Cancel only. A
//    ProcessingOnly report and a report with UseRequestPage = false (called by RunRequestPage) have no save actions.
//  - A save call on a ProcessingOnly report's page raises "The built-in action = ... is not found on the page.", but its file name stays
//    in the session: the next OK run of that report writes an XML file of that name. So Proc_OkInvoke_errpre and Proc_OkInvoke_plain, which run that report with OK and assert
//    that no file appears, are declared before the first failed save (Proc_SaveAsXml_ReportRun). Keep them there.
//
// How to read the expected strings. Entries are in the order they happened, each ending in ';'.
//   Init, PreR, PreD, Col<id> / Rec<id>, PostR: OnInitReport, OnPreReport, OnPreDataItem, the column / OnAfterGetRecord, OnPostReport.
//   Open, QC(<CloseAction>), Close: OnOpenPage, OnQueryClosePage and OnClosePage of the request page.
//   H0, H1, H2, Hend: statements of the handler (start, after the save, later, end). T1: the first statement after the run in the test.
//   save[x], set[x], flt[x], ins[x], T[x]: the error text an asserterror caught; NOERR = the statement did not raise.
//   a=, b=, e=, m=, t=: the files after the first call, after the second, at the end of the handler, between two runs, after the test's run.
//   '-' = no file, '0' = empty file, [pdf], [xlsx], [docx], [xml] = the kind of content; for XML the parameters file, then the data file,
//   then the values of column C; '|' separates the file names of the first and of the second call. flagT / row9: the rows exist afterwards.
//   Column C is '<request page field>/<id>'.
// BC versions: 27, 28, 29
// local object: the reports, their request pages and their triggers are what the tests observe; the two tables hold the rows and the flags of the database write cells.

table 98650 "RPS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 98651 "RPS Flag"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 98650 "RPS Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        Vals: Dictionary of [Text, Text];

    procedure Add(Entry: Text)
    begin
        Txt += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Txt;
        Txt := '';
    end;

    procedure Put(K: Text; V: Text)
    begin
        Vals.Set(K, V);
    end;

    procedure Get(K: Text): Text
    begin
        if Vals.ContainsKey(K) then
            exit(Vals.Get(K));
    end;

    procedure Reset()
    begin
        Clear(Vals);
        Txt := '';
    end;
}

report 98650 "RPS Rep"
{
    UsageCategory = None;
    DefaultRenderingLayout = Rdlc;

    dataset
    {
        dataitem(T; "RPS Row")
        {
            RequestFilterFields = Txt;
            column(Id; Id) { }
            column(C; ColVal()) { }

            trigger OnPreDataItem()
            begin
                Log.Add('PreD');
                if Thr <> 0 then
                    T.SetFilter(Id, '>=%1', Thr);
            end;

            trigger OnAfterGetRecord()
            begin
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Thr; Thr) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('QC(' + Format(CloseAction) + ')');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.Add('Close');
        end;
    }

    rendering
    {
        layout(Rdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/request-page-save/RequestPageSaveRunOrder.rdl';
        }
    }

    var
        Log: Codeunit "RPS Log";
        Thr: Integer;

    trigger OnInitReport()
    begin
        Log.Add('Init');
    end;

    trigger OnPreReport()
    var
        Flag: Record "RPS Flag";
    begin
        Log.Add('PreR');
        if Log.Get('mode') = 'rwrite' then begin
            Flag.Id := 1;
            Flag.Insert();
        end;
        if Log.Get('mode') = 'errpre' then
            Error('EPRE');
    end;

    trigger OnPostReport()
    begin
        Log.Add('PostR');
    end;

    local procedure ColVal(): Text
    begin
        Log.Add('Col' + Format(T.Id));
        if Log.Get('mode') = 'errcol' then
            Error('ECOL');
        exit(Format(Thr) + '/' + Format(T.Id));
    end;
}
report 98651 "RPS Proc"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(T; "RPS Row")
        {
            RequestFilterFields = Txt;

            trigger OnPreDataItem()
            begin
                Log.Add('PreD');
                if Thr <> 0 then
                    T.SetFilter(Id, '>=%1', Thr);
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('Rec' + Format(T.Id));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Thr; Thr) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('QC(' + Format(CloseAction) + ')');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.Add('Close');
        end;
    }

    var
        Log: Codeunit "RPS Log";
        Thr: Integer;

    trigger OnInitReport()
    begin
        Log.Add('Init');
    end;

    trigger OnPreReport()
    var
        Flag: Record "RPS Flag";
    begin
        Log.Add('PreR');
        if Log.Get('mode') = 'rwrite' then begin
            Flag.Id := 1;
            Flag.Insert();
        end;
        if Log.Get('mode') = 'errpre' then
            Error('EPRE');
    end;

    trigger OnPostReport()
    begin
        Log.Add('PostR');
    end;
}
report 98652 "RPS NoRp"
{
    UsageCategory = None;
    DefaultRenderingLayout = Rdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; "RPS Row")
        {
            RequestFilterFields = Txt;
            column(Id; Id) { }
            column(C; ColVal()) { }

            trigger OnPreDataItem()
            begin
                Log.Add('PreD');
                if Thr <> 0 then
                    T.SetFilter(Id, '>=%1', Thr);
            end;

            trigger OnAfterGetRecord()
            begin
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Thr; Thr) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('QC(' + Format(CloseAction) + ')');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.Add('Close');
        end;
    }

    rendering
    {
        layout(Rdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/request-page-save/RequestPageSaveRunOrder.rdl';
        }
    }

    var
        Log: Codeunit "RPS Log";
        Thr: Integer;

    trigger OnInitReport()
    begin
        Log.Add('Init');
    end;

    trigger OnPreReport()
    var
        Flag: Record "RPS Flag";
    begin
        Log.Add('PreR');
        if Log.Get('mode') = 'rwrite' then begin
            Flag.Id := 1;
            Flag.Insert();
        end;
        if Log.Get('mode') = 'errpre' then
            Error('EPRE');
    end;

    trigger OnPostReport()
    begin
        Log.Add('PostR');
    end;

    local procedure ColVal(): Text
    begin
        Log.Add('Col' + Format(T.Id));
        if Log.Get('mode') = 'errcol' then
            Error('ECOL');
        exit(Format(Thr) + '/' + Format(T.Id));
    end;
}

codeunit 98651 "RPS Save Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPS Log";

    [Test]
    [HandlerFunctions('HPlainP')]
    procedure Proc_OkInvoke_errpre()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', 'errpre');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(OK);Close;H1;a=-;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Proc_OkInvoke_errpre');
    end;

    [Test]
    [HandlerFunctions('HPlainP')]
    procedure Proc_OkInvoke_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        RunProc('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(OK);Close;H1;a=-;Hend;e=-;PreR;PreD;Rec1;Rec2;Rec3;PostR;T1;t=-;',
            Log.Take(), 'Proc_OkInvoke_plain');
    end;

    [Test]
    [HandlerFunctions('HNothingP')]
    procedure Proc_CancelInvoke_nothing()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        RunProc('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;Hend;e=-;QC(Cancel);Close;T1;t=-;',
            Log.Take(), 'Proc_CancelInvoke_nothing');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsXml_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'Order_SaveAsXml_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsXml_ReportRunModal()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        Run('M');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'Order_SaveAsXml_ReportRunModal');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsXml_VariableRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        Run('V');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'Order_SaveAsXml_VariableRun');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_SaveAsXml_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Xml is not found on the page.];a=--;H2;Hend;e=--;QC(Cancel);Close;Qempty;T1;T[NOERR];t=--;',
            Log.Take(), 'Order_SaveAsXml_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsPdf_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[pdf];',
            Log.Take(), 'Order_SaveAsPdf_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsPdf_ReportRunModal()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        Run('M');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[pdf];',
            Log.Take(), 'Order_SaveAsPdf_ReportRunModal');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsPdf_VariableRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        Run('V');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[pdf];',
            Log.Take(), 'Order_SaveAsPdf_VariableRun');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_SaveAsPdf_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Pdf is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'Order_SaveAsPdf_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsExcel_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xlsx];',
            Log.Take(), 'Order_SaveAsExcel_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsExcel_ReportRunModal()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        Run('M');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xlsx];',
            Log.Take(), 'Order_SaveAsExcel_ReportRunModal');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsExcel_VariableRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        Run('V');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xlsx];',
            Log.Take(), 'Order_SaveAsExcel_VariableRun');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_SaveAsExcel_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Excel is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'Order_SaveAsExcel_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsWord_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[docx];',
            Log.Take(), 'Order_SaveAsWord_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsWord_ReportRunModal()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        Run('M');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[docx];',
            Log.Take(), 'Order_SaveAsWord_ReportRunModal');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_SaveAsWord_VariableRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        Run('V');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[docx];',
            Log.Take(), 'Order_SaveAsWord_VariableRun');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_SaveAsWord_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Word is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'Order_SaveAsWord_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_OkInvoke_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = OK is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;T1;T[NOERR];t=-;',
            Log.Take(), 'Order_OkInvoke_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_OkInvoke_ReportRunModal()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            Run('M');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = OK is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;T1;T[NOERR];t=-;',
            Log.Take(), 'Order_OkInvoke_ReportRunModal');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Order_OkInvoke_VariableRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            Run('V');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = OK is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;T1;T[NOERR];t=-;',
            Log.Take(), 'Order_OkInvoke_VariableRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_OkInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        Run('Q');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(OK);Close;H1;a=-;Hend;e=-;Qxml;T1;t=-;',
            Log.Take(), 'Order_OkInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_CancelInvoke_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;H1;a=-;Hend;e=-;T1;t=-;',
            Log.Take(), 'Order_CancelInvoke_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_CancelInvoke_ReportRunModal()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        Run('M');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;H1;a=-;Hend;e=-;T1;t=-;',
            Log.Take(), 'Order_CancelInvoke_ReportRunModal');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_CancelInvoke_VariableRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        Run('V');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;H1;a=-;Hend;e=-;T1;t=-;',
            Log.Take(), 'Order_CancelInvoke_VariableRun');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Order_CancelInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        Run('Q');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;H1;a=-;Hend;e=-;Qempty;T1;t=-;',
            Log.Take(), 'Order_CancelInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errpre_SaveAsXml_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;T[EPRE];t=--;',
            Log.Take(), 'Err_errpre_SaveAsXml_plain');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errpre_SaveAsPdf_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Err_errpre_SaveAsPdf_plain');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errpre_SaveAsExcel_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Err_errpre_SaveAsExcel_plain');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errpre_SaveAsWord_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Err_errpre_SaveAsWord_plain');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errpre_SaveAsXml_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;save:ret;save[NOERR];a=--;H2;Hend;e=--;PreR;T[EPRE];t=--;',
            Log.Take(), 'Err_errpre_SaveAsXml_caught');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errpre_SaveAsPdf_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Err_errpre_SaveAsPdf_caught');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errpre_SaveAsExcel_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Err_errpre_SaveAsExcel_caught');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errpre_SaveAsWord_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', 'errpre');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;PreR;T[EPRE];t=-;',
            Log.Take(), 'Err_errpre_SaveAsWord_caught');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errpre_SaveAsXml_plainQ()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errpre');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[The built-in action = Xml is not found on the page.];t=--;',
            Log.Take(), 'Err_errpre_SaveAsXml_plainQ');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errpre_SaveAsXml_plainV()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errpre');
        asserterror begin
            Run('V');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;T[EPRE];t=--;',
            Log.Take(), 'Err_errpre_SaveAsXml_plainV');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errcol_SaveAsXml_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=[xml][xml];',
            Log.Take(), 'Err_errcol_SaveAsXml_plain');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errcol_SaveAsPdf_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=-;',
            Log.Take(), 'Err_errcol_SaveAsPdf_plain');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errcol_SaveAsExcel_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=-;',
            Log.Take(), 'Err_errcol_SaveAsExcel_plain');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errcol_SaveAsWord_plain()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;Hend;e=-;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=-;',
            Log.Take(), 'Err_errcol_SaveAsWord_plain');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errcol_SaveAsXml_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;save:ret;save[NOERR];a=--;H2;Hend;e=--;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=[xml][xml];',
            Log.Take(), 'Err_errcol_SaveAsXml_caught');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errcol_SaveAsPdf_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=-;',
            Log.Take(), 'Err_errcol_SaveAsPdf_caught');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errcol_SaveAsExcel_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=-;',
            Log.Take(), 'Err_errcol_SaveAsExcel_caught');
    end;

    [Test]
    [HandlerFunctions('HAssert')]
    procedure Err_errcol_SaveAsWord_caught()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', 'errcol');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=-;',
            Log.Take(), 'Err_errcol_SaveAsWord_caught');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errcol_SaveAsXml_plainQ()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errcol');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[The built-in action = Xml is not found on the page.];t=--;',
            Log.Take(), 'Err_errcol_SaveAsXml_plainQ');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Err_errcol_SaveAsXml_plainV()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'errcol');
        asserterror begin
            Run('V');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;Hend;e=--;PreR;PreD;Col1;T[The SourceExpr for report control ''C'' is not valid. The following error occurred: ECOL];t=[xml][xml];',
            Log.Take(), 'Err_errcol_SaveAsXml_plainV');
    end;

    [Test]
    [HandlerFunctions('HField')]
    procedure Field_SaveAsXml()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;set[The TestPage is not open.];Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'Field_SaveAsXml');
    end;

    [Test]
    [HandlerFunctions('HFilter')]
    procedure Filter_SaveAsXml()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;flt[The TestPage is not open.];Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'Filter_SaveAsXml');
    end;

    [Test]
    [HandlerFunctions('HField')]
    procedure Field_SaveAsPdf()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;set[The TestPage is not open.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[pdf];',
            Log.Take(), 'Field_SaveAsPdf');
    end;

    [Test]
    [HandlerFunctions('HFilter')]
    procedure Filter_SaveAsPdf()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;flt[The TestPage is not open.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[pdf];',
            Log.Take(), 'Filter_SaveAsPdf');
    end;

    [Test]
    [HandlerFunctions('HField')]
    procedure Field_SaveAsExcel()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;set[The TestPage is not open.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xlsx];',
            Log.Take(), 'Field_SaveAsExcel');
    end;

    [Test]
    [HandlerFunctions('HFilter')]
    procedure Filter_SaveAsExcel()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-;flt[The TestPage is not open.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[xlsx];',
            Log.Take(), 'Filter_SaveAsExcel');
    end;

    [Test]
    [HandlerFunctions('HField')]
    procedure Field_SaveAsWord()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;set[The TestPage is not open.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[docx];',
            Log.Take(), 'Field_SaveAsWord');
    end;

    [Test]
    [HandlerFunctions('HFilter')]
    procedure Filter_SaveAsWord()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Word);Close;H1;a=-;flt[The TestPage is not open.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=[docx];',
            Log.Take(), 'Filter_SaveAsWord');
    end;

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_SaveAsXml_SaveAsPdf()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', 'PDF', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--|-;save2[The TestPage is not open.];b=--|-;Hend;e=--|-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=--|[xml];',
            Log.Take(), 'Two_SaveAsXml_SaveAsPdf');
    end;

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_SaveAsPdf_SaveAsXml()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', 'XML', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-|--;save2[The TestPage is not open.];b=-|--;Hend;e=-|--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=-|-[pdf];',
            Log.Take(), 'Two_SaveAsPdf_SaveAsXml');
    end;

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_SaveAsXml_SaveAsXml()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', 'XML', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--|--;save2[The TestPage is not open.];b=--|--;Hend;e=--|--;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=--|[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'Two_SaveAsXml_SaveAsXml');
    end;

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_SaveAsPdf_SaveAsPdf()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', 'PDF', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-|-;save2[The TestPage is not open.];b=-|-;Hend;e=-|-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=-|[pdf];',
            Log.Take(), 'Two_SaveAsPdf_SaveAsPdf');
    end;

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_SaveAsExcel_SaveAsWord()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', 'DOC', '');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Excel);Close;H1;a=-|-;save2[The TestPage is not open.];b=-|-;Hend;e=-|-;PreR;PreD;Col1;Col2;Col3;PostR;T1;t=-|[xlsx];',
            Log.Take(), 'Two_SaveAsExcel_SaveAsWord');
    end;

    [Test]
    [HandlerFunctions('HWrite')]
    procedure HWrite_SaveAsXml_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;T[A transaction must be started before changes can be made to the database.];t=--;',
            Log.Take(), 'HWrite_SaveAsXml_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWriteBefore')]
    procedure HWriteBefore_SaveAsXml_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[A transaction must be started before changes can be made to the database.];t=--;',
            Log.Take(), 'HWriteBefore_SaveAsXml_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWrite')]
    procedure HWrite_SaveAsPdf_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWrite_SaveAsPdf_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWriteBefore')]
    procedure HWriteBefore_SaveAsPdf_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWriteBefore_SaveAsPdf_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWrite')]
    procedure HWrite_CancelInvoke_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;H1;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWrite_CancelInvoke_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWriteBefore')]
    procedure HWriteBefore_CancelInvoke_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWriteBefore_CancelInvoke_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWrite')]
    procedure HWrite_OkInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(OK);Close;H1;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWrite_OkInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HWriteBefore')]
    procedure HWriteBefore_OkInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWriteBefore_OkInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HWrite')]
    procedure HWrite_CancelInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;H1;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWrite_CancelInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HWriteBefore')]
    procedure HWriteBefore_CancelInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        asserterror begin
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWriteBefore_CancelInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HWriteCaught')]
    procedure HWriteCaught_SaveAsXml_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;ins[A transaction must be started before changes can be made to the database.];Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;T[NOERR];t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'HWriteCaught_SaveAsXml_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWriteCommit')]
    procedure HWriteCommit_SaveAsXml_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;T[A transaction must be started before changes can be made to the database.];t=--;',
            Log.Take(), 'HWriteCommit_SaveAsXml_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HSeenT')]
    procedure RWrite_SaveAsXml()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', 'rwrite');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Xml);Close;H1;a=--;flag=No;Hend;e=--;PreR;PreD;Col1;Col2;Col3;PostR;T1;flagT;t=[xml][xml]0/1,0/2,0/3,;',
            Log.Take(), 'RWrite_SaveAsXml');
    end;

    [Test]
    [HandlerFunctions('HWriteCaught')]
    procedure HWriteCaught_SaveAsPdf_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;ins[A transaction must be started before changes can be made to the database.];Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;T[NOERR];t=[pdf];',
            Log.Take(), 'HWriteCaught_SaveAsPdf_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HWriteCommit')]
    procedure HWriteCommit_SaveAsPdf_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            Run('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'HWriteCommit_SaveAsPdf_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HSeenT')]
    procedure RWrite_SaveAsPdf()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', 'rwrite');
        Run('R');
        Log.Add('T1');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Pdf);Close;H1;a=-;flag=No;Hend;e=-;PreR;PreD;Col1;Col2;Col3;PostR;T1;flagT;t=[pdf];',
            Log.Take(), 'RWrite_SaveAsPdf');
    end;

    [Test]
    [HandlerFunctions('HAssertP')]
    procedure Proc_SaveAsXml_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Xml is not found on the page.];a=--;H2;Hend;e=--;QC(Cancel);Close;T1;T[NOERR];t=--;',
            Log.Take(), 'Proc_SaveAsXml_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HAssertP')]
    procedure Proc_SaveAsPdf_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Pdf is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;T1;T[NOERR];t=-;',
            Log.Take(), 'Proc_SaveAsPdf_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HAssertP')]
    procedure Proc_SaveAsExcel_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Excel is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;T1;T[NOERR];t=-;',
            Log.Take(), 'Proc_SaveAsExcel_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HAssertP')]
    procedure Proc_SaveAsWord_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Word is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;T1;T[NOERR];t=-;',
            Log.Take(), 'Proc_SaveAsWord_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HAssertP')]
    procedure Proc_CancelInvoke_ReportRun()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;T1;T[NOERR];t=-;',
            Log.Take(), 'Proc_CancelInvoke_ReportRun');
    end;

    [Test]
    [HandlerFunctions('HAssertP')]
    procedure Proc_SaveAsXml_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            RunProc('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Xml is not found on the page.];a=--;H2;Hend;e=--;QC(Cancel);Close;Qempty;T1;T[NOERR];t=--;',
            Log.Take(), 'Proc_SaveAsXml_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HWriteP')]
    procedure Proc_HWrite_OkInvoke()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(OK);Close;H1;T[A transaction must be started before changes can be made to the database.];t=-;',
            Log.Take(), 'Proc_HWrite_OkInvoke');
    end;

    [Test]
    [HandlerFunctions('HAssertN')]
    procedure NoRp_SaveAsXml_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', '', '');
        asserterror begin
            RunNoRp('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Xml is not found on the page.];a=--;H2;Hend;e=--;QC(Cancel);Close;Qempty;T1;T[NOERR];t=--;',
            Log.Take(), 'NoRp_SaveAsXml_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HAssertN')]
    procedure NoRp_SaveAsPdf_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('PDF', '', '');
        asserterror begin
            RunNoRp('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Pdf is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'NoRp_SaveAsPdf_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HAssertN')]
    procedure NoRp_SaveAsExcel_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XLS', '', '');
        asserterror begin
            RunNoRp('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Excel is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'NoRp_SaveAsExcel_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HAssertN')]
    procedure NoRp_SaveAsWord_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', '', '');
        asserterror begin
            RunNoRp('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Word is not found on the page.];a=-;H2;Hend;e=-;QC(Cancel);Close;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'NoRp_SaveAsWord_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HAssertN')]
    procedure NoRp_OkInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('OK', '', '');
        asserterror begin
            RunNoRp('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(OK);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;Qxml;T1;T[NOERR];t=-;',
            Log.Take(), 'NoRp_OkInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HAssertN')]
    procedure NoRp_CancelInvoke_RunRequestPage()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('CAN', '', '');
        asserterror begin
            RunNoRp('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;QC(Cancel);Close;save:ret;save[NOERR];a=-;H2;Hend;e=-;Qempty;T1;T[NOERR];t=-;',
            Log.Take(), 'NoRp_CancelInvoke_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HLeft')]
    procedure Left_SaveAsWord_OkInvoke()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', 'OK', '');
        asserterror begin
            Run('Q');
            Files('m');
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Word is not found on the page.];Hend;e=-|-;QC(Cancel);Close;Qempty;m=-|-;Init;Open;H0;QC(OK);Close;Hend;e=-|-;Qxml;T1;T[NOERR];t=-|-;',
            Log.Take(), 'Left_SaveAsWord_OkInvoke');
    end;

    [Test]
    [HandlerFunctions('HLeft')]
    procedure Left_SaveAsXml_OkInvoke()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', 'OK', '');
        asserterror begin
            Run('Q');
            Files('m');
            Run('Q');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Xml is not found on the page.];Hend;e=--|-;QC(Cancel);Close;Qempty;m=--|-;Init;Open;H0;QC(OK);Close;Hend;e=--|-;Qxml;T1;T[NOERR];t=--|-;',
            Log.Take(), 'Left_SaveAsXml_OkInvoke');
    end;

    [Test]
    [HandlerFunctions('HLeftP')]
    procedure Proc_Left_SaveAsWord_OkInvoke()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('DOC', 'OK', '');
        asserterror begin
            RunProc('R');
            Files('m');
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Word is not found on the page.];Hend;e=-|-;QC(Cancel);Close;m=-|-;Init;Open;H0;QC(OK);Close;Hend;e=-|-;PreR;PreD;Rec1;Rec2;Rec3;PostR;T1;T[NOERR];t=[xml]|-;',
            Log.Take(), 'Proc_Left_SaveAsWord_OkInvoke');
    end;

    [Test]
    [HandlerFunctions('HLeftP')]
    procedure Proc_Left_SaveAsXml_OkInvoke()
    var
        Flag: Record "RPS Flag";
        Row: Record "RPS Row";
    begin
        Seed('XML', 'OK', '');
        asserterror begin
            RunProc('R');
            Files('m');
            RunProc('R');
            Log.Add('T1');
            Error('NOERR');
        end;
        Log.Add('T[' + GetLastErrorText() + ']');
        if Flag.Get(1) then
            Log.Add('flagT');
        if Row.Get(9) then
            Log.Add('row9');
        Files('t');
        Assert.AreEqual(
            'Init;Open;H0;save[The built-in action = Xml is not found on the page.];Hend;e=--|-;QC(Cancel);Close;m=--|-;Init;Open;H0;QC(OK);Close;Hend;e=--|-;PreR;PreD;Rec1;Rec2;Rec3;PostR;T1;T[NOERR];t=[xml][xml]|-;',
            Log.Take(), 'Proc_Left_SaveAsXml_OkInvoke');
    end;

    local procedure FilePath(Tag: Text): Text
    begin
        exit(TemporaryPath() + 'rps-' + Tag + '.tmp');
    end;

    local procedure State(Tag: Text): Text
    var
        F: File;
        Len: Integer;
    begin
        if not Exists(FilePath(Tag)) then
            exit('-');
        F.Open(FilePath(Tag));
        Len := F.Len;
        F.Close();
        if Len = 0 then
            exit('0');
        exit(Kind(Tag));
    end;

    local procedure Kind(Tag: Text): Text
    var
        F: File;
        InStr: InStream;
        Line: Text;
        First: Boolean;
    begin
        F.Open(FilePath(Tag));
        F.CreateInStream(InStr);
        First := true;
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            if First then begin
                if Line.StartsWith('%PDF') then begin
                    F.Close();
                    exit('[pdf]');
                end;
                if Line.Contains('<?xml') then begin
                    F.Close();
                    exit('[xml]');
                end;
                if not Line.StartsWith('PK') then begin
                    F.Close();
                    exit('[other]');
                end;
                First := false;
            end;
            if Line.Contains('word/') then begin
                F.Close();
                exit('[docx]');
            end;
            if Line.Contains('xl/') then begin
                F.Close();
                exit('[xlsx]');
            end;
        end;
        F.Close();
        exit('[zip]');
    end;

    local procedure Vals(Tag: Text) Result: Text
    var
        F: File;
        InStr: InStream;
        Line: Text;
    begin
        if State(Tag) <> '[xml]' then
            exit('');
        F.Open(FilePath(Tag));
        F.CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            if Line.Contains('<C>') then
                Result += Line.Trim().Replace('<C>', '').Replace('</C>', '') + ',';
        end;
        F.Close();
    end;

    local procedure Files(Where: Text)
    var
        S: Text;
    begin
        if Log.Get('act') = 'XML' then
            S := State('p') + State('d') + Vals('d')
        else
            S := State('f');
        if Log.Get('act2') = 'XML' then
            S += '|' + State('p2') + State('d2') + Vals('d2')
        else
            if Log.Get('act2') <> '' then
                S += '|' + State('f2');
        Log.Add(Where + '=' + S);
    end;

    local procedure Seed(Act: Text; Act2: Text; Mode: Text)
    var
        Row: Record "RPS Row";
        Flag: Record "RPS Flag";
        I: Integer;
        Tags: List of [Text];
        Tg: Text;
    begin
        Row.DeleteAll();
        Flag.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Txt := CopyStr('abc', I, 1);
            Row.Insert();
        end;
        Commit();
        Tags.AddRange('p', 'd', 'f', 'p2', 'd2', 'f2');
        foreach Tg in Tags do
            if Exists(FilePath(Tg)) then
                Erase(FilePath(Tg));
        Log.Reset();
        Log.Put('act', Act);
        Log.Put('act2', Act2);
        Log.Put('mode', Mode);
    end;

    local procedure Act(var RP: TestRequestPage "RPS Rep")
    begin
        case Log.Get('act') of
            'XML':
                RP.SaveAsXml(FilePath('p'), FilePath('d'));
            'PDF':
                RP.SaveAsPdf(FilePath('f'));
            'XLS':
                RP.SaveAsExcel(FilePath('f'));
            'DOC':
                RP.SaveAsWord(FilePath('f'));
            'OK':
                RP.OK().Invoke();
            'CAN':
                RP.Cancel().Invoke();
        end;
    end;

    local procedure Sec(var RP: TestRequestPage "RPS Rep")
    begin
        case Log.Get('act2') of
            'XML':
                RP.SaveAsXml(FilePath('p2'), FilePath('d2'));
            'PDF':
                RP.SaveAsPdf(FilePath('f2'));
            'XLS':
                RP.SaveAsExcel(FilePath('f2'));
            'DOC':
                RP.SaveAsWord(FilePath('f2'));
            'OK':
                RP.OK().Invoke();
            'CAN':
                RP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HPlain(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HAssert(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        asserterror begin
            Act(RP);
            Log.Add('save:ret');
            Error('NOERR');
        end;
        Log.Add('save[' + GetLastErrorText() + ']');
        Files('a');
        Log.Add('H2');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HField(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            RP.Thr.SetValue(3);
            Log.Add('set:ret');
            Error('NOERR');
        end;
        Log.Add('set[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HTwo(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            Sec(RP);
            Log.Add('save2:ret');
            Error('NOERR');
        end;
        Log.Add('save2[' + GetLastErrorText() + ']');
        Files('b');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWrite(var RP: TestRequestPage "RPS Rep")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HNothing(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HLeft(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        if Log.Get('round') = '' then begin
            Log.Put('round', '2');
            asserterror begin
                Act(RP);
                Error('NOERR');
            end;
            Log.Add('save[' + GetLastErrorText() + ']');
        end else
            Sec(RP);
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteBefore(var RP: TestRequestPage "RPS Rep")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Act(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteCaught(var RP: TestRequestPage "RPS Rep")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        asserterror begin
            Row.Id := 9;
            Row.Txt := 'z';
            Row.Insert();
            Log.Add('ins:ret');
            Error('NOERR');
        end;
        Log.Add('ins[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteCommit(var RP: TestRequestPage "RPS Rep")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Commit();
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HSeenT(var RP: TestRequestPage "RPS Rep")
    var
        Flag: Record "RPS Flag";
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('flag=' + Format(Flag.Get(1)));
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HFilter(var RP: TestRequestPage "RPS Rep")
    begin
        Log.Add('H0');
        Act(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            RP.T.SetFilter(Txt, 'b');
            Log.Add('flt:ret');
            Error('NOERR');
        end;
        Log.Add('flt[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    local procedure ActP(var RP: TestRequestPage "RPS Proc")
    begin
        case Log.Get('act') of
            'XML':
                RP.SaveAsXml(FilePath('p'), FilePath('d'));
            'PDF':
                RP.SaveAsPdf(FilePath('f'));
            'XLS':
                RP.SaveAsExcel(FilePath('f'));
            'DOC':
                RP.SaveAsWord(FilePath('f'));
            'OK':
                RP.OK().Invoke();
            'CAN':
                RP.Cancel().Invoke();
        end;
    end;

    local procedure SecP(var RP: TestRequestPage "RPS Proc")
    begin
        case Log.Get('act2') of
            'XML':
                RP.SaveAsXml(FilePath('p2'), FilePath('d2'));
            'PDF':
                RP.SaveAsPdf(FilePath('f2'));
            'XLS':
                RP.SaveAsExcel(FilePath('f2'));
            'DOC':
                RP.SaveAsWord(FilePath('f2'));
            'OK':
                RP.OK().Invoke();
            'CAN':
                RP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HPlainP(var RP: TestRequestPage "RPS Proc")
    begin
        Log.Add('H0');
        ActP(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HAssertP(var RP: TestRequestPage "RPS Proc")
    begin
        Log.Add('H0');
        asserterror begin
            ActP(RP);
            Log.Add('save:ret');
            Error('NOERR');
        end;
        Log.Add('save[' + GetLastErrorText() + ']');
        Files('a');
        Log.Add('H2');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HFieldP(var RP: TestRequestPage "RPS Proc")
    begin
        Log.Add('H0');
        ActP(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            RP.Thr.SetValue(3);
            Log.Add('set:ret');
            Error('NOERR');
        end;
        Log.Add('set[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HTwoP(var RP: TestRequestPage "RPS Proc")
    begin
        Log.Add('H0');
        ActP(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            SecP(RP);
            Log.Add('save2:ret');
            Error('NOERR');
        end;
        Log.Add('save2[' + GetLastErrorText() + ']');
        Files('b');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteP(var RP: TestRequestPage "RPS Proc")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        ActP(RP);
        Log.Add('H1');
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HNothingP(var RP: TestRequestPage "RPS Proc")
    begin
        Log.Add('H0');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HLeftP(var RP: TestRequestPage "RPS Proc")
    begin
        Log.Add('H0');
        if Log.Get('round') = '' then begin
            Log.Put('round', '2');
            asserterror begin
                ActP(RP);
                Error('NOERR');
            end;
            Log.Add('save[' + GetLastErrorText() + ']');
        end else
            SecP(RP);
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteBeforeP(var RP: TestRequestPage "RPS Proc")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        ActP(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteCaughtP(var RP: TestRequestPage "RPS Proc")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        ActP(RP);
        Log.Add('H1');
        asserterror begin
            Row.Id := 9;
            Row.Txt := 'z';
            Row.Insert();
            Log.Add('ins:ret');
            Error('NOERR');
        end;
        Log.Add('ins[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteCommitP(var RP: TestRequestPage "RPS Proc")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        ActP(RP);
        Log.Add('H1');
        Commit();
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Log.Add('Hend');
        Files('e');
    end;

    local procedure ActN(var RP: TestRequestPage "RPS NoRp")
    begin
        case Log.Get('act') of
            'XML':
                RP.SaveAsXml(FilePath('p'), FilePath('d'));
            'PDF':
                RP.SaveAsPdf(FilePath('f'));
            'XLS':
                RP.SaveAsExcel(FilePath('f'));
            'DOC':
                RP.SaveAsWord(FilePath('f'));
            'OK':
                RP.OK().Invoke();
            'CAN':
                RP.Cancel().Invoke();
        end;
    end;

    local procedure SecN(var RP: TestRequestPage "RPS NoRp")
    begin
        case Log.Get('act2') of
            'XML':
                RP.SaveAsXml(FilePath('p2'), FilePath('d2'));
            'PDF':
                RP.SaveAsPdf(FilePath('f2'));
            'XLS':
                RP.SaveAsExcel(FilePath('f2'));
            'DOC':
                RP.SaveAsWord(FilePath('f2'));
            'OK':
                RP.OK().Invoke();
            'CAN':
                RP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HPlainN(var RP: TestRequestPage "RPS NoRp")
    begin
        Log.Add('H0');
        ActN(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HAssertN(var RP: TestRequestPage "RPS NoRp")
    begin
        Log.Add('H0');
        asserterror begin
            ActN(RP);
            Log.Add('save:ret');
            Error('NOERR');
        end;
        Log.Add('save[' + GetLastErrorText() + ']');
        Files('a');
        Log.Add('H2');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HFieldN(var RP: TestRequestPage "RPS NoRp")
    begin
        Log.Add('H0');
        ActN(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            RP.Thr.SetValue(3);
            Log.Add('set:ret');
            Error('NOERR');
        end;
        Log.Add('set[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HTwoN(var RP: TestRequestPage "RPS NoRp")
    begin
        Log.Add('H0');
        ActN(RP);
        Log.Add('H1');
        Files('a');
        asserterror begin
            SecN(RP);
            Log.Add('save2:ret');
            Error('NOERR');
        end;
        Log.Add('save2[' + GetLastErrorText() + ']');
        Files('b');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteN(var RP: TestRequestPage "RPS NoRp")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        ActN(RP);
        Log.Add('H1');
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HNothingN(var RP: TestRequestPage "RPS NoRp")
    begin
        Log.Add('H0');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HLeftN(var RP: TestRequestPage "RPS NoRp")
    begin
        Log.Add('H0');
        if Log.Get('round') = '' then begin
            Log.Put('round', '2');
            asserterror begin
                ActN(RP);
                Error('NOERR');
            end;
            Log.Add('save[' + GetLastErrorText() + ']');
        end else
            SecN(RP);
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteBeforeN(var RP: TestRequestPage "RPS NoRp")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        ActN(RP);
        Log.Add('H1');
        Files('a');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteCaughtN(var RP: TestRequestPage "RPS NoRp")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        ActN(RP);
        Log.Add('H1');
        asserterror begin
            Row.Id := 9;
            Row.Txt := 'z';
            Row.Insert();
            Log.Add('ins:ret');
            Error('NOERR');
        end;
        Log.Add('ins[' + GetLastErrorText() + ']');
        Log.Add('Hend');
        Files('e');
    end;

    [RequestPageHandler]
    procedure HWriteCommitN(var RP: TestRequestPage "RPS NoRp")
    var
        Row: Record "RPS Row";
    begin
        Log.Add('H0');
        ActN(RP);
        Log.Add('H1');
        Commit();
        Row.Id := 9;
        Row.Txt := 'z';
        Row.Insert();
        Log.Add('ins');
        Log.Add('Hend');
        Files('e');
    end;

    local procedure Run(Entry: Text)
    var
        Rep: Report "RPS Rep";
        Params: Text;
    begin
        case Entry of
            'R':
                Report.Run(Report::"RPS Rep");
            'M':
                Report.RunModal(Report::"RPS Rep");
            'V':
                Rep.Run();
            'Q':
                begin
                    Params := Report.RunRequestPage(Report::"RPS Rep");
                    if Params = '' then
                        Log.Add('Qempty')
                    else
                        Log.Add('Qxml');
                end;
        end;
    end;

    local procedure RunProc(Entry: Text)
    var
        Rep: Report "RPS Proc";
        Params: Text;
    begin
        case Entry of
            'R':
                Report.Run(Report::"RPS Proc");
            'M':
                Report.RunModal(Report::"RPS Proc");
            'V':
                Rep.Run();
            'Q':
                begin
                    Params := Report.RunRequestPage(Report::"RPS Proc");
                    if Params = '' then
                        Log.Add('Qempty')
                    else
                        Log.Add('Qxml');
                end;
        end;
    end;

    local procedure RunNoRp(Entry: Text)
    var
        Rep: Report "RPS NoRp";
        Params: Text;
    begin
        case Entry of
            'R':
                Report.Run(Report::"RPS NoRp");
            'M':
                Report.RunModal(Report::"RPS NoRp");
            'V':
                Rep.Run();
            'Q':
                begin
                    Params := Report.RunRequestPage(Report::"RPS NoRp");
                    if Params = '' then
                        Log.Add('Qempty')
                    else
                        Log.Add('Qxml');
                end;
        end;
    end;
}
