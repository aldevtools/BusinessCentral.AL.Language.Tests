// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: OwnProcedureBesidePageMethodFixtures.al
// A procedure with the signature of a page method: which one a CurrPage call, a bare call and a page variable run.
// Measured on BC 28.5 (local container, standalone app). An empty value means the own procedure did not run; 'ui' that
// the page handler of the platform Run or RunModal ran.

codeunit 54741 "OPM Own Method Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "OPM Log";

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
}
