// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/report/devenv-oninitreport-report-trigger
// Scope: in-scope (OnPrem only: the Report.SaveAs... methods that take a file name are Scope = OnPrem)
// Fixtures used: H8InitStateFixtures.al, H8InitStateLogs.al, table "H8 Row" of H8HtmlSaveFixtures.al, Assert
// Probe (al-runner issue 8074): when a report variable counts as initialized, and what CurrReport.Quit in
// OnInitReport leaves behind. BC versions: 27 - 29. Observed on BC 28.5 with a standalone app.
// A cell is <first use><next use>: the first use runs under mode First, the next use under mode Second, then p once
// more under mode 0. Uses: p F() (returns a global, writes a row), r UseRequestPage(false), q UseRequestPage(true),
// v SetTableView, n Run, m RunModal, e Execute(''), x Execute(parameters), o RunRequestPage, k Print(''),
// h SaveAs Html as a statement, H the same with its result used, l SaveAs Xml, f Pdf, c Excel, w Word,
// X SaveAsXml, F SaveAsPdf.
// A step is <use><result><error><log><rows>; log: i(Own,P) is an OnInitReport run, d OnPreDataItem, H the request
// page handler. Errors: !B 'init boom', !N ReportNoLayout, !U ReportUnsupportedFormat, !R ObjectHasAlreadyBeenRun.
// Not measured: Run, RunModal and RunRequestPage after OnInitReport wrote a row and quit on the report with a request
//   page, and RunRequestPage after a quit on any report (BC stops the transaction there); UseRequestPage(true),
//   RunModal, Execute with parameters, RunRequestPage, Print and the Pdf, Excel, Word and file saves as next use;
//   ClearAll and CLEAR; BC 27 and 29 (corpus CI runs them).

codeunit 98983 "H8 Init State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "H8 State Log";
        FirstStep: Text;

    local procedure Err(): Text
    begin
        if GetLastErrorText() = 'NOERR' then
            exit('');
        if (GetLastErrorCode() = 'Dialog') and (GetLastErrorText() = 'init boom') then
            exit('!B');
        case GetLastErrorCode() of
            'ReportNoLayout':
                exit('!N');
            'ReportUnsupportedFormat':
                exit('!U');
            'ObjectHasAlreadyBeenRun':
                exit('!R');
        end;
        exit('!{' + GetLastErrorCode() + ':' + GetLastErrorText() + '}');
    end;

    local procedure B(V: Boolean): Text
    begin
        if V then
            exit('=T');
        exit('=F');
    end;

    local procedure NewName(Ext: Text): Text
    var
        FileName: Text;
    begin
        FileName := TemporaryPath() + 'h8-8074-state.' + Ext;
        if File.Exists(FileName) then
            File.Erase(FileName);
        exit(FileName);
    end;

    local procedure Parameters(): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters><DataItems></DataItems></ReportParameters>');
    end;

    local procedure OpPage(var Rep: Report "H8 S Page"; K: Text; var O: OutStream; var Res: Text)
    var
        Num: Record Integer;
    begin
        case K of
            'p':
                Res := '=' + Rep.F();
            'r':
                Rep.UseRequestPage(false);
            'q':
                Rep.UseRequestPage(true);
            'v':
                begin
                    Num.SetRange(Number, 1, 2);
                    Rep.SetTableView(Num);
                end;
            'n':
                Rep.Run();
            'm':
                Rep.RunModal();
            'e':
                Rep.Execute('');
            'x':
                Rep.Execute(Parameters());
            'o':
                Res := '=' + Rep.RunRequestPage();
            'k':
                Rep.Print('');
            'h':
                Rep.SaveAs('', ReportFormat::Html, O);
            'H':
                Res := B(Rep.SaveAs('', ReportFormat::Html, O));
            'l':
                Rep.SaveAs('', ReportFormat::Xml, O);
            'f':
                Rep.SaveAs('', ReportFormat::Pdf, O);
            'c':
                Rep.SaveAs('', ReportFormat::Excel, O);
            'w':
                Rep.SaveAs('', ReportFormat::Word, O);
            'X':
                Rep.SaveAsXml(NewName('xml'));
            'F':
                Rep.SaveAsPdf(NewName('pdf'));
        end;
    end;

    local procedure OpRdlc(var Rep: Report "H8 S Rdlc"; K: Text; var O: OutStream; var Res: Text)
    var
        Num: Record Integer;
    begin
        case K of
            'p':
                Res := '=' + Rep.F();
            'r':
                Rep.UseRequestPage(false);
            'q':
                Rep.UseRequestPage(true);
            'v':
                begin
                    Num.SetRange(Number, 1, 2);
                    Rep.SetTableView(Num);
                end;
            'n':
                Rep.Run();
            'm':
                Rep.RunModal();
            'e':
                Rep.Execute('');
            'x':
                Rep.Execute(Parameters());
            'o':
                Res := '=' + Rep.RunRequestPage();
            'k':
                Rep.Print('');
            'h':
                Rep.SaveAs('', ReportFormat::Html, O);
            'H':
                Res := B(Rep.SaveAs('', ReportFormat::Html, O));
            'l':
                Rep.SaveAs('', ReportFormat::Xml, O);
            'f':
                Rep.SaveAs('', ReportFormat::Pdf, O);
            'c':
                Rep.SaveAs('', ReportFormat::Excel, O);
            'w':
                Rep.SaveAs('', ReportFormat::Word, O);
            'X':
                Rep.SaveAsXml(NewName('xml'));
            'F':
                Rep.SaveAsPdf(NewName('pdf'));
        end;
    end;

    local procedure Step(WithPage: Boolean; var PageRep: Report "H8 S Page"; var RdlcRep: Report "H8 S Rdlc"; K: Text; var O: OutStream): Text
    var
        Row: Record "H8 Row";
        Res: Text;
        Rows: Text;
    begin
        ClearLastError();
        asserterror
        begin
            if WithPage then
                OpPage(PageRep, K, O, Res)
            else
                OpRdlc(RdlcRep, K, O, Res);
            if not Row.IsEmpty() then
                Rows := '#' + Format(Row.Count());
            Error('NOERR');
        end;
        exit(K + Res + Err() + Log.Take() + Rows + ';');
    end;

    // Returns the steps of the next use and of the last p; the first step goes to FirstStep.
    local procedure Cell(WithPage: Boolean; First: Integer; Second: Integer; K1: Text; K2: Text): Text
    var
        PageRep: Report "H8 S Page";
        RdlcRep: Report "H8 S Rdlc";
        TempRow: Record "H8 Row" temporary;
        O: OutStream;
        R: Text;
    begin
        TempRow.Data.CreateOutStream(O);
        Log.Take();
        Log.SetMode(First);
        FirstStep := Step(WithPage, PageRep, RdlcRep, K1, O);
        Log.SetMode(Second);
        R := Step(WithPage, PageRep, RdlcRep, K2, O);
        Log.SetMode(0);
        exit(R + Step(WithPage, PageRep, RdlcRep, 'p', O));
    end;

    // Every first use of Firsts, then the next use K2. A FirstLog that starts with the use itself is not repeated.
    local procedure Check(WithPage: Boolean; First: Integer; Second: Integer; Firsts: Text; FirstLog: Text; K2: Text; Expected: Text)
    var
        Actual: Text;
        ExpectedFirst: Text;
        K1: Text;
        i: Integer;
    begin
        for i := 1 to StrLen(Firsts) do begin
            K1 := CopyStr(Firsts, i, 1);
            Actual := Cell(WithPage, First, Second, K1, K2);
            ExpectedFirst := K1 + FirstLog + ';';
            if (K1 = 'H') and (First = 2) then
                ExpectedFirst := 'H=F' + FirstLog + ';';
            if (K1 = 'p') and (First = 2) then
                ExpectedFirst := 'p=o,p' + FirstLog + ';';
            Assert.AreEqual(ExpectedFirst + Expected, FirstStep + Actual, K1 + K2);
        end;
    end;

    local procedure AllUses(): Text
    begin
        exit('prqvnmexokhHlfcwXF');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Page_RaiseThenReturns()
    begin
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'p', 'p=o,pi(,)#1;p=o,pp#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'r', 'ri(,);p=o,p#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'v', 'vi(,);p=o,p#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'h', 'h!Ni(,);p=o,p#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'H', 'H=Fi(,);p=o,p#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'n', 'ni(,)H;p=o,pi(,)#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'e', 'e!Ni(,);p=o,p#1;');
        Check(true, 1, 0, AllUses(), '!Bi(,)', 'l', 'li(,)d;p=o,p#1;');
    end;

    [Test]
    procedure Rdlc_RaiseThenReturns()
    begin
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'p', 'p=o,pi(,)#1;p=o,pp#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'r', 'ri(,);p=o,p#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'v', 'vi(,);p=o,p#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'h', 'h!Ui(,);p=o,p#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'H', 'H=Fi(,);p=o,p#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'n', 'ni(,)d;p=o,pi(,)#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'e', 'ei(,)d;p=o,p#1;');
        Check(false, 1, 0, AllUses(), '!Bi(,)', 'l', 'li(,)d;p=o,p#1;');
    end;

    local procedure RaiseTwice(WithPage: Boolean)
    var
        Nexts: Text;
        K2: Text;
        i: Integer;
    begin
        Nexts := 'prvhHnel';
        for i := 1 to StrLen(Nexts) do begin
            K2 := CopyStr(Nexts, i, 1);
            Check(WithPage, 1, 1, AllUses(), '!Bi(,)', K2, K2 + '!Bi(,);p=o,pi(,)#1;');
        end;
    end;

    [Test]
    procedure Page_RaiseTwice()
    begin
        RaiseTwice(true);
    end;

    [Test]
    procedure Rdlc_RaiseTwice()
    begin
        RaiseTwice(false);
    end;

    // Run is left out for the report with a request page: see "Not measured".
    local procedure RaiseThenQuits(WithPage: Boolean)
    begin
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'p', 'p=o,pi(,)#2;p=o,pp#1;');
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'r', 'ri(,)#1;p=o,p#1;');
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'v', 'vi(,)#1;p=o,p#1;');
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'h', 'hi(,)#1;p=o,p#1;');
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'H', 'H=Fi(,)#1;p=o,p#1;');
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'e', 'ei(,)#1;p=o,p#1;');
        Check(WithPage, 1, 2, AllUses(), '!Bi(,)', 'l', 'li(,)#1;p=o,p#1;');
    end;

    [Test]
    procedure Page_RaiseThenQuits()
    begin
        RaiseThenQuits(true);
    end;

    [Test]
    procedure Rdlc_RaiseThenQuits()
    begin
        RaiseThenQuits(false);
        Check(false, 1, 2, AllUses(), '!Bi(,)', 'n', 'ni(,)#1;p=o,pi(,)#1;');
    end;

    // The first use quits. Procedures keep running on the same globals; no later use runs OnInitReport again.
    local procedure QuitThenProcedure(WithPage: Boolean)
    begin
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'p', 'p=o,pp#1;p=o,ppp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'r', 'r;p=o,pp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'v', 'v;p=o,pp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'h', 'h;p=o,pp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'H', 'H=F;p=o,pp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'e', 'e;p=o,pp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'l', 'l;p=o,pp#1;');
        Check(WithPage, 2, 0, 'p', 'i(,)#2', 'n', 'n;p=o,pi(,)#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'p', 'p=o,p#1;p=o,pp#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'r', 'r;p=o,p#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'h', 'h;p=o,p#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'H', 'H=F;p=o,p#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'e', 'e;p=o,p#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'l', 'l;p=o,p#1;');
        Check(WithPage, 2, 0, 'rqv', 'i(,)#1', 'n', 'n;p=o,pi(,)#1;');
    end;

    // The first use is a save, Execute or Print that quit: the variable counts as run.
    local procedure QuitThenRunAgain(WithPage: Boolean; Uses: Text)
    begin
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'p', 'p=o,p#1;p=o,pp#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'r', 'r;p=o,p#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'v', 'v;p=o,p#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'h', 'h!R;p=o,p#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'H', 'H=F;p=o,p#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'e', 'e!R;p=o,p#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'l', 'l!R;p=o,p#1;');
        Check(WithPage, 2, 0, Uses, 'i(,)#1', 'n', 'n!R;p=o,pi(,)#1;');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Page_Quit()
    begin
        QuitThenProcedure(true);
        QuitThenRunAgain(true, 'exkhHlfcwXF');
        // The request page handler has to run once in this test.
        Check(true, 1, 0, 'p', '!Bi(,)', 'n', 'ni(,)H;p=o,pi(,)#1;');
    end;

    [Test]
    procedure Rdlc_Quit()
    begin
        QuitThenProcedure(false);
        QuitThenRunAgain(false, 'mexkhHlfcwXF');
        // Run resets the variable, also when it quit.
        Check(false, 2, 0, 'n', 'i(,)#1', 'p', 'p=o,pi(,)#1;p=o,pp#1;');
        Check(false, 2, 0, 'n', 'i(,)#1', 'r', 'ri(,);p=o,p#1;');
        Check(false, 2, 0, 'n', 'i(,)#1', 'h', 'h!Ui(,);p=o,p#1;');
        Check(false, 2, 0, 'n', 'i(,)#1', 'H', 'H=Fi(,);p=o,p#1;');
        Check(false, 2, 0, 'n', 'i(,)#1', 'e', 'ei(,)d;p=o,p#1;');
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "H8 S Page")
    begin
        Log.Add('H');
        RequestPage.Cancel().Invoke();
    end;
}
