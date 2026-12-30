// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveashtml-method
// Scope: in-scope (OnPrem only: the Report.SaveAs... methods that take a file name are Scope = OnPrem)
// Fixtures used: H8HtmlSaveMatrixFixtures.al, table "H8 Row" of H8HtmlSaveFixtures.al, Assert
// Probe (al-runner issue 8074): the full matrix of the Html save of a report.
// BC versions: 27 - 29
// Observed on BC 28.5 with a standalone app.
// Matrix: start x result x OnInitReport x layouts. One test per layouts x OnInitReport.
//   Start: S static SaveAs, H SaveAsHtml, R SaveAs with a RecordRef (every layout set);
//     V a report variable not used before, U a report variable used before ("H8 M Rdlc" only).
//   Result: u used, s statement, t inside a TryFunction and used, y inside a TryFunction as a statement.
// A cell is <start><result>=<result><error><triggers><rows><output>:
//   result: T/F the Boolean of the save, N the statement returned, X an error was raised; for t and y the first letter is
//     the Boolean of the TryFunction, followed for t by the Boolean of the save ('.' = not assigned).
//   error: - none, U ReportUnsupportedFormat, B the error of OnInitReport, W TryFunctionWrite.
//   triggers: i OnInitReport, p OnPreReport, d OnPreDataItem, r OnAfterGetRecord, s OnPostReport; '|' ends the first use
//     of a variable.
//   rows: +I the row of OnInitReport is in the table, +O the row of the open write transaction. output: +W written.
// Not measured: request page; ProcessingOnly; a layout selection of another kind other than the control below; variable
//   starts on the other layout sets; BC 27 and 29 (corpus CI runs them).

codeunit 98971 "H8 Html Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "H8 Matrix Log";
        UnsupportedMsgTxt: Label 'The Html output format is not supported by the current report layout format.', Locked = true;
        TryWriteMsgTxt: Label 'Call to the function ''INSERT'' is not allowed inside the call to ''Cells'' when it is used as a TryFunction.', Locked = true;
        Caught: Text;
        CaughtRows: Text;

    // The cells of the starts by number. Every start gives the same four cells, so one template holds them.
    local procedure ExpectedById(Layout: Integer; Mode: Integer): Text
    var
        T: Text;
    begin
        case Mode of
            0:
                if Layout = 6 then
                    T := '%1u=T-ipdrs+W %1s=N-ipdrs+W %1t=TT-ipdrs+W %1y=T-ipdrs+W '
                else
                    T := '%1u=FUi %1s=XUi %1t=TFUi %1y=FUi ';
            1:
                T := '%1u=F-i %1s=N-i %1t=TF-i %1y=T-i ';
            2:
                T := '%1u=FBi %1s=XBi %1t=TFBi %1y=FBi ';
            3:
                if Layout = 6 then
                    T := '%1u=T-ipdrs+I+W %1s=N-ipdrs+I+W %1t=TFWi %1y=XWi '
                else
                    T := '%1u=FUi+I %1s=XUi %1t=TFWi %1y=XWi ';
            4:
                if Layout = 6 then
                    T := '%1u=T-ipdrs+I+O+W %1s=N-ipdrs+I+O+W %1t=TFWi+O %1y=XWi '
                else
                    T := '%1u=FUi+I+O %1s=XUi %1t=TFWi+O %1y=XWi ';
        end;
        exit(StrSubstNo(T, 'S') + StrSubstNo(T, 'H') + StrSubstNo(T, 'R'));
    end;

    // The cells of the report variable, measured on the one RDLC layout.
    local procedure ExpectedVariable(Mode: Integer): Text
    begin
        case Mode of
            0:
                exit('Vu=FUi Vs=XUi Vt=TFUi Vy=FUi Uu=FUi| Us=XUi| Ut=TFUi| Uy=FUi| ');
            1:
                exit('Vu=F-i Vs=N-i Vt=TF-i Vy=T-i Uu=F-i| Us=N-i| Ut=TF-i| Uy=T-i| ');
            2:
                exit('Vu=XBi Vs=XBi Vt=F.Bi Vy=FBi Uu=XBi(use B)|i Us=XBi(use B)|i Ut=F.Bi(use B)|i Uy=FBi(use B)|i ');
            3:
                exit('Vu=FUi+I Vs=XUi Vt=XWi Vy=XWi Uu=FUi|+I Us=XUi| Ut=TFUi|+I Uy=FUi|+I ');
            4:
                exit('Vu=FUi+I+O Vs=XUi Vt=XWi Vy=XWi Uu=FUi|+I+O Us=XUi| Ut=TFUi|+I+O Uy=FUi|+I+O ');
        end;
    end;

    local procedure ReportId(Layout: Integer): Integer
    begin
        case Layout of
            1:
                exit(Report::"H8 M Rdlc");
            2, 8:
                exit(Report::"H8 M TwoRdlc");
            3:
                exit(Report::"H8 M RdlcWord");
            4:
                exit(Report::"H8 M RdlcTwoWord");
            5:
                exit(Report::"H8 M RdlcExcel");
            6:
                exit(Report::"H8 M Word");
            7:
                exit(Report::"H8 M Legacy");
        end;
    end;

    local procedure Select(Id: Integer; LayoutName: Text)
    var
        Selection: Record "Tenant Report Layout Selection";
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        Selection.Init();
        Selection."Report ID" := Id;
        Selection."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Selection."Company Name"));
        Selection."Layout Name" := CopyStr(LayoutName, 1, MaxStrLen(Selection."Layout Name"));
        Selection."App ID" := Info.Id();
        if not Selection.Insert(true) then
            Selection.Modify(true);
        Commit();
    end;

    local procedure Unselect(Id: Integer)
    var
        Selection: Record "Tenant Report Layout Selection";
    begin
        Selection.SetRange("Report ID", Id);
        Selection.DeleteAll();
        Commit();
    end;

    local procedure Start(Mode: Integer)
    var
        Row: Record "H8 Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.SetMode(Mode);
        Log.Take();
        ClearLastError();
    end;

    local procedure OpenTransaction(Mode: Integer)
    var
        Row: Record "H8 Row";
    begin
        if Mode <> 4 then
            exit;
        Row."Code" := 'OPEN';
        Row.Insert();
    end;

    local procedure NewName(): Text
    var
        FileName: Text;
    begin
        FileName := TemporaryPath() + 'h8-8074-matrix.html';
        if File.Exists(FileName) then
            File.Erase(FileName);
        exit(FileName);
    end;

    local procedure B(V: Boolean): Text
    begin
        if V then
            exit('T');
        exit('F');
    end;

    local procedure Err(): Text
    begin
        if GetLastErrorText() = '' then
            exit('-');
        if (GetLastErrorCode() = 'ReportUnsupportedFormat') and (GetLastErrorText() = UnsupportedMsgTxt) then
            exit('U');
        if (GetLastErrorCode() = 'Dialog') and (GetLastErrorText() = 'init boom') then
            exit('B');
        if (GetLastErrorCode() = 'TryFunctionWrite') and (GetLastErrorText() = TryWriteMsgTxt) then
            exit('W');
        exit('{' + GetLastErrorCode() + ':' + GetLastErrorText() + '}');
    end;

    local procedure Rows(): Text
    var
        Row: Record "H8 Row";
        R: Text;
    begin
        if Row.Get('INIT') then
            R += '+I';
        if Row.Get('OPEN') then
            R += '+O';
        exit(R);
    end;

    // Ends an asserterror block of a save that returned: what was true before the rollback is kept.
    local procedure NoError()
    begin
        Caught := Err();
        CaughtRows := Rows();
        Error('NOERR');
    end;

    local procedure Done(Name: Text; Res: Text; Written: Boolean): Text
    var
        Cell: Text;
    begin
        if GetLastErrorText() = 'NOERR' then
            Cell := Name + '=' + Res + Caught + Log.Take() + CaughtRows
        else
            Cell := Name + '=' + Res + Err() + Log.Take() + Rows();
        if Written then
            Cell += '+W';
        exit(Cell + ' ');
    end;

    // The starts that take the report by number: S static SaveAs, H SaveAsHtml, R the RecordRef form.
    local procedure Save(StartKind: Text; Id: Integer; var O: OutStream; FileName: Text): Boolean
    var
        Numbers: Record Integer;
        RR: RecordRef;
    begin
        case StartKind of
            'S':
                exit(Report.SaveAs(Id, '', ReportFormat::Html, O));
            'H':
                exit(Report.SaveAsHtml(Id, FileName));
            'R':
                begin
                    Numbers.SetRange(Number, 1);
                    RR.GetTable(Numbers);
                    exit(Report.SaveAs(Id, '', ReportFormat::Html, O, RR));
                end;
        end;
    end;

    local procedure SaveStatement(StartKind: Text; Id: Integer; var O: OutStream; FileName: Text)
    var
        Numbers: Record Integer;
        RR: RecordRef;
    begin
        case StartKind of
            'S':
                Report.SaveAs(Id, '', ReportFormat::Html, O);
            'H':
                Report.SaveAsHtml(Id, FileName);
            'R':
                begin
                    Numbers.SetRange(Number, 1);
                    RR.GetTable(Numbers);
                    Report.SaveAs(Id, '', ReportFormat::Html, O, RR);
                end;
        end;
    end;

    [TryFunction]
    local procedure TrySave(StartKind: Text; Id: Integer; var O: OutStream; FileName: Text; var Res: Text)
    begin
        Res := B(Save(StartKind, Id, O, FileName));
    end;

    [TryFunction]
    local procedure TrySaveStatement(StartKind: Text; Id: Integer; var O: OutStream; FileName: Text)
    begin
        SaveStatement(StartKind, Id, O, FileName);
    end;

    local procedure ById(StartKind: Text; Id: Integer; Mode: Integer): Text
    var
        TB: Record "H8 Row" temporary;
        O: OutStream;
        F: Text;
        Res: Text;
        Cells: Text;
        Ok: Boolean;
    begin
        // u: the result of the save is used.
        Start(Mode);
        Clear(TB);
        TB.Data.CreateOutStream(O);
        F := NewName();
        OpenTransaction(Mode);
        Res := 'X';
        // From mode 2 on the save can raise: the asserterror keeps the other cells.
        if Mode = 2 then
            asserterror
            begin
                Res := B(Save(StartKind, Id, O, F));
                NoError();
            end
        else
            Res := B(Save(StartKind, Id, O, F));
        Cells := Done(StartKind + 'u', Res, TB.Data.HasValue() or File.Exists(F));

        // s: the save is a statement.
        Start(Mode);
        Clear(TB);
        TB.Data.CreateOutStream(O);
        F := NewName();
        OpenTransaction(Mode);
        asserterror
        begin
            SaveStatement(StartKind, Id, O, F);
            NoError();
        end;
        if GetLastErrorText() = 'NOERR' then
            Res := 'N'
        else
            Res := 'X';
        Cells += Done(StartKind + 's', Res, TB.Data.HasValue() or File.Exists(F));

        // t: inside a TryFunction, the result of the save used.
        Start(Mode);
        Clear(TB);
        TB.Data.CreateOutStream(O);
        F := NewName();
        OpenTransaction(Mode);
        Res := '.';
        if Mode >= 2 then begin
            asserterror
            begin
                Ok := TrySave(StartKind, Id, O, F, Res);
                NoError();
            end;
            if GetLastErrorText() = 'NOERR' then
                Res := B(Ok) + Res
            else
                Res := 'X';
        end else begin
            Ok := TrySave(StartKind, Id, O, F, Res);
            Res := B(Ok) + Res;
        end;
        Cells += Done(StartKind + 't', Res, TB.Data.HasValue() or File.Exists(F));

        // y: inside a TryFunction, the save a statement.
        Start(Mode);
        Clear(TB);
        TB.Data.CreateOutStream(O);
        F := NewName();
        OpenTransaction(Mode);
        if Mode >= 2 then begin
            asserterror
            begin
                Ok := TrySaveStatement(StartKind, Id, O, F);
                NoError();
            end;
            if GetLastErrorText() = 'NOERR' then
                Res := B(Ok)
            else
                Res := 'X';
        end else
            Res := B(TrySaveStatement(StartKind, Id, O, F));
        Cells += Done(StartKind + 'y', Res, TB.Data.HasValue() or File.Exists(F));
        exit(Cells);
    end;

    [TryFunction]
    local procedure TryUse(var Rep: Report "H8 M Rdlc")
    begin
        Rep.UseRequestPage(false);
    end;

    // A report variable that was used before the save: the log shows what ran at the first use, then '|'.
    local procedure Use(var Rep: Report "H8 M Rdlc"; UsedBefore: Boolean; Mode: Integer)
    begin
        if not UsedBefore then
            exit;
        if Mode in [3, 4] then
            Rep.UseRequestPage(false)
        else
            if not TryUse(Rep) then
                Log.Add('(use ' + Err() + ')');
        Log.Add('|');
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryVar(var Rep: Report "H8 M Rdlc"; var O: OutStream; var Res: Text)
    begin
        Res := B(Rep.SaveAs('', ReportFormat::Html, O));
    end;

    [TryFunction]
    local procedure TryVarStatement(var Rep: Report "H8 M Rdlc"; var O: OutStream)
    begin
        Rep.SaveAs('', ReportFormat::Html, O);
    end;

    // V: a report variable not used before. U: a report variable used before.
    local procedure Variable(StartKind: Text; ResultKind: Text; Mode: Integer): Text
    var
        Rep: Report "H8 M Rdlc";
        TB: Record "H8 Row" temporary;
        O: OutStream;
        Res: Text;
        Ok: Boolean;
    begin
        Start(Mode);
        TB.Data.CreateOutStream(O);
        Use(Rep, StartKind = 'U', Mode);
        OpenTransaction(Mode);
        case ResultKind of
            'u':
                if Mode >= 2 then begin
                    asserterror
                    begin
                        Ok := Rep.SaveAs('', ReportFormat::Html, O);
                        NoError();
                    end;
                    if GetLastErrorText() = 'NOERR' then
                        Res := B(Ok)
                    else
                        Res := 'X';
                end else
                    Res := B(Rep.SaveAs('', ReportFormat::Html, O));
            's':
                begin
                    asserterror
                    begin
                        Rep.SaveAs('', ReportFormat::Html, O);
                        NoError();
                    end;
                    if GetLastErrorText() = 'NOERR' then
                        Res := 'N'
                    else
                        Res := 'X';
                end;
            't':
                begin
                    Res := '.';
                    if Mode >= 2 then begin
                        asserterror
                        begin
                            Ok := TryVar(Rep, O, Res);
                            NoError();
                        end;
                        if GetLastErrorText() = 'NOERR' then
                            Res := B(Ok) + Res
                        else
                            Res := 'X';
                    end else begin
                        Ok := TryVar(Rep, O, Res);
                        Res := B(Ok) + Res;
                    end;
                end;
            'y':
                if Mode >= 2 then begin
                    asserterror
                    begin
                        Ok := TryVarStatement(Rep, O);
                        NoError();
                    end;
                    if GetLastErrorText() = 'NOERR' then
                        Res := B(Ok)
                    else
                        Res := 'X';
                end else
                    Res := B(TryVarStatement(Rep, O));
        end;
        exit(Done(StartKind + ResultKind, Res, TB.Data.HasValue()));
    end;

    local procedure Cells(Layout: Integer; Mode: Integer)
    var
        Id: Integer;
        R: Text;
    begin
        Id := ReportId(Layout);
        Unselect(Id);
        if Layout = 8 then
            Select(Id, 'R2');
        R := ById('S', Id, Mode) + ById('H', Id, Mode) + ById('R', Id, Mode);
        if Layout = 1 then
            R += Variable('V', 'u', Mode) + Variable('V', 's', Mode) + Variable('V', 't', Mode) + Variable('V', 'y', Mode) +
              Variable('U', 'u', Mode) + Variable('U', 's', Mode) + Variable('U', 't', Mode) + Variable('U', 'y', Mode);
        Unselect(Id);
        if Layout = 1 then
            Assert.AreEqual(ExpectedById(Layout, Mode) + ExpectedVariable(Mode), R, 'cells')
        else
            Assert.AreEqual(ExpectedById(Layout, Mode), R, 'cells');
    end;

    // The control of the layout selection: with the Word layout selected, the Html save of "H8 M RdlcWord" shows whether
    // the selection is in force.
    [Test]
    procedure Selection_Control()
    var
        R: Text;
    begin
        Unselect(Report::"H8 M RdlcWord");
        Select(Report::"H8 M RdlcWord", 'W');
        R := ById('S', Report::"H8 M RdlcWord", 0);
        Unselect(Report::"H8 M RdlcWord");
        Assert.AreEqual('Su=T-ipdrs+W Ss=N-ipdrs+W St=TT-ipdrs+W Sy=T-ipdrs+W ', R, 'cells');
    end;

    [Test]
    procedure Rdlc_InitNothing()
    begin
        Cells(1, 0);
    end;

    [Test]
    procedure Rdlc_InitQuit()
    begin
        Cells(1, 1);
    end;

    [Test]
    procedure Rdlc_InitError()
    begin
        Cells(1, 2);
    end;

    [Test]
    procedure Rdlc_InitInsert()
    begin
        Cells(1, 3);
    end;

    [Test]
    procedure Rdlc_InitInsertOpenWrite()
    begin
        Cells(1, 4);
    end;

    [Test]
    procedure TwoRdlc_InitNothing()
    begin
        Cells(2, 0);
    end;

    [Test]
    procedure TwoRdlc_InitQuit()
    begin
        Cells(2, 1);
    end;

    [Test]
    procedure TwoRdlc_InitError()
    begin
        Cells(2, 2);
    end;

    [Test]
    procedure TwoRdlc_InitInsert()
    begin
        Cells(2, 3);
    end;

    [Test]
    procedure TwoRdlc_InitInsertOpenWrite()
    begin
        Cells(2, 4);
    end;

    [Test]
    procedure RdlcWord_InitNothing()
    begin
        Cells(3, 0);
    end;

    [Test]
    procedure RdlcWord_InitQuit()
    begin
        Cells(3, 1);
    end;

    [Test]
    procedure RdlcWord_InitError()
    begin
        Cells(3, 2);
    end;

    [Test]
    procedure RdlcWord_InitInsert()
    begin
        Cells(3, 3);
    end;

    [Test]
    procedure RdlcWord_InitInsertOpenWrite()
    begin
        Cells(3, 4);
    end;

    [Test]
    procedure RdlcTwoWord_InitNothing()
    begin
        Cells(4, 0);
    end;

    [Test]
    procedure RdlcTwoWord_InitQuit()
    begin
        Cells(4, 1);
    end;

    [Test]
    procedure RdlcTwoWord_InitError()
    begin
        Cells(4, 2);
    end;

    [Test]
    procedure RdlcTwoWord_InitInsert()
    begin
        Cells(4, 3);
    end;

    [Test]
    procedure RdlcTwoWord_InitInsertOpenWrite()
    begin
        Cells(4, 4);
    end;

    [Test]
    procedure RdlcExcel_InitNothing()
    begin
        Cells(5, 0);
    end;

    [Test]
    procedure RdlcExcel_InitQuit()
    begin
        Cells(5, 1);
    end;

    [Test]
    procedure RdlcExcel_InitError()
    begin
        Cells(5, 2);
    end;

    [Test]
    procedure RdlcExcel_InitInsert()
    begin
        Cells(5, 3);
    end;

    [Test]
    procedure RdlcExcel_InitInsertOpenWrite()
    begin
        Cells(5, 4);
    end;

    [Test]
    procedure Word_InitNothing()
    begin
        Cells(6, 0);
    end;

    [Test]
    procedure Word_InitQuit()
    begin
        Cells(6, 1);
    end;

    [Test]
    procedure Word_InitError()
    begin
        Cells(6, 2);
    end;

    [Test]
    procedure Word_InitInsert()
    begin
        Cells(6, 3);
    end;

    [Test]
    procedure Word_InitInsertOpenWrite()
    begin
        Cells(6, 4);
    end;

    [Test]
    procedure Legacy_InitNothing()
    begin
        Cells(7, 0);
    end;

    [Test]
    procedure Legacy_InitQuit()
    begin
        Cells(7, 1);
    end;

    [Test]
    procedure Legacy_InitError()
    begin
        Cells(7, 2);
    end;

    [Test]
    procedure Legacy_InitInsert()
    begin
        Cells(7, 3);
    end;

    [Test]
    procedure Legacy_InitInsertOpenWrite()
    begin
        Cells(7, 4);
    end;

    [Test]
    procedure Selected_InitNothing()
    begin
        Cells(8, 0);
    end;

    [Test]
    procedure Selected_InitQuit()
    begin
        Cells(8, 1);
    end;

    [Test]
    procedure Selected_InitError()
    begin
        Cells(8, 2);
    end;

    [Test]
    procedure Selected_InitInsert()
    begin
        Cells(8, 3);
    end;

    [Test]
    procedure Selected_InitInsertOpenWrite()
    begin
        Cells(8, 4);
    end;
}
