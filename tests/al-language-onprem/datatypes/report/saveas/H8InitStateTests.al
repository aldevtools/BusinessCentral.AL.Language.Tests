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
//   page, and RunRequestPage after a quit on any report (BC stops the transaction there); the file saves as next use
//   after a raise; ClearAll; BC 27 and 29 (corpus CI runs them).
//
// The Table_ tests run every sequence of p, n, e, h, H, l on one variable for three reports: Rdlc (no request page),
// RdlcPage (RDLC and a request page), Page (request page, no layout). Expected() is the state machine those cells follow:
//   new or reset: OnInitReport runs at the next use, on empty globals. An error leaves the variable new. A return
//     or CurrReport.Quit initializes it.
//   p runs its body in every initialized state.
//   n, e, h, H, l do nothing after a Quit, else their normal work and error. All of them but n mark the variable
//     as run, after a Quit and after their own format or layout error too.
//   run: n, e, h, l raise ObjectHasAlreadyBeenRun, H returns false.
//   n resets the variable, whatever its outcome.
// Left out of the cells with a row written before the Quit, on the reports with a request page: n as the first use and
// as the use that quits in a rerun (BC stops the transaction there).
//
// The tests after the Table_ tests use Check(), one call per measured cell, with these uses: p, n, e, H as above,
// S SetTableView, u/U UseRequestPage(false/true), M RunModal, R RunRequestPage, E Execute with parameters, P Print,
// f/F Pdf, x/X Excel, w/W Word (small: statement, capital: result used), L Xml used, g a global read through a
// procedure, a Language read, b Language write, c Clear, o ObjectId. A used save also logs the last error code, and
// !T is "An error occurred and the transaction is stopped". WriteAt is the step before which the test writes a row.
// These cells were measured on BC 28.5 with a standalone app.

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

    // The state machine of the header. Kind: 1 Rdlc, 2 RdlcPage, 3 Page. Modes holds the OnInitReport mode of each use.
    local procedure Expected(Kind: Integer; Seq: Text; Modes: Text): Text
    var
        Initialized: Boolean;
        Quitted: Boolean;
        HasRun: Boolean;
        P: Text;
        K: Text;
        Mode: Text;
        Res: Text;
        Error_: Text;
        Trace: Text;
        Rows: Integer;
        Result: Text;
        i: Integer;
    begin
        for i := 1 to StrLen(Seq) do begin
            K := CopyStr(Seq, i, 1);
            Mode := CopyStr(Modes, i, 1);
            Res := '';
            Error_ := '';
            Trace := '';
            Rows := 0;
            if not Initialized then begin
                P := '';
                Trace := 'i(,)';
                if Mode = '1' then
                    Error_ := '!B'
                else begin
                    Initialized := true;
                    Quitted := (Mode = '2') or (Mode = '3');
                    if Mode = '2' then
                        Rows += 1;
                end;
            end;
            if Error_ = '' then
                if K = 'p' then begin
                    P += 'p';
                    Rows += 1;
                    Res := '=o,' + P;
                end else begin
                    if HasRun then begin
                        if K = 'H' then
                            Res := '=F'
                        else
                            Error_ := '!R';
                    end else
                        if Quitted then begin
                            if K = 'H' then
                                Res := '=F';
                        end else
                            case K of
                                'n':
                                    if Kind = 1 then
                                        Trace += 'd'
                                    else
                                        Trace += 'H';
                                'e':
                                    if Kind = 3 then
                                        Error_ := '!N'
                                    else
                                        Trace += 'd';
                                'h':
                                    if Kind = 3 then
                                        Error_ := '!N'
                                    else
                                        Error_ := '!U';
                                'H':
                                    Res := '=F';
                                'l':
                                    Trace += 'd';
                            end;
                    if K <> 'n' then
                        HasRun := true;
                end;
            if K = 'n' then begin
                Initialized := false;
                Quitted := false;
                HasRun := false;
            end;
            Result += K + Res + Error_ + Trace;
            if Rows > 0 then
                Result += '#' + Format(Rows);
            Result += ';';
        end;
        exit(Result);
    end;

    local procedure OpRdlcPage(var Rep: Report "H8 S RdlcPage"; K: Text; var O: OutStream; var Res: Text)
    begin
        case K of
            'p':
                Res := '=' + Rep.F();
            'n':
                Rep.Run();
            'e':
                Rep.Execute('');
            'h':
                Rep.SaveAs('', ReportFormat::Html, O);
            'H':
                Res := B(Rep.SaveAs('', ReportFormat::Html, O));
            'l':
                Rep.SaveAs('', ReportFormat::Xml, O);
        end;
    end;

    // All uses of one sequence on a new variable.
    local procedure Sequence(Kind: Integer; Seq: Text; Modes: Text)
    var
        RdlcRep: Report "H8 S Rdlc";
        RdlcPageRep: Report "H8 S RdlcPage";
        PageRep: Report "H8 S Page";
        Row: Record "H8 Row";
        TempRow: Record "H8 Row" temporary;
        O: OutStream;
        K: Text;
        Res: Text;
        Rows: Text;
        Actual: Text;
        Mode: Integer;
        i: Integer;
    begin
        TempRow.Data.CreateOutStream(O);
        Log.Take();
        for i := 1 to StrLen(Seq) do begin
            K := CopyStr(Seq, i, 1);
            Evaluate(Mode, CopyStr(Modes, i, 1));
            Log.SetMode(Mode);
            Res := '';
            Rows := '';
            ClearLastError();
            asserterror
            begin
                case Kind of
                    1:
                        OpRdlc(RdlcRep, K, O, Res);
                    2:
                        OpRdlcPage(RdlcPageRep, K, O, Res);
                    3:
                        OpPage(PageRep, K, O, Res);
                end;
                if not Row.IsEmpty() then
                    Rows := '#' + Format(Row.Count());
                Error('NOERR');
            end;
            Actual += K + Res + Err() + Log.Take() + Rows + ';';
        end;
        Assert.AreEqual(Expected(Kind, Seq, Modes), Actual, Seq + ' modes ' + Modes);
    end;

    // Every sequence with one use of each set, in order. A set of one letter holds that use fixed.
    local procedure Cells(Kind: Integer; Modes: Text; Set1: Text; Set2: Text; Set3: Text; Set4: Text)
    var
        a: Integer;
        b2: Integer;
        c: Integer;
        d: Integer;
    begin
        for a := 1 to StrLen(Set1) do
            for b2 := 1 to StrLen(Set2) do
                for c := 1 to StrLen(Set3) do
                    for d := 1 to StrLen(Set4) do
                        Sequence(Kind, CopyStr(Set1, a, 1) + CopyStr(Set2, b2, 1) + CopyStr(Set3, c, 1) + CopyStr(Set4, d, 1), Modes);
    end;

    local procedure Three(Kind: Integer; Modes: Text)
    var
        a: Integer;
        b2: Integer;
        c: Integer;
        U: Text;
    begin
        U := 'pnehHl';
        for a := 1 to StrLen(U) do
            for b2 := 1 to StrLen(U) do
                for c := 1 to StrLen(U) do
                    Sequence(Kind, CopyStr(U, a, 1) + CopyStr(U, b2, 1) + CopyStr(U, c, 1), Modes);
    end;

    // The uses that can follow a row written before the Quit.
    local procedure AfterRow(Kind: Integer): Text
    begin
        if Kind = 1 then
            exit('pnehHl');
        exit('pehHl');
    end;

    local procedure QuitFirst(Kind: Integer)
    var
        a: Integer;
        b2: Integer;
        U: Text;
        Firsts: Text;
    begin
        Three(Kind, '300');
        U := 'pnehHl';
        Firsts := AfterRow(Kind);
        for a := 1 to StrLen(Firsts) do
            for b2 := 1 to StrLen(U) do
                Sequence(Kind, CopyStr(Firsts, a, 1) + CopyStr(U, b2, 1) + 'p', '200');
    end;

    // The first use raises, the second quits.
    local procedure QuitInRerun(Kind: Integer)
    var
        a: Integer;
        b2: Integer;
        U: Text;
        Seconds: Text;
    begin
        U := 'pnehHl';
        Cells(Kind, '1300', 'p', U, U, U);
        Cells(Kind, '1300', U, U, U, 'p');
        Seconds := AfterRow(Kind);
        for a := 1 to StrLen(Seconds) do
            for b2 := 1 to StrLen(U) do
                Sequence(Kind, 'p' + CopyStr(Seconds, a, 1) + CopyStr(U, b2, 1), '120');
    end;

    [Test]
    procedure Table_Rdlc_Returned()
    begin
        Three(1, '000');
    end;

    [Test]
    procedure Table_Rdlc_RaisedOnce()
    begin
        Three(1, '100');
    end;

    [Test]
    procedure Table_Rdlc_RaisedTwice()
    begin
        Three(1, '110');
    end;

    [Test]
    procedure Table_Rdlc_QuitFirst()
    begin
        QuitFirst(1);
    end;

    [Test]
    procedure Table_Rdlc_QuitInRerun()
    begin
        QuitInRerun(1);
    end;

    [Test]
    [HandlerFunctions('RdlcPageHandler')]
    procedure Table_RdlcPage_Returned()
    begin
        Three(2, '000');
    end;

    [Test]
    [HandlerFunctions('RdlcPageHandler')]
    procedure Table_RdlcPage_RaisedOnce()
    begin
        Three(2, '100');
    end;

    [Test]
    [HandlerFunctions('RdlcPageHandler')]
    procedure Table_RdlcPage_RaisedTwice()
    begin
        Three(2, '110');
    end;

    [Test]
    [HandlerFunctions('RdlcPageHandler')]
    procedure Table_RdlcPage_QuitFirst()
    begin
        QuitFirst(2);
    end;

    [Test]
    [HandlerFunctions('RdlcPageHandler')]
    procedure Table_RdlcPage_QuitInRerun()
    begin
        QuitInRerun(2);
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Table_Page_Returned()
    begin
        Three(3, '000');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Table_Page_RaisedOnce()
    begin
        Three(3, '100');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Table_Page_RaisedTwice()
    begin
        Three(3, '110');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Table_Page_QuitFirst()
    begin
        QuitFirst(3);
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Table_Page_QuitInRerun()
    begin
        QuitInRerun(3);
    end;

    local procedure ErrStop(): Text
    begin
        if (GetLastErrorCode() = 'DB:Ok') and (StrPos(GetLastErrorText(), 'An error occurred and the transaction is stopped.') = 1) then
            exit('!T');
        exit(Err());
    end;

    local procedure Used(V: Boolean): Text
    begin
        if GetLastErrorCode() + GetLastErrorText() <> '' then
            exit(B(V) + '{' + GetLastErrorCode() + '}');
        exit(B(V));
    end;

    local procedure Params(Id: Text; Name: Text): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + Name + '" id="' + Id + '"><DataItems></DataItems></ReportParameters>');
    end;

    local procedure UseRdlc(var Rep: Report "H8 S Rdlc"; K: Text; var O: OutStream; var Res: Text)
    var
        Num: Record Integer;
    begin
        case K of
            'p':
                Res := '=' + Rep.F();
            'n':
                Rep.Run();
            'e':
                Rep.Execute('');
            'H':
                Res := Used(Rep.SaveAs('', ReportFormat::Html, O));
            'S':
                Rep.SetTableView(Num);
            'u':
                Rep.UseRequestPage(false);
            'U':
                Rep.UseRequestPage(true);
            'M':
                Rep.RunModal();
            'R':
                if Rep.RunRequestPage() = '' then
                    Res := '=empty'
                else
                    Res := '=xml';
            'E':
                Rep.Execute(Params('98979', 'H8 S Rdlc'));
            'P':
                Rep.Print('');
            'f':
                Rep.SaveAs('', ReportFormat::Pdf, O);
            'F':
                Res := Used(Rep.SaveAs('', ReportFormat::Pdf, O));
            'x':
                Rep.SaveAs('', ReportFormat::Excel, O);
            'X':
                Res := Used(Rep.SaveAs('', ReportFormat::Excel, O));
            'w':
                Rep.SaveAs('', ReportFormat::Word, O);
            'W':
                Res := Used(Rep.SaveAs('', ReportFormat::Word, O));
            'L':
                Res := Used(Rep.SaveAs('', ReportFormat::Xml, O));
            'g':
                Res := '=' + Rep.G();
            'a':
                Res := '=' + Format(Rep.Language);
            'b':
                Rep.Language := 1030;
            'c':
                Clear(Rep);
            'o':
                Res := '=' + Rep.ObjectId(false);
        end;
    end;

    local procedure UseRdlcPage(var Rep: Report "H8 S RdlcPage"; K: Text; var O: OutStream; var Res: Text)
    var
        Num: Record Integer;
    begin
        case K of
            'p':
                Res := '=' + Rep.F();
            'n':
                Rep.Run();
            'e':
                Rep.Execute('');
            'H':
                Res := Used(Rep.SaveAs('', ReportFormat::Html, O));
            'S':
                Rep.SetTableView(Num);
            'u':
                Rep.UseRequestPage(false);
            'U':
                Rep.UseRequestPage(true);
            'M':
                Rep.RunModal();
            'R':
                if Rep.RunRequestPage() = '' then
                    Res := '=empty'
                else
                    Res := '=xml';
            'E':
                Rep.Execute(Params('98972', 'H8 S RdlcPage'));
            'F':
                Res := Used(Rep.SaveAs('', ReportFormat::Pdf, O));
            'X':
                Res := Used(Rep.SaveAs('', ReportFormat::Excel, O));
            'W':
                Res := Used(Rep.SaveAs('', ReportFormat::Word, O));
            'L':
                Res := Used(Rep.SaveAs('', ReportFormat::Xml, O));
            'c':
                Clear(Rep);
        end;
    end;

    local procedure UsePage(var Rep: Report "H8 S Page"; K: Text; var O: OutStream; var Res: Text)
    var
        Num: Record Integer;
    begin
        case K of
            'p':
                Res := '=' + Rep.F();
            'n':
                Rep.Run();
            'e':
                Rep.Execute('');
            'H':
                Res := Used(Rep.SaveAs('', ReportFormat::Html, O));
            'S':
                Rep.SetTableView(Num);
            'u':
                Rep.UseRequestPage(false);
            'U':
                Rep.UseRequestPage(true);
            'M':
                Rep.RunModal();
            'R':
                if Rep.RunRequestPage() = '' then
                    Res := '=empty'
                else
                    Res := '=xml';
            'E':
                Rep.Execute(Params('98978', 'H8 S Page'));
            'F':
                Res := Used(Rep.SaveAs('', ReportFormat::Pdf, O));
            'X':
                Res := Used(Rep.SaveAs('', ReportFormat::Excel, O));
            'W':
                Res := Used(Rep.SaveAs('', ReportFormat::Word, O));
            'L':
                Res := Used(Rep.SaveAs('', ReportFormat::Xml, O));
            'c':
                Clear(Rep);
        end;
    end;

    // One measured cell on a new variable of one report: 1 Rdlc, 2 RdlcPage, 3 Page. Modes holds one mode per use.
    local procedure Check(Kind: Integer; Seq: Text; Modes: Text; WriteAt: Integer; Expected: Text)
    var
        RdlcRep: Report "H8 S Rdlc";
        RdlcPageRep: Report "H8 S RdlcPage";
        PageRep: Report "H8 S Page";
        Row: Record "H8 Row";
        TempRow: Record "H8 Row" temporary;
        O: OutStream;
        K: Text;
        Res: Text;
        Rows: Text;
        Actual: Text;
        Mode: Integer;
        i: Integer;
    begin
        TempRow.Data.CreateOutStream(O);
        Log.Take();
        for i := 1 to StrLen(Seq) do begin
            K := CopyStr(Seq, i, 1);
            Evaluate(Mode, CopyStr(Modes, i, 1));
            Log.SetMode(Mode);
            Res := '';
            Rows := '';
            ClearLastError();
            asserterror
            begin
                if i = WriteAt then begin
                    Row."Code" := 'W';
                    Row.Insert();
                end;
                case Kind of
                    1:
                        UseRdlc(RdlcRep, K, O, Res);
                    2:
                        UseRdlcPage(RdlcPageRep, K, O, Res);
                    3:
                        UsePage(PageRep, K, O, Res);
                end;
                if not Row.IsEmpty() then
                    Rows := '#' + Format(Row.Count());
                Error('NOERR');
            end;
            Actual += K + Res + ErrStop() + Log.Take() + Rows + ';';
        end;
        Log.SetMode(0);
        Assert.AreEqual(Expected, Actual, Format(Kind) + ' ' + Seq + ' modes ' + Modes);
    end;

    // Uses that work after a Quit in OnInitReport and do not mark the variable as run.
    [Test]
    procedure Uses_ThatWorkAfterQuit()
    begin
        Check(1, 'SHe', '300', 0, 'Si(,);H=F;e!R;');
        Check(1, 'uHe', '300', 0, 'ui(,);H=F;e!R;');
        Check(1, 'UHe', '300', 0, 'Ui(,);H=F;e!R;');
        Check(1, 'gHe', '300', 0, 'g=o,i(,);H=F;e!R;');
        Check(1, 'aHe', '300', 0, 'a=-1i(,);H=F;e!R;');
        Check(1, 'bHe', '300', 0, 'bi(,);H=F;e!R;');
        Check(1, 'oHe', '300', 0, 'o=Report 98979i(,);H=F;e!R;');
        Check(2, 'SHe', '300', 0, 'Si(,);H=F;e!R;');
        Check(2, 'uHe', '300', 0, 'ui(,);H=F;e!R;');
        Check(3, 'SHe', '300', 0, 'Si(,);H=F;e!R;');
        Check(3, 'uHe', '300', 0, 'ui(,);H=F;e!R;');
        Check(1, 'eSHe', '0000', 0, 'ei(,)d;S;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'ebHe', '0000', 0, 'ei(,)d;b;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'eoHe', '0000', 0, 'ei(,)d;o=Report 98979;H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    // After a Quit these are silent (used: false, RunRequestPage: empty) and mark the variable as run.
    [Test]
    procedure Uses_QuitSilentAndRun()
    begin
        Check(1, 'EHe', '300', 0, 'Ei(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'PHe', '300', 0, 'Pi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'fHe', '300', 0, 'fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'FHe', '300', 0, 'F=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'xHe', '300', 0, 'xi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'XHe', '300', 0, 'X=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'wHe', '300', 0, 'wi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'WHe', '300', 0, 'W=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'LHe', '300', 0, 'L=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'EHe', '300', 0, 'Ei(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'RHe', '300', 0, 'R=emptyi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'EHe', '300', 0, 'Ei(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'RHe', '300', 0, 'R=emptyi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'RHe', '300', 0, 'R=emptyi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    procedure Uses_AlreadyRun()
    begin
        Check(1, 'eEHe', '0000', 0, 'ei(,)d;E!R;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'ePHe', '0000', 0, 'ei(,)d;P!R;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'efHe', '0000', 0, 'ei(,)d;f!R;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'eFHe', '0000', 0, 'ei(,)d;F=F{ObjectHasAlreadyBeenRun};H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'eRHe', '0000', 0, 'ei(,)d;R!R;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'eMHe', '0000', 0, 'ei(,)d;M!R;H=F{ReportUnsupportedFormat}i(,);e!R;');
        Check(2, 'eRHe', '0000', 0, 'ei(,)d;R!R;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'eRHe', '0000', 0, 'e!Ni(,);R!R;H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    // A used save after a Quit answers false and leaves no last error; on a run variable it sets ObjectHasAlreadyBeenRun.
    [Test]
    procedure UsedSave_AfterQuit_NoLastError()
    begin
        Check(2, 'FHe', '300', 0, 'F=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'XHe', '300', 0, 'X=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'WHe', '300', 0, 'W=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'LHe', '300', 0, 'L=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'FHe', '300', 0, 'F=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'XHe', '300', 0, 'X=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'WHe', '300', 0, 'W=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'LHe', '300', 0, 'L=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'eFHe', '0000', 0, 'ei(,)d;F=F{ObjectHasAlreadyBeenRun};H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'eFHe', '0000', 0, 'e!Ni(,);F=F{ObjectHasAlreadyBeenRun};H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure RunModal_NewOnlyWhenItRaises()
    begin
        Check(1, 'MHe', '000', 0, 'Mi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'MHe', '300', 0, 'Mi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'MHe', '000', 0, 'Mi(,)H;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'MHe', '300', 0, 'Mi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'eMpe', '0000', 0, 'ei(,)d;M!R;p=o,pi(,)#1;ed;');
        Check(2, 'eMpe', '0000', 0, 'ei(,)d;M!R;p=o,pi(,)#1;ed;');
        Check(3, 'eMpe', '0000', 0, 'e!Ni(,);M!R;p=o,pi(,)#1;e!N;');
    end;

    [Test]
    procedure Run_MakesNew()
    begin
        Check(1, 'Sne', '300', 0, 'Si(,);n;ei(,)d;');
        Check(2, 'Sne', '300', 0, 'Si(,);n;ei(,)d;');
        Check(3, 'Sne', '300', 0, 'Si(,);n;e!Ni(,);');
        Check(1, 'Sne', '000', 0, 'Si(,);nd;ei(,)d;');
        Check(1, 'ne', '00', 0, 'ni(,)d;ei(,)d;');
        Check(1, 'ne', '30', 0, 'ni(,);ei(,)d;');
    end;

    [Test]
    procedure Clear_MakesNew()
    begin
        Check(1, 'ecpe', '0000', 0, 'ei(,)d;c;p=o,pi(,)#1;ed;');
        Check(1, 'ecpe', '3000', 0, 'ei(,);c;p=o,pi(,)#1;ed;');
        Check(3, 'ecpe', '0000', 0, 'e!Ni(,);c;p=o,pi(,)#1;e!N;');
        Check(3, 'ecpe', '3000', 0, 'ei(,);c;p=o,pi(,)#1;e!N;');
        Check(1, 'pcHe', '3000', 0, 'p=o,pi(,)#1;c;H=F{ReportUnsupportedFormat}i(,);e!R;');
        Check(3, 'pcHe', '3000', 0, 'p=o,pi(,)#1;c;H=F{ReportNoLayout}i(,);e!R;');
    end;

    // A rerun by SetTableView or UseRequestPage(false) that quits: the next use is silent.
    [Test]
    procedure RerunQuit_NextUseSilent()
    begin
        Check(1, 'pSne', '1300', 0, 'p!Bi(,);Si(,);n;ei(,)d;');
        Check(1, 'pune', '1300', 0, 'p!Bi(,);ui(,);n;ei(,)d;');
        Check(1, 'pSHe', '1300', 0, 'p!Bi(,);Si(,);H=F;e!R;');
        Check(1, 'puee', '1300', 0, 'p!Bi(,);ui(,);e;e!R;');
        Check(2, 'pSne', '1300', 0, 'p!Bi(,);Si(,);n;ei(,)d;');
        Check(2, 'pune', '1300', 0, 'p!Bi(,);ui(,);n;ei(,)d;');
        Check(2, 'pSHe', '1300', 0, 'p!Bi(,);Si(,);H=F;e!R;');
        Check(2, 'puee', '1300', 0, 'p!Bi(,);ui(,);e;e!R;');
        Check(3, 'pSne', '1300', 0, 'p!Bi(,);Si(,);n;e!Ni(,);');
        Check(3, 'pune', '1300', 0, 'p!Bi(,);ui(,);n;e!Ni(,);');
        Check(3, 'pSHe', '1300', 0, 'p!Bi(,);Si(,);H=F;e!R;');
        Check(3, 'puee', '1300', 0, 'p!Bi(,);ui(,);e;e!R;');
    end;

    // Run after a rerun that quit, with a pending write: the page on stops the transaction, the page off is silent.
    [Test]
    procedure PendingWrite_RunAfterRerunQuit()
    begin
        Check(1, 'pne', '130', 2, 'p!Bi(,);ni(,)#1;ei(,)d;');
        Check(1, 'pUne', '1300', 3, 'p!Bi(,);Ui(,);n!T;ei(,)d;');
        Check(2, 'pne', '130', 2, 'p!Bi(,);n!Ti(,);ei(,)d;');
        Check(2, 'pune', '1300', 3, 'p!Bi(,);ui(,);n#1;ei(,)d;');
        Check(3, 'pne', '130', 2, 'p!Bi(,);n!Ti(,);e!Ni(,);');
        Check(3, 'pune', '1300', 3, 'p!Bi(,);ui(,);n#1;e!Ni(,);');
        Check(1, 'ppne', '1300', 3, 'p!Bi(,);p=o,pi(,)#1;n#1;ei(,)d;');
        Check(1, 'ppUne', '13000', 4, 'p!Bi(,);p=o,pi(,)#1;U;n!T;ei(,)d;');
        Check(2, 'ppne', '1300', 3, 'p!Bi(,);p=o,pi(,)#1;n!T;ei(,)d;');
        Check(2, 'ppune', '13000', 4, 'p!Bi(,);p=o,pi(,)#1;u;n#1;ei(,)d;');
        Check(3, 'ppne', '1300', 3, 'p!Bi(,);p=o,pi(,)#1;n!T;e!Ni(,);');
        Check(3, 'ppune', '13000', 4, 'p!Bi(,);p=o,pi(,)#1;u;n#1;e!Ni(,);');
    end;

    [Test]
    procedure PendingWrite_PageOnAndOff()
    begin
        Check(1, 'ne', '00', 1, 'ni(,)d#1;ei(,)d;');
        Check(1, 'une', '000', 2, 'ui(,);nd#1;ei(,)d;');
        Check(1, 'Une', '000', 2, 'Ui(,);n!T;ei(,)d;');
        Check(1, 'Re', '00', 1, 'R!Ti(,);ed;');
        Check(1, 'uRe', '000', 2, 'ui(,);R!T;ed;');
        Check(1, 'Me', '00', 1, 'Mi(,)d#1;e!R;');
        Check(1, 'uMe', '000', 2, 'ui(,);Md#1;e!R;');
        Check(1, 'eRe', '000', 2, 'ei(,)d;R!T;e!R;');
        Check(1, 'Re', '30', 1, 'R!Ti(,);e;');
        Check(2, 'ne', '00', 1, 'n!Ti(,);ei(,)d;');
        Check(2, 'une', '000', 2, 'ui(,);nd#1;ei(,)d;');
        Check(2, 'Une', '000', 2, 'Ui(,);n!T;ei(,)d;');
        Check(2, 'Re', '00', 1, 'R!Ti(,);ed;');
        Check(2, 'uRe', '000', 2, 'ui(,);R!T;ed;');
        Check(2, 'Me', '00', 1, 'M!Ti(,);ei(,)d;');
        Check(2, 'uMe', '000', 2, 'ui(,);Md#1;e!R;');
        Check(2, 'eRe', '000', 2, 'ei(,)d;R!T;e!R;');
        Check(2, 'Re', '30', 1, 'R!Ti(,);e;');
        Check(3, 'ne', '00', 1, 'n!Ti(,);e!Ni(,);');
        Check(3, 'une', '000', 2, 'ui(,);n!N;e!Ni(,);');
        Check(3, 'Une', '000', 2, 'Ui(,);n!T;e!Ni(,);');
        Check(3, 'Re', '00', 1, 'R!Ti(,);e!N;');
        Check(3, 'uRe', '000', 2, 'ui(,);R!T;e!N;');
        Check(3, 'Me', '00', 1, 'M!Ti(,);e!Ni(,);');
        Check(3, 'uMe', '000', 2, 'ui(,);M!N;e!Ni(,);');
        Check(3, 'eRe', '000', 2, 'e!Ni(,);R!T;e!R;');
        Check(3, 'Re', '30', 1, 'R!Ti(,);e;');
    end;

    [Test]
    procedure Execute_LeavesPageOff()
    begin
        Check(2, 'ene', '000', 0, 'ei(,)d;n!R;ei(,)d;');
        Check(2, 'ene', '000', 2, 'ei(,)d;n!R;ei(,)d;');
        Check(2, 'eMe', '000', 2, 'ei(,)d;M!R;ei(,)d;');
        Check(2, 'eUne', '0000', 3, 'ei(,)d;U;n!T;ei(,)d;');
        Check(3, 'ene', '000', 0, 'e!Ni(,);n!R;e!Ni(,);');
        Check(3, 'ene', '000', 2, 'e!Ni(,);n!R;e!Ni(,);');
        Check(3, 'eMe', '000', 2, 'e!Ni(,);M!R;e!Ni(,);');
        Check(3, 'eUne', '0000', 3, 'e!Ni(,);U;n!T;e!Ni(,);');
    end;

    [Test]
    [HandlerFunctions('RdlcHandler,RdlcPageHandler,PageHandler')]
    procedure RunRequestPage_OpensWithPageOff()
    begin
        Check(1, 'Re', '00', 0, 'R=emptyi(,)H;e!R;');
        Check(2, 'uRe', '000', 0, 'ui(,);R=emptyH;e!R;');
        Check(3, 'uRe', '000', 0, 'ui(,);R=emptyH;e!R;');
        Check(1, 'Une', '000', 0, 'Ui(,);nH;ei(,)d;');
    end;

    // The AfterRaise_ tests: OnInitReport raises in p, the next use runs it again (it returns, or it quits in the
    // cells with mode 3), then n or H shows what that use left behind.
    [Test]
    [HandlerFunctions('RdlcPageHandler,PageHandler')]
    procedure AfterRaise_RunModal()
    begin
        Check(1, 'pMne', '1000', 0, 'p!Bi(,);Mi(,)d;n!R;ei(,)d;');
        Check(1, 'pMHe', '1000', 0, 'p!Bi(,);Mi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pMne', '1300', 0, 'p!Bi(,);Mi(,);n!R;ei(,)d;');
        Check(1, 'pMHe', '1300', 0, 'p!Bi(,);Mi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pMne', '1000', 0, 'p!Bi(,);Mi(,)H;n!R;ei(,)d;');
        Check(2, 'pMHe', '1000', 0, 'p!Bi(,);Mi(,)H;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pMne', '1300', 0, 'p!Bi(,);Mi(,);n!R;ei(,)d;');
        Check(2, 'pMHe', '1300', 0, 'p!Bi(,);Mi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pMne', '1000', 0, 'p!Bi(,);Mi(,)H;n!R;e!Ni(,);');
        Check(3, 'pMHe', '1000', 0, 'p!Bi(,);Mi(,)H;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pMne', '1300', 0, 'p!Bi(,);Mi(,);n!R;e!Ni(,);');
        Check(3, 'pMHe', '1300', 0, 'p!Bi(,);Mi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    [HandlerFunctions('RdlcHandler,RdlcPageHandler,PageHandler')]
    procedure AfterRaise_RunRequestPage()
    begin
        Check(1, 'pRne', '1000', 0, 'p!Bi(,);R=emptyi(,)H;n!R;ei(,)d;');
        Check(1, 'pRHe', '1000', 0, 'p!Bi(,);R=emptyi(,)H;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pRne', '1300', 0, 'p!Bi(,);R=emptyi(,);n!R;ei(,)d;');
        Check(1, 'pRHe', '1300', 0, 'p!Bi(,);R=emptyi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pRne', '1000', 0, 'p!Bi(,);R=emptyi(,)H;n!R;ei(,)d;');
        Check(2, 'pRHe', '1000', 0, 'p!Bi(,);R=emptyi(,)H;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pRne', '1300', 0, 'p!Bi(,);R=emptyi(,);n!R;ei(,)d;');
        Check(2, 'pRHe', '1300', 0, 'p!Bi(,);R=emptyi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pRne', '1000', 0, 'p!Bi(,);R=emptyi(,)H;n!R;e!Ni(,);');
        Check(3, 'pRHe', '1000', 0, 'p!Bi(,);R=emptyi(,)H;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pRne', '1300', 0, 'p!Bi(,);R=emptyi(,);n!R;e!Ni(,);');
        Check(3, 'pRHe', '1300', 0, 'p!Bi(,);R=emptyi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    [HandlerFunctions('RdlcHandler,RdlcPageHandler,PageHandler')]
    procedure AfterRaise_UseRequestPageOn()
    begin
        Check(1, 'pUne', '1000', 0, 'p!Bi(,);Ui(,);nH;ei(,)d;');
        Check(1, 'pUHe', '1000', 0, 'p!Bi(,);Ui(,);H=F{ReportUnsupportedFormat};e!R;');
        Check(1, 'pUne', '1300', 0, 'p!Bi(,);Ui(,);n;ei(,)d;');
        Check(1, 'pUHe', '1300', 0, 'p!Bi(,);Ui(,);H=F;e!R;');
        Check(2, 'pUne', '1000', 0, 'p!Bi(,);Ui(,);nH;ei(,)d;');
        Check(2, 'pUHe', '1000', 0, 'p!Bi(,);Ui(,);H=F{ReportUnsupportedFormat};e!R;');
        Check(2, 'pUne', '1300', 0, 'p!Bi(,);Ui(,);n;ei(,)d;');
        Check(2, 'pUHe', '1300', 0, 'p!Bi(,);Ui(,);H=F;e!R;');
        Check(3, 'pUne', '1000', 0, 'p!Bi(,);Ui(,);nH;e!Ni(,);');
        Check(3, 'pUHe', '1000', 0, 'p!Bi(,);Ui(,);H=F{ReportNoLayout};e!R;');
        Check(3, 'pUne', '1300', 0, 'p!Bi(,);Ui(,);n;e!Ni(,);');
        Check(3, 'pUHe', '1300', 0, 'p!Bi(,);Ui(,);H=F;e!R;');
    end;

    [Test]
    procedure AfterRaise_ExecuteAndPrint()
    begin
        Check(1, 'pEne', '1000', 0, 'p!Bi(,);Ei(,)d;n!R;ei(,)d;');
        Check(1, 'pEHe', '1000', 0, 'p!Bi(,);Ei(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pEne', '1300', 0, 'p!Bi(,);Ei(,);n!R;ei(,)d;');
        Check(1, 'pEHe', '1300', 0, 'p!Bi(,);Ei(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pEne', '1000', 0, 'p!Bi(,);Ei(,)d;n!R;ei(,)d;');
        Check(2, 'pEHe', '1000', 0, 'p!Bi(,);Ei(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pEne', '1300', 0, 'p!Bi(,);Ei(,);n!R;ei(,)d;');
        Check(2, 'pEHe', '1300', 0, 'p!Bi(,);Ei(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pEne', '1000', 0, 'p!Bi(,);E!Ni(,);n!R;e!Ni(,);');
        Check(3, 'pEHe', '1000', 0, 'p!Bi(,);E!Ni(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pEne', '1300', 0, 'p!Bi(,);Ei(,);n!R;e!Ni(,);');
        Check(3, 'pEHe', '1300', 0, 'p!Bi(,);Ei(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pPne', '1000', 0, 'p!Bi(,);Pi(,)d;n!R;ei(,)d;');
        Check(1, 'pPHe', '1000', 0, 'p!Bi(,);Pi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pPne', '1300', 0, 'p!Bi(,);Pi(,);n!R;ei(,)d;');
        Check(1, 'pPHe', '1300', 0, 'p!Bi(,);Pi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pPne', '1000', 0, 'p!Bi(,);Pi(,)d;n!R;ei(,)d;');
        Check(2, 'pPHe', '1000', 0, 'p!Bi(,);Pi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pPne', '1300', 0, 'p!Bi(,);Pi(,);n!R;ei(,)d;');
        Check(2, 'pPHe', '1300', 0, 'p!Bi(,);Pi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pPne', '1000', 0, 'p!Bi(,);P!Ni(,);n!R;e!Ni(,);');
        Check(3, 'pPHe', '1000', 0, 'p!Bi(,);P!Ni(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pPne', '1300', 0, 'p!Bi(,);Pi(,);n!R;e!Ni(,);');
        Check(3, 'pPHe', '1300', 0, 'p!Bi(,);Pi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    procedure AfterRaise_SaveAsStatement()
    begin
        Check(1, 'pfne', '1000', 0, 'p!Bi(,);fi(,)d;n!R;ei(,)d;');
        Check(1, 'pfHe', '1000', 0, 'p!Bi(,);fi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pfne', '1300', 0, 'p!Bi(,);fi(,);n!R;ei(,)d;');
        Check(1, 'pfHe', '1300', 0, 'p!Bi(,);fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pfne', '1000', 0, 'p!Bi(,);fi(,)d;n!R;ei(,)d;');
        Check(2, 'pfHe', '1000', 0, 'p!Bi(,);fi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pfne', '1300', 0, 'p!Bi(,);fi(,);n!R;ei(,)d;');
        Check(2, 'pfHe', '1300', 0, 'p!Bi(,);fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pfne', '1000', 0, 'p!Bi(,);f!Ni(,);n!R;e!Ni(,);');
        Check(3, 'pfHe', '1000', 0, 'p!Bi(,);f!Ni(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pfne', '1300', 0, 'p!Bi(,);fi(,);n!R;e!Ni(,);');
        Check(3, 'pfHe', '1300', 0, 'p!Bi(,);fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pxne', '1000', 0, 'p!Bi(,);xi(,)d;n!R;ei(,)d;');
        Check(1, 'pxHe', '1000', 0, 'p!Bi(,);xi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pxne', '1300', 0, 'p!Bi(,);xi(,);n!R;ei(,)d;');
        Check(1, 'pxHe', '1300', 0, 'p!Bi(,);xi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pxne', '1000', 0, 'p!Bi(,);xi(,)d;n!R;ei(,)d;');
        Check(2, 'pxHe', '1000', 0, 'p!Bi(,);xi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pxne', '1300', 0, 'p!Bi(,);xi(,);n!R;ei(,)d;');
        Check(2, 'pxHe', '1300', 0, 'p!Bi(,);xi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pxne', '1000', 0, 'p!Bi(,);x!Ni(,);n!R;e!Ni(,);');
        Check(3, 'pxHe', '1000', 0, 'p!Bi(,);x!Ni(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pxne', '1300', 0, 'p!Bi(,);xi(,);n!R;e!Ni(,);');
        Check(3, 'pxHe', '1300', 0, 'p!Bi(,);xi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pwne', '1000', 0, 'p!Bi(,);wi(,)d;n!R;ei(,)d;');
        Check(1, 'pwHe', '1000', 0, 'p!Bi(,);wi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pwne', '1300', 0, 'p!Bi(,);wi(,);n!R;ei(,)d;');
        Check(1, 'pwHe', '1300', 0, 'p!Bi(,);wi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pwne', '1000', 0, 'p!Bi(,);wi(,)d;n!R;ei(,)d;');
        Check(2, 'pwHe', '1000', 0, 'p!Bi(,);wi(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pwne', '1300', 0, 'p!Bi(,);wi(,);n!R;ei(,)d;');
        Check(2, 'pwHe', '1300', 0, 'p!Bi(,);wi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pwne', '1000', 0, 'p!Bi(,);w!Ni(,);n!R;e!Ni(,);');
        Check(3, 'pwHe', '1000', 0, 'p!Bi(,);w!Ni(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pwne', '1300', 0, 'p!Bi(,);wi(,);n!R;e!Ni(,);');
        Check(3, 'pwHe', '1300', 0, 'p!Bi(,);wi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    procedure AfterRaise_SaveAsUsed()
    begin
        Check(1, 'pFne', '1000', 0, 'p!Bi(,);F=Ti(,)d;n!R;ei(,)d;');
        Check(1, 'pFHe', '1000', 0, 'p!Bi(,);F=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pFne', '1300', 0, 'p!Bi(,);F=Fi(,);n!R;ei(,)d;');
        Check(1, 'pFHe', '1300', 0, 'p!Bi(,);F=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pFne', '1000', 0, 'p!Bi(,);F=Ti(,)d;n!R;ei(,)d;');
        Check(2, 'pFHe', '1000', 0, 'p!Bi(,);F=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pFne', '1300', 0, 'p!Bi(,);F=Fi(,);n!R;ei(,)d;');
        Check(2, 'pFHe', '1300', 0, 'p!Bi(,);F=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pFne', '1000', 0, 'p!Bi(,);F=F{ReportNoLayout}i(,);n!R;e!Ni(,);');
        Check(3, 'pFHe', '1000', 0, 'p!Bi(,);F=F{ReportNoLayout}i(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pFne', '1300', 0, 'p!Bi(,);F=Fi(,);n!R;e!Ni(,);');
        Check(3, 'pFHe', '1300', 0, 'p!Bi(,);F=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pXne', '1000', 0, 'p!Bi(,);X=Ti(,)d;n!R;ei(,)d;');
        Check(1, 'pXHe', '1000', 0, 'p!Bi(,);X=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pXne', '1300', 0, 'p!Bi(,);X=Fi(,);n!R;ei(,)d;');
        Check(1, 'pXHe', '1300', 0, 'p!Bi(,);X=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pXne', '1000', 0, 'p!Bi(,);X=Ti(,)d;n!R;ei(,)d;');
        Check(2, 'pXHe', '1000', 0, 'p!Bi(,);X=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pXne', '1300', 0, 'p!Bi(,);X=Fi(,);n!R;ei(,)d;');
        Check(2, 'pXHe', '1300', 0, 'p!Bi(,);X=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pXne', '1000', 0, 'p!Bi(,);X=F{ReportNoLayout}i(,);n!R;e!Ni(,);');
        Check(3, 'pXHe', '1000', 0, 'p!Bi(,);X=F{ReportNoLayout}i(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pXne', '1300', 0, 'p!Bi(,);X=Fi(,);n!R;e!Ni(,);');
        Check(3, 'pXHe', '1300', 0, 'p!Bi(,);X=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pWne', '1000', 0, 'p!Bi(,);W=Ti(,)d;n!R;ei(,)d;');
        Check(1, 'pWHe', '1000', 0, 'p!Bi(,);W=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pWne', '1300', 0, 'p!Bi(,);W=Fi(,);n!R;ei(,)d;');
        Check(1, 'pWHe', '1300', 0, 'p!Bi(,);W=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pWne', '1000', 0, 'p!Bi(,);W=Ti(,)d;n!R;ei(,)d;');
        Check(2, 'pWHe', '1000', 0, 'p!Bi(,);W=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pWne', '1300', 0, 'p!Bi(,);W=Fi(,);n!R;ei(,)d;');
        Check(2, 'pWHe', '1300', 0, 'p!Bi(,);W=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pWne', '1000', 0, 'p!Bi(,);W=F{ReportNoLayout}i(,);n!R;e!Ni(,);');
        Check(3, 'pWHe', '1000', 0, 'p!Bi(,);W=F{ReportNoLayout}i(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pWne', '1300', 0, 'p!Bi(,);W=Fi(,);n!R;e!Ni(,);');
        Check(3, 'pWHe', '1300', 0, 'p!Bi(,);W=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pLne', '1000', 0, 'p!Bi(,);L=Ti(,)d;n!R;ei(,)d;');
        Check(1, 'pLHe', '1000', 0, 'p!Bi(,);L=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(1, 'pLne', '1300', 0, 'p!Bi(,);L=Fi(,);n!R;ei(,)d;');
        Check(1, 'pLHe', '1300', 0, 'p!Bi(,);L=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pLne', '1000', 0, 'p!Bi(,);L=Ti(,)d;n!R;ei(,)d;');
        Check(2, 'pLHe', '1000', 0, 'p!Bi(,);L=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(2, 'pLne', '1300', 0, 'p!Bi(,);L=Fi(,);n!R;ei(,)d;');
        Check(2, 'pLHe', '1300', 0, 'p!Bi(,);L=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pLne', '1000', 0, 'p!Bi(,);L=Ti(,)d;n!R;e!Ni(,);');
        Check(3, 'pLHe', '1000', 0, 'p!Bi(,);L=Ti(,)d;H=F{ObjectHasAlreadyBeenRun};e!R;');
        Check(3, 'pLne', '1300', 0, 'p!Bi(,);L=Fi(,);n!R;e!Ni(,);');
        Check(3, 'pLHe', '1300', 0, 'p!Bi(,);L=Fi(,);H=F{ObjectHasAlreadyBeenRun};e!R;');
    end;

    [Test]
    [HandlerFunctions('RdlcPageHandler,PageHandler')]
    procedure AfterRaise_Clear()
    begin
        Check(1, 'pcne', '1000', 0, 'p!Bi(,);c;ni(,)d;ei(,)d;');
        Check(1, 'pcHe', '1000', 0, 'p!Bi(,);c;H=F{ReportUnsupportedFormat}i(,);e!R;');
        Check(1, 'pcne', '1300', 0, 'p!Bi(,);c;ni(,)d;ei(,)d;');
        Check(1, 'pcHe', '1300', 0, 'p!Bi(,);c;H=F{ReportUnsupportedFormat}i(,);e!R;');
        Check(2, 'pcne', '1000', 0, 'p!Bi(,);c;ni(,)H;ei(,)d;');
        Check(2, 'pcHe', '1000', 0, 'p!Bi(,);c;H=F{ReportUnsupportedFormat}i(,);e!R;');
        Check(2, 'pcne', '1300', 0, 'p!Bi(,);c;ni(,)H;ei(,)d;');
        Check(2, 'pcHe', '1300', 0, 'p!Bi(,);c;H=F{ReportUnsupportedFormat}i(,);e!R;');
        Check(3, 'pcne', '1000', 0, 'p!Bi(,);c;ni(,)H;e!Ni(,);');
        Check(3, 'pcHe', '1000', 0, 'p!Bi(,);c;H=F{ReportNoLayout}i(,);e!R;');
        Check(3, 'pcne', '1300', 0, 'p!Bi(,);c;ni(,)H;e!Ni(,);');
        Check(3, 'pcHe', '1300', 0, 'p!Bi(,);c;H=F{ReportNoLayout}i(,);e!R;');
    end;

    [RequestPageHandler]
    procedure RdlcHandler(var RequestPage: TestRequestPage "H8 S Rdlc")
    begin
        Log.Add('H');
        RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure RdlcPageHandler(var RequestPage: TestRequestPage "H8 S RdlcPage")
    begin
        Log.Add('H');
        RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "H8 S Page")
    begin
        Log.Add('H');
        RequestPage.Cancel().Invoke();
    end;
}
