// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: OwnProcedureBesidePageMethodFixtures.al, OwnProcedurePageMethodShownFixtures.al
// A procedure with the signature of a page method: which one a CurrPage call, a bare call and a page variable run.
// Measured on BC 28.5 (local container, standalone app). An empty value means the own procedure did not run; 'ui' that
// the page handler of the platform Run or RunModal ran.

codeunit 54741 "OPM Own Method Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "OPM Log";
        Assert: Codeunit Assert;

    [Test]
    procedure OwnLocal_SameSignature_Observed()
    var
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 1 to 19 do
            if not (Cell in [6, 7]) then
                Result += StrSubstNo('%1=%2;', Cell, RunLocal(Cell));
        Check(Result, '1=;2=;3=;4=;5=;8=own;9=own;10=own;11=own;12=own;13=own;14=;15=own;16=own;17=own;18=own;19=own;');
    end;

    [Test]
    procedure OwnByAccess_CurrPageAndPageVariable_Observed()
    var
        Row: Record "OPM Row";
        Variable: Page "OPM Own Access";
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 1 to 3 do
            Result += StrSubstNo('%1=%2;', Cell, RunAccess(Cell));
        Variable.SaveRecord();
        Result += StrSubstNo('P.SaveRecord=%1;', Log.Take());
        Variable.Update();
        Result += StrSubstNo('P.Update=%1;', Log.Take());
        Check(Result, '1=;2=;3=;P.SaveRecord=own;P.Update=own;');
    end;

    [Test]
    procedure OwnLocal_ListPageWithoutParentheses_Observed()
    var
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 1 to 4 do
            Result += StrSubstNo('%1=%2;', Cell, RunList(Cell));
        Check(Result, '1=;2=;3=;4=own;');
    end;

    [Test]
    procedure OwnWithOtherSignature_PlatformArguments_Observed()
    var
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 1 to 3 do
            Result += StrSubstNo('%1=%2;', Cell, RunOtherSignature(Cell));
        Check(Result, '1=;2=;3=;');
    end;

    [Test]
    procedure OwnInExtension_Observed()
    var
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 1 to 8 do
            if Cell <> 7 then
                Result += StrSubstNo('%1=%2;', Cell, RunExtension(Cell));
        Check(Result, '1=;2=;3=;4=;5=;6=;8=own;');
    end;

    [Test]
    procedure ProtectedInBasePage_CalledFromExtension_Observed()
    var
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 1 to 4 do
            Result += StrSubstNo('%1=%2;', Cell, RunProtectedBase(Cell));
        Check(Result, '1=;2=;3=;4=base;');
    end;

    [Test]
    [HandlerFunctions('LocalPageHandler,LocalModalPageHandler')]
    procedure OwnLocal_RunAndRunModal_Observed()
    var
        Cell: Integer;
        Result: Text;
    begin
        Prepare();
        for Cell := 6 to 7 do
            Result += StrSubstNo('%1=%2;', Cell, RunLocal(Cell));
        Check(Result, '6=ui;7=ui;');
    end;

    [Test]
    [HandlerFunctions('ExtensionPageHandler')]
    procedure OwnInExtension_Run_Observed()
    begin
        Prepare();
        Check(StrSubstNo('7=%1;', RunExtension(7)), '7=ui;');
    end;

    local procedure Prepare()
    var
        Row: Record "OPM Row";
    begin
        Row.DeleteAll();
        Row.PK := 1;
        Row.Insert();
        Log.Take();
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Actual);
        Observer.Expect('cells', Expected);
        Observer.Verify();
    end;

    local procedure RunLocal(Cell: Integer): Text
    var
        Page_: TestPage "OPM Own Local";
    begin
        Log.SetCell(Cell);
        Page_.OpenView();
        Page_.Go.Invoke();
        exit(Log.Take());
    end;

    local procedure RunAccess(Cell: Integer): Text
    var
        Page_: TestPage "OPM Own Access";
    begin
        Log.SetCell(Cell);
        Page_.OpenView();
        Page_.Go.Invoke();
        exit(Log.Take());
    end;

    local procedure RunList(Cell: Integer): Text
    var
        Page_: TestPage "OPM Own List";
    begin
        Log.SetCell(Cell);
        Page_.OpenView();
        Page_.Go.Invoke();
        exit(Log.Take());
    end;

    local procedure RunOtherSignature(Cell: Integer): Text
    var
        Page_: TestPage "OPM Own Other Signature";
    begin
        Log.SetCell(Cell);
        Page_.OpenView();
        Page_.Go.Invoke();
        exit(Log.Take());
    end;

    local procedure RunExtension(Cell: Integer): Text
    var
        Page_: TestPage "OPM Own In Extension";
    begin
        Log.SetCell(Cell);
        Page_.OpenView();
        Page_.GoExt.Invoke();
        exit(Log.Take());
    end;

    local procedure RunProtectedBase(Cell: Integer): Text
    var
        Page_: TestPage "OPM Protected In Base";
    begin
        Log.SetCell(Cell);
        Page_.OpenView();
        Page_.GoExt.Invoke();
        exit(Log.Take());
    end;

    [PageHandler]
    procedure LocalPageHandler(var Opened: TestPage "OPM Own Local")
    begin
        Log.Add('ui');
    end;

    [ModalPageHandler]
    procedure LocalModalPageHandler(var Opened: TestPage "OPM Own Local")
    begin
        Log.Add('ui');
    end;

    [PageHandler]
    procedure ExtensionPageHandler(var Opened: TestPage "OPM Own In Extension")
    begin
        Log.Add('ui');
    end;

    // The cells below (objects in OwnProcedurePageMethodShownFixtures.al) keep the short cell names of their probe.
    // 'NOERR' with code Dialog means that the call raised nothing.

    [Test]
    procedure A2F()
    var
        Page_: TestPage "OPM Act Beside";
    begin
        // Activate(false) beside own Activate() and Activate(Boolean): the platform method.
        Init(0, 1);
        Page_.OpenView();
        asserterror
        begin
            Page_.ActivateFalse.Invoke();
            Error('NOERR');
        end;
        Expect(StrSubstNo('Unhandled UI: Page %1', Page::"OPM Act Beside"), 'TestWrapped:MissingUIHandler', '');
    end;

    [Test]
    procedure A2VF()
    var
        Page_: TestPage "OPM Act Beside";
    begin
        Init(0, 1);
        Page_.OpenView();
        asserterror
        begin
            Page_.ActivateVariable.Invoke();
            Error('NOERR');
        end;
        Expect(StrSubstNo('Unhandled UI: Page %1', Page::"OPM Act Beside"), 'TestWrapped:MissingUIHandler', '');
    end;

    [Test]
    procedure A4N()
    var
        Page_: TestPage "OPM Act ExtOwn";
    begin
        // CurrPage.Activate in an extension that declares Activate(): the platform method.
        Init(0, 1);
        Page_.OpenView();
        asserterror
        begin
            Page_.ActivateNoParentheses.Invoke();
            Error('NOERR');
        end;
        Expect(StrSubstNo('Unhandled UI: Page %1', Page::"OPM Act ExtOwn"), 'TestWrapped:MissingUIHandler', '');
    end;

    [Test]
    procedure A6T()
    var
        Page_: TestPage "OPM Act ExtBoth";
    begin
        Init(0, 1);
        Page_.OpenView();
        asserterror
        begin
            Page_.ActivateTrue.Invoke();
            Error('NOERR');
        end;
        Expect(StrSubstNo('Unhandled UI: Page %1', Page::"OPM Act ExtBoth"), 'TestWrapped:MissingUIHandler', '');
    end;

    [Test]
    procedure HoT()
    var
        Host: TestPage "OPM Act HostPlain";
    begin
        Init(0, 1);
        Host.OpenView();
        asserterror
        begin
            Host.Lines.ActivateTrue.Invoke();
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'after;');
    end;

    [Test]
    [HandlerFunctions('PlainHostHandler')]
    procedure RoF()
    begin
        Init(0, 1);
        asserterror
        begin
            Page.Run(Page::"OPM Act HostPlain");
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'handler;after;');
    end;

    [Test]
    procedure HtT()
    var
        Host: TestPage "OPM Act HostT";
    begin
        // Activate(true) on a hosted part runs the part's row triggers and raises nothing.
        Init(0, 1);
        Host.OpenView();
        asserterror
        begin
            Host.Lines.ActivateTrue.Invoke();
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'agr;agr;agcr;agr;after;agr;agr;agr;agcr;');
    end;

    [Test]
    [HandlerFunctions('TriggerHostHandler')]
    procedure RtT()
    begin
        Init(0, 1);
        asserterror
        begin
            Page.Run(Page::"OPM Act HostT");
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'agr;agr;agcr;handler;agr;after;agr;agr;agr;agcr;');
    end;

    [Test]
    procedure OoOpenP()
    var
        Page_: TestPage "OPM Act OnOpen";
    begin
        // Activate in OnOpenPage, before the page is shown, raises nothing.
        Init(1, 1);
        asserterror
        begin
            Page_.OpenView();
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'open;');
    end;

    [Test]
    procedure OoOpenT()
    var
        Page_: TestPage "OPM Act OnOpen";
    begin
        Init(2, 1);
        asserterror
        begin
            Page_.OpenView();
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'open;');
    end;

    [Test]
    procedure OlOpenP()
    var
        Page_: TestPage "OPM Act OnOpenList";
    begin
        Init(1, 1);
        asserterror
        begin
            Page_.OpenView();
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'open;');
    end;

    [Test]
    procedure OlOpenT()
    var
        Page_: TestPage "OPM Act OnOpenList";
    begin
        Init(2, 1);
        asserterror
        begin
            Page_.OpenView();
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'open;');
    end;

    [Test]
    [HandlerFunctions('OnOpenHandler')]
    procedure OoRunOpenP()
    begin
        Init(1, 1);
        asserterror
        begin
            Page.Run(Page::"OPM Act OnOpen");
            Error('NOERR');
        end;
        Expect('NOERR', 'Dialog', 'open;handler;');
    end;

    [Test]
    procedure OpV()
    var
        Page_: TestPage "OPM Act Views";
    begin
        // SetTableView with another table in OnOpenPage: the error leaves no action, and the code is DB:Ok.
        Init(1, 1);
        asserterror
        begin
            Page_.OpenView();
            Error('NOERR');
        end;
        Expect(CopyFiltersError(), 'DB:Ok', '');
    end;

    [Test]
    procedure E5_View()
    var
        Page_: TestPage "OPM Act ExtOwn";
    begin
        // SetTableView with another table in an action: the error leaves the action.
        Init(0, 1);
        Page_.OpenView();
        asserterror Page_.ViewOther.Invoke();
        Expect(CopyFiltersError(), 'TestWrapped:CSide', '');
    end;

    [Test]
    procedure I2()
    var
        Page_: TestPage "OPM Act Mismatch";
    begin
        Init(0, 1);
        Page_.OpenView();
        Page_.ViewCaught.Invoke();
        Assert.AreEqual(CopyFiltersError() + '|DB:Ok;', Log.Take(), 'trail');
    end;

    [Test]
    procedure I3()
    var
        Page_: TestPage "OPM Act Mismatch";
    begin
        Init(0, 1);
        Page_.OpenView();
        Page_.SetTableCaught.Invoke();
        Assert.AreEqual('The table IDs do not match.|TableIdMismatch;', Log.Take(), 'trail');
    end;

    [Test]
    procedure U3()
    var
        Page_: TestPage "OPM Act Mismatch";
    begin
        Init(0, 1);
        Page_.OpenView();
        asserterror
        begin
            Page_.SetTableOut.Invoke();
            Error('NOERR');
        end;
        Expect('The table IDs do not match.', 'TestWrapped:TableIdMismatch', '');
    end;

    [Test]
    procedure UnO()
    var
        Sel: Page "OPM Act Sel";
    begin
        // SetSelectionFilter into another table on a page variable that was never opened.
        Init(0, 2);
        asserterror
        begin
            SelectIntoOther(Sel);
            Error('NOERR');
        end;
        Expect('The table IDs do not match.', 'TableIdMismatch', '');
    end;

    [Test]
    [HandlerFunctions('SelOkHandler')]
    procedure ClO()
    var
        Sel: Page "OPM Act Sel";
    begin
        Init(0, 2);
        Sel.LookupMode(true);
        Sel.RunModal();
        asserterror
        begin
            SelectIntoOther(Sel);
            Error('NOERR');
        end;
        Expect('The table IDs do not match.', 'TableIdMismatch', '');
    end;

    [Test]
    procedure F6Local()
    var
        Row: Record "OPM Row";
        Variable: Page "OPM Act LocalSel";
    begin
        // A local own SetSelectionFilter is not reachable through a page variable: the platform method runs.
        Init(0, 1);
        Variable.SetSelectionFilter(Row);
        Assert.AreEqual('', Log.Take(), 'trail');
    end;

    [Test]
    procedure F6Public()
    var
        Row: Record "OPM Row";
        Variable: Page "OPM Act PublicSel";
    begin
        Init(0, 1);
        Variable.SetSelectionFilter(Row);
        Assert.AreEqual('own;', Log.Take(), 'trail');
    end;

    [Test]
    procedure F6None()
    var
        Row: Record "OPM Row";
        Variable: Page "OPM Act NoSel";
    begin
        Init(0, 1);
        Variable.SetSelectionFilter(Row);
        Assert.AreEqual('', Log.Take(), 'trail');
    end;

    local procedure Init(Which: Integer; Rows: Integer)
    var
        Row: Record "OPM Row";
        Number: Integer;
    begin
        Row.DeleteAll();
        for Number := 1 to Rows do begin
            Row.PK := Number;
            Row.Insert();
        end;
        Commit();
        Log.Take();
        Log.SetCell(Which);
        ClearLastError();
    end;

    local procedure Expect(ErrorText: Text; ErrorCode: Text; Trail: Text)
    begin
        Assert.AreEqual(ErrorText, GetLastErrorText(), 'error text');
        Assert.AreEqual(ErrorCode, GetLastErrorCode(), 'error code');
        Assert.AreEqual(Trail, Log.Take(), 'trail');
        Log.SetCell(0);
    end;

    local procedure CopyFiltersError(): Text
    begin
        exit('Copying all filters at once can only be done between records that belong to the same table.\\Table: OPM Row <-- OPM Act Other\\Copy the necessary filters individually.');
    end;

    local procedure SelectIntoOther(var Sel: Page "OPM Act Sel")
    var
        Other: Record "OPM Act Other";
    begin
        Sel.SetSelectionFilter(Other);
    end;

    [PageHandler]
    procedure PlainHostHandler(var Host: TestPage "OPM Act HostPlain")
    begin
        Log.Add('handler;');
        Host.Lines.ActivateFalse.Invoke();
    end;

    [PageHandler]
    procedure TriggerHostHandler(var Host: TestPage "OPM Act HostT")
    begin
        Log.Add('handler;');
        Host.Lines.ActivateTrue.Invoke();
    end;

    [PageHandler]
    procedure OnOpenHandler(var Opened: TestPage "OPM Act OnOpen")
    begin
        Log.Add('handler;');
    end;

    [ModalPageHandler]
    procedure SelOkHandler(var Sel: TestPage "OPM Act Sel")
    begin
        Sel.OK().Invoke();
    end;
}
