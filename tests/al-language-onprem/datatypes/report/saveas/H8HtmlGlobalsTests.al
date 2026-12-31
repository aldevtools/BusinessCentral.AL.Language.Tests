// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveashtml-method
// Scope: in-scope (OnPrem only: the Report.SaveAs... methods that take a file name are Scope = OnPrem)
// Fixtures used: H8HtmlGlobalsFixtures.al, H8HtmlGlobalsLogs.al, table "H8 Row" of H8HtmlSaveFixtures.al, Assert
// Probe (al-runner issue 8074): what the globals of a report variable hold around an Html save after OnInitReport
// raised, two saves of one variable, and the Html save after OnInitReport raised a Label error or a failed Get.
// BC versions: 27 - 29
// Observed on BC 28.5 with a standalone app.
// A scenario is a string of operations on one report variable:
//   R UseRequestPage(false), P SetP('p'), T AddRows(), V SetTableView with Number 1..3, u SaveAs with its result used,
//   s SaveAs as a statement, H SaveAsHtml as a statement, h SaveAsHtml with its result used, G State();
//   z makes OnInitReport do nothing from here on, e makes it raise again.
// Each operation gives <op>=<result><error><log>; the error is - none, U ReportUnsupportedFormat, B "init boom". The
// log holds i(<state OnInitReport saw>) and g(<state>); a state is P, Own, the temporary rows and the Number filter.
// Not measured: a request page; a record variable other than the temporary one; a Word default layout with a variable;
//   BC 27 and 29 (corpus CI runs them).

codeunit 98975 "H8 Html Globals Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "H8 Globals Log";
        LabelErrTxt: Label '{Dialog:boom x 5}', Locked = true;
        GetErrTxt: Label '{DB:RecordNotFound:The H8 Row does not exist. Identification fields and values: Code=''NOPE''}', Locked = true;
        RanTxt: Label '{ObjectHasAlreadyBeenRun:The object has been run. Use the function CLEAR(Report).}', Locked = true;

    local procedure B(V: Boolean): Text
    begin
        if V then
            exit('T');
        exit('F');
    end;

    local procedure Err(): Text
    begin
        if GetLastErrorText() = 'NOERR' then
            exit('-');
        if GetLastErrorCode() = 'ReportUnsupportedFormat' then
            exit('U');
        if (GetLastErrorCode() = 'Dialog') and (GetLastErrorText() = 'init boom') then
            exit('B');
        exit('{' + GetLastErrorCode() + ':' + GetLastErrorText() + '}');
    end;

    local procedure NewName(): Text
    var
        FileName: Text;
    begin
        FileName := TemporaryPath() + 'h8-8074-globals.html';
        if File.Exists(FileName) then
            File.Erase(FileName);
        exit(FileName);
    end;

    local procedure Op(var Rep: Report "H8 G Rdlc"; Kind: Text; var O: OutStream; var Res: Text)
    var
        Num: Record Integer;
    begin
        case Kind of
            'R':
                Rep.UseRequestPage(false);
            'P':
                Rep.SetP('p');
            'T':
                Rep.AddRows();
            'V':
                begin
                    Num.SetRange(Number, 1, 3);
                    Rep.SetTableView(Num);
                end;
            'u':
                Res := B(Rep.SaveAs('', ReportFormat::Html, O));
            's':
                Rep.SaveAs('', ReportFormat::Html, O);
            'H':
                Rep.SaveAsHtml(NewName());
            'h':
                Res := B(Rep.SaveAsHtml(NewName()));
            'G':
                Log.Add('g(' + Rep.State() + ')');
            'z':
                Log.SetMode(0);
            'e':
                Log.SetMode(1);
        end;
    end;

    local procedure Run(Mode: Integer; Ops: Text): Text
    var
        Rep: Report "H8 G Rdlc";
        TB: Record "H8 Row" temporary;
        O: OutStream;
        R: Text;
        Res: Text;
        Kind: Text;
        i: Integer;
    begin
        Log.SetMode(Mode);
        Log.Take();
        TB.Data.CreateOutStream(O);
        R := Ops + ':';
        for i := 1 to StrLen(Ops) do begin
            Kind := CopyStr(Ops, i, 1);
            Res := '';
            ClearLastError();
            asserterror
            begin
                Op(Rep, Kind, O, Res);
                Error('NOERR');
            end;
            R += Kind + '=' + Res + Err() + Log.Take() + ';';
        end;
        if TB.Data.HasValue() then
            R += '+W';
        exit(R + ' ');
    end;

    // The expected text of a scenario in which every operation gives the same cell.
    local procedure Every(Ops: Text; Cell: Text): Text
    var
        R: Text;
        i: Integer;
    begin
        R := Ops + ':';
        for i := 1 to StrLen(Ops) do
            R += CopyStr(Ops, i, 1) + '=' + Cell + ';';
        exit(R + ' ');
    end;

    local procedure Variable(Mode: Integer): Text
    begin
        exit(Run(Mode, 'RuG') + Run(Mode, 'RPuG') + Run(Mode, 'RTuG') + Run(Mode, 'RVuG') + Run(Mode, 'RPTVuG') +
          Run(Mode, 'RPTVsG') + Run(Mode, 'RPTVHG') + Run(Mode, 'RPTVhG') + Run(Mode, 'RPTVuuG') + Run(Mode, 'RPTVsuG') +
          Run(Mode, 'RGPGuG') + Run(Mode, 'PuG') + Run(Mode, 'VuG') + Run(Mode, 'uG'));
    end;

    // OnInitReport raises at every operation: each one runs it again, on empty globals.
    local procedure ExpectedRaising(): Text
    var
        C: Text;
    begin
        C := 'Bi(,,,)';
        exit(Every('RuG', C) + Every('RPuG', C) + Every('RTuG', C) + Every('RVuG', C) + Every('RPTVuG', C) +
          Every('RPTVsG', C) + Every('RPTVHG', C) + Every('RPTVhG', C) + Every('RPTVuuG', C) + Every('RPTVsuG', C) +
          Every('RGPGuG', C) + Every('PuG', C) + Every('VuG', C) + Every('uG', C));
    end;

    local procedure LabelAndGet(Mode: Integer): Text
    begin
        exit(Run(Mode, 'RuG') + Run(Mode, 'RPsG') + Run(Mode, 'uG') + Run(Mode, 'sG'));
    end;

    local procedure ExpectedEveryOp(ErrorText: Text): Text
    var
        C: Text;
    begin
        C := ErrorText + 'i(,,,)';
        exit(Every('RuG', C) + Every('RPsG', C) + Every('uG', C) + Every('sG', C));
    end;

    // The starts that take the report by number: S static SaveAs, H SaveAsHtml, R SaveAs with a RecordRef; u the
    // result used, s a statement.
    local procedure Save(StartKind: Text; Id: Integer; Used: Boolean; var O: OutStream; var Res: Text)
    var
        Numbers: Record Integer;
        RR: RecordRef;
    begin
        case StartKind of
            'S':
                if Used then
                    Res := B(Report.SaveAs(Id, '', ReportFormat::Html, O))
                else
                    Report.SaveAs(Id, '', ReportFormat::Html, O);
            'H':
                if Used then
                    Res := B(Report.SaveAsHtml(Id, NewName()))
                else
                    Report.SaveAsHtml(Id, NewName());
            'R':
                begin
                    Numbers.SetRange(Number, 1);
                    RR.GetTable(Numbers);
                    if Used then
                        Res := B(Report.SaveAs(Id, '', ReportFormat::Html, O, RR))
                    else
                        Report.SaveAs(Id, '', ReportFormat::Html, O, RR);
                end;
        end;
    end;

    local procedure Static(Mode: Integer; StartKind: Text; Id: Integer; Used: Boolean): Text
    var
        TB: Record "H8 Row" temporary;
        O: OutStream;
        Res: Text;
        R: Text;
    begin
        Log.SetMode(Mode);
        Log.Take();
        TB.Data.CreateOutStream(O);
        ClearLastError();
        asserterror
        begin
            Save(StartKind, Id, Used, O, Res);
            Error('NOERR');
        end;
        R := StartKind;
        if Used then
            R += 'u'
        else
            R += 's';
        R += '=' + Res + Err() + Log.Take();
        if TB.Data.HasValue() then
            R += '+W';
        exit(R + ' ');
    end;

    local procedure ById(Mode: Integer; Id: Integer): Text
    begin
        exit(Static(Mode, 'S', Id, true) + Static(Mode, 'S', Id, false) + Static(Mode, 'H', Id, true) +
          Static(Mode, 'H', Id, false) + Static(Mode, 'R', Id, true) + Static(Mode, 'R', Id, false));
    end;

    // A used result is false whatever OnInitReport raised; a statement raises that error.
    local procedure ExpectedById(ErrorText: Text; Trace: Text): Text
    var
        U: Text;
        S: Text;
    begin
        U := 'u=F-' + Trace + ' ';
        S := 's=' + ErrorText + Trace + ' ';
        exit('S' + U + 'S' + S + 'H' + U + 'H' + S + 'R' + U + 'R' + S);
    end;

    [Test]
    procedure Variable_InitNothing()
    begin
        Assert.AreEqual(
          'RuG:R=-i(,,,);u=F-;G=-g(,o,I,); RPuG:R=-i(,,,);P=-;u=F-;G=-g(p,o,I,); ' +
          'RTuG:R=-i(,,,);T=-;u=F-;G=-g(,o,ABI,); RVuG:R=-i(,,,);V=-;u=F-;G=-g(,o,I,1..3); ' +
          'RPTVuG:R=-i(,,,);P=-;T=-;V=-;u=F-;G=-g(p,o,ABI,1..3); RPTVsG:R=-i(,,,);P=-;T=-;V=-;s=U;G=-g(p,o,ABI,1..3); ' +
          'RPTVHG:R=-i(,,,);P=-;T=-;V=-;H=U;G=-g(p,o,ABI,1..3); RPTVhG:R=-i(,,,);P=-;T=-;V=-;h=F-;G=-g(p,o,ABI,1..3); ' +
          'RPTVuuG:R=-i(,,,);P=-;T=-;V=-;u=F-;u=F-;G=-g(p,o,ABI,1..3); ' +
          'RPTVsuG:R=-i(,,,);P=-;T=-;V=-;s=U;u=F-;G=-g(p,o,ABI,1..3); ' +
          'RGPGuG:R=-i(,,,);G=-g(,o,I,);P=-;G=-g(p,o,I,);u=F-;G=-g(p,o,I,); PuG:P=-i(,,,);u=F-;G=-g(p,o,I,); ' +
          'VuG:V=-i(,,,);u=F-;G=-g(,o,I,1..3); uG:u=F-i(,,,);G=-g(,o,I,); ',
          Variable(0), 'cells');
    end;

    [Test]
    procedure Variable_InitError()
    begin
        Assert.AreEqual(ExpectedRaising(), Variable(1), 'cells');
    end;

    [Test]
    procedure Variable_InitErrorWhileProcedureGlobalEmpty()
    begin
        Assert.AreEqual(ExpectedRaising(), Variable(2), 'cells');
    end;

    [Test]
    procedure Variable_InitErrorWhileOwnGlobalEmpty()
    begin
        Assert.AreEqual(ExpectedRaising(), Variable(3), 'cells');
    end;

    // OnInitReport raises at the first use and does nothing from 'z' on; 'e' makes it raise again.
    [Test]
    procedure Variable_InitErrorThenSucceeds()
    begin
        Assert.AreEqual(
          'RzuG:R=Bi(,,,);z=-;u=F-i(,,,);G=-g(,o,I,); RzPuG:R=Bi(,,,);z=-;P=-i(,,,);u=F-;G=-g(p,o,I,); ' +
          'RzGPuG:R=Bi(,,,);z=-;G=-i(,,,)g(,o,I,);P=-;u=F-;G=-g(p,o,I,); ' +
          'RzPTVuuG:R=Bi(,,,);z=-;P=-i(,,,);T=-;V=-;u=F-;u=F-;G=-g(p,o,ABI,1..3); ' +
          'RzVsG:R=Bi(,,,);z=-;V=-i(,,,);s=U;G=-g(,o,I,1..3); PzPuG:P=Bi(,,,);z=-;P=-i(,,,);u=F-;G=-g(p,o,I,); ' +
          'RzPeuG:R=Bi(,,,);z=-;P=-i(,,,);e=-;u=F-;G=-g(p,o,I,); ' +
          'RzPTVeGsHG:R=Bi(,,,);z=-;P=-i(,,,);T=-;V=-;e=-;G=-g(p,o,ABI,);s=U;H=' + RanTxt + ';G=-g(p,o,ABI,1..3); ' +
          'uzPuG:u=Bi(,,,);z=-;P=-i(,,,);u=F-;G=-g(p,o,I,); szPuG:s=Bi(,,,);z=-;P=-i(,,,);u=F-;G=-g(p,o,I,); ' +
          'RRPuG:R=Bi(,,,);R=Bi(,,,);P=Bi(,,,);u=Bi(,,,);G=Bi(,,,); RzPHG:R=Bi(,,,);z=-;P=-i(,,,);H=U;G=-g(p,o,I,); ',
          Run(1, 'RzuG') + Run(1, 'RzPuG') + Run(1, 'RzGPuG') + Run(1, 'RzPTVuuG') + Run(1, 'RzVsG') + Run(1, 'PzPuG') +
          Run(1, 'RzPeuG') + Run(1, 'RzPTVeGsHG') + Run(1, 'uzPuG') + Run(1, 'szPuG') + Run(3, 'RRPuG') + Run(1, 'RzPHG'),
          'cells');
    end;

    [Test]
    procedure Variable_TwoSaves()
    begin
        Assert.AreEqual(
          'ssG:s=Ui(,,,);s=' + RanTxt + ';G=-g(,o,I,); usG:u=F-i(,,,);s=' + RanTxt + ';G=-g(,o,I,); ' +
          'suG:s=Ui(,,,);u=F-;G=-g(,o,I,); uuG:u=F-i(,,,);u=F-;G=-g(,o,I,); ' +
          'uHG:u=F-i(,,,);H=' + RanTxt + ';G=-g(,o,I,); uhG:u=F-i(,,,);h=F-;G=-g(,o,I,); ' +
          'RusG:R=-i(,,,);u=F-;s=' + RanTxt + ';G=-g(,o,I,); ' +
          'RPusuG:R=-i(,,,);P=-;u=F-;s=' + RanTxt + ';u=F-;G=-g(p,o,I,); sPsG:s=Ui(,,,);P=-;s=' + RanTxt + ';G=-g(p,o,I,); ',
          Run(0, 'ssG') + Run(0, 'usG') + Run(0, 'suG') + Run(0, 'uuG') + Run(0, 'uHG') + Run(0, 'uhG') +
          Run(0, 'RusG') + Run(0, 'RPusuG') + Run(0, 'sPsG'), 'cells');
    end;

    [Test]
    procedure Variable_InitLabelError()
    begin
        Assert.AreEqual(ExpectedEveryOp(LabelErrTxt), LabelAndGet(4), 'cells');
    end;

    [Test]
    procedure Variable_InitFailedGet()
    begin
        Assert.AreEqual(ExpectedEveryOp(GetErrTxt), LabelAndGet(5), 'cells');
    end;

    [Test]
    procedure Rdlc_ById_InitLabelError()
    begin
        Assert.AreEqual(ExpectedById(LabelErrTxt, 'i(,,,)'), ById(4, Report::"H8 G Rdlc"), 'cells');
    end;

    [Test]
    procedure Rdlc_ById_InitFailedGet()
    begin
        Assert.AreEqual(ExpectedById(GetErrTxt, 'i(,,,)'), ById(5, Report::"H8 G Rdlc"), 'cells');
    end;

    [Test]
    procedure Word_ById_InitLabelError()
    begin
        Assert.AreEqual(ExpectedById(LabelErrTxt, 'i'), ById(4, Report::"H8 G Word"), 'cells');
    end;

    [Test]
    procedure Word_ById_InitFailedGet()
    begin
        Assert.AreEqual(ExpectedById(GetErrTxt, 'i'), ById(5, Report::"H8 G Word"), 'cells');
    end;
}
