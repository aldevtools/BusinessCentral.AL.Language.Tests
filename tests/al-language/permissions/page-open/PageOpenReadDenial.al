// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: Probe Observer (69160); PageOpenReadDenialObjects.al (89126-89140); Permissions Mock (131006) from the dependency.
// Probe (al-runner 12432): what a page open raises when OnAfterGetRecord reads a table the assigned sets do not grant Read on.
// BC versions: 27, 28, 29

codeunit 89128 "PERM PageOpen Read Denial"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Log: Codeunit "PERM PageOpen Log";

    [Test]
    procedure ListPageRun()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadList(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure ListOpenView()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.OpenView();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadList(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure ListOpenEdit()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.OpenEdit();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadList(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure ListRunModal()
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Page.RunModal(Page::"PERM PageOpen List");
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure CardPageRun()
    var
        Opened: TestPage "PERM PageOpen Card";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Card");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadCard(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure CardOpenView()
    var
        Opened: TestPage "PERM PageOpen Card";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.OpenView();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadCard(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure CardOpenEdit()
    var
        Opened: TestPage "PERM PageOpen Card";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.OpenEdit();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadCard(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure CaptionPageRun()
    var
        Opened: TestPage "PERM PageOpen Caption";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Caption");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadCaption(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure ListPageRunTwoRows()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(2, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadList(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure ListPageRunNoRows()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(0, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadList(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure ListPageRunGranted()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(1, 'PERM PO GRANT');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadList(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure StatementGetPageRun()
    var
        Opened: TestPage "PERM PageOpen Stmt";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Stmt");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadStmt(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure CodeunitGetPageRun()
    var
        Opened: TestPage "PERM PageOpen Unit";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Unit");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadUnit(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure CalcFieldsPageRun()
    var
        Opened: TestPage "PERM PageOpen Calc";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Calc");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadCalc(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure FindSetPageRun()
    var
        Opened: TestPage "PERM PageOpen FindSet";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen FindSet");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadFindSet(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure IsEmptyPageRun()
    var
        Opened: TestPage "PERM PageOpen IsEmpty";
        Value: Text;
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen IsEmpty");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadIsEmpty(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainVarRun()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Opening: Page "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadPlain(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainStaticRun()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Plain");
            Error('PERM opened');
        end;
        Finally();
        if not TryReadPlain(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainVarRunFullSet()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Opening: Page "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadPlain(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainVarRunThenRead()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Opening: Page "PERM PageOpen Plain";
        Value: Text;
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Value := Opened."Code".Value();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadPlain(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainOpenView()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Value: Text;
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.OpenView();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadPlain(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainOpenEdit()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Value: Text;
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.OpenEdit();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadPlain(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure PlainVarRunModal()
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opening.RunModal();
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure PlainCardVarRun()
    var
        Opened: TestPage "PERM PageOpen PlainCard";
        Opening: Page "PERM PageOpen PlainCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadPlainCard(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure PlainCardOpenView()
    var
        Opened: TestPage "PERM PageOpen PlainCard";
        Value: Text;
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.OpenView();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        if not TryReadPlainCard(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure LoggedVarRun()
    var
        Opened: TestPage "PERM PageOpen Logged";
        Opening: Page "PERM PageOpen Logged";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadLogged(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure ClosersVarRun()
    var
        Opened: TestPage "PERM PageOpen Closers";
        Opening: Page "PERM PageOpen Closers";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadClosers(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure FlowFieldOnReadTable()
    var
        Opened: TestPage "PERM PageOpen FlowUnshown";
        Opening: Page "PERM PageOpen FlowUnshown";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadFlowUnshown(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure FlowFieldOnOtherDenied()
    var
        Opened: TestPage "PERM PageOpen FlowOther";
        Opening: Page "PERM PageOpen FlowOther";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadFlowOther(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [Test]
    procedure FlowFieldOnOtherGranted()
    var
        Opened: TestPage "PERM PageOpen FlowOther";
        Opening: Page "PERM PageOpen FlowOther";
    begin
        Initialize(1, 'PERM PO READ2');
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        if not TryReadFlowOther(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [ModalPageHandler]
    procedure ListHandler(var Opened: TestPage "PERM PageOpen List")
    begin
        Log.Add('handler ' + Opened."Code".Value());
        Opened.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainHandler(var Opened: TestPage "PERM PageOpen Plain")
    begin
        Log.Add('handler ' + Opened."Code".Value());
        Opened.OK().Invoke();
    end;

    local procedure Initialize(RowCount: Integer; SetName: Code[20])
    var
        Row: Record "PERM PageOpen Row";
        FlowRow: Record "PERM PageOpen FlowRow";
        Flow2Row: Record "PERM PageOpen Flow2Row";
        Extra: Record "PERM PageOpen Extra";
        Extra2: Record "PERM PageOpen Extra2";
        Index: Integer;
    begin
        Row.DeleteAll();
        FlowRow.DeleteAll();
        Flow2Row.DeleteAll();
        Extra2.DeleteAll();
        Extra.DeleteAll();
        for Index := 1 to RowCount do begin
            Row."Code" := 'R' + Format(Index);
            Row.Insert();
            FlowRow."Code" := Row."Code";
            FlowRow.Insert();
            Flow2Row."Code" := Row."Code";
            Flow2Row.Insert();
            Extra2."Code" := Row."Code";
            Extra2.Insert();
            Extra."Code" := Row."Code";
            Extra.Insert();
        end;
        Commit();
        Log.Take();
        ClearLastError();
        Mock.Start();
        Mock.Set(SetName);
    end;

    local procedure Finally()
    var
        ErrorText: Text;
        ErrorCode: Text;
    begin
        ErrorText := GetLastErrorText();
        ErrorCode := GetLastErrorCode();
        Mock.Stop();
        ClearLastError();
        Observer.Observe('open', ErrorText + ' | ' + ErrorCode);
        Observer.Observe('log', Log.Take());
    end;

    [TryFunction]
    local procedure TryReadList(var Opened: TestPage "PERM PageOpen List")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadCard(var Opened: TestPage "PERM PageOpen Card")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadCaption(var Opened: TestPage "PERM PageOpen Caption")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadStmt(var Opened: TestPage "PERM PageOpen Stmt")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadUnit(var Opened: TestPage "PERM PageOpen Unit")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadCalc(var Opened: TestPage "PERM PageOpen Calc")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadFindSet(var Opened: TestPage "PERM PageOpen FindSet")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadIsEmpty(var Opened: TestPage "PERM PageOpen IsEmpty")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadPlain(var Opened: TestPage "PERM PageOpen Plain")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadPlainCard(var Opened: TestPage "PERM PageOpen PlainCard")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadLogged(var Opened: TestPage "PERM PageOpen Logged")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadClosers(var Opened: TestPage "PERM PageOpen Closers")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadFlowUnshown(var Opened: TestPage "PERM PageOpen FlowUnshown")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadFlowOther(var Opened: TestPage "PERM PageOpen FlowOther")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [Test]
    procedure ExactLocalPageVar()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror RunExact(Opened);
        Observer.Observe('before stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Mock.Stop();
        Observer.Observe('after stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Finish();
    end;

    [Test]
    procedure ExactLocalPageVarThenError()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            RunExact(Opened);
            Error('PERM opened');
        end;
        Observer.Observe('before stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Mock.Stop();
        Observer.Observe('after stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Finish();
    end;

    [Test]
    procedure ExactOuterPageVar()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror RunExactWith(Opened, Opening);
        Observer.Observe('before stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Mock.Stop();
        Observer.Observe('after stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Finish();
    end;

    [Test]
    procedure ExactSetWithOtherPage()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT2');
        asserterror RunExact(Opened);
        Observer.Observe('before stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Mock.Stop();
        Observer.Observe('after stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Finish();
    end;

    [Test]
    procedure ExactSetWithFlowFieldTable()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT3');
        asserterror RunExact(Opened);
        Observer.Observe('before stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Mock.Stop();
        Observer.Observe('after stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Finish();
    end;

    local procedure InitializeExact(SetName: Code[20])
    var
        Row: Record "PERM PageOpen ExactRow";
    begin
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Insert();
        Initialize(1, SetName);
    end;

    local procedure RunExact(var Opened: TestPage "PERM PageOpen Exact")
    var
        Opening: Page "PERM PageOpen Exact";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunExactWith(var Opened: TestPage "PERM PageOpen Exact"; var Opening: Page "PERM PageOpen Exact")
    begin
        Opened.Trap();
        Opening.Run();
    end;

    [Test]
    procedure InlineRunExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.Trap();
            Opening.Run();
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure TrapOutsideRunExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        Opened.Trap();
        asserterror Opening.Run();
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure RunOnlyProcExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        Opened.Trap();
        asserterror RunOnly(Opening);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcRunPlain()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunPlain(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcStaticRunExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror StaticRunExact(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcOpenViewExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror OpenViewExact(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcOpenEditExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror OpenEditExact(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure InlineOpenViewExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.OpenView();
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure InlineOpenEditExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.OpenEdit();
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure InlineStaticRunExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Exact");
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure TrapOutsideBlockRunExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        Opened.Trap();
        asserterror begin
            Opening.Run();
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure ProcRunModalPlain()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunModalPlain();
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcRunPlainCard()
    var
        Opened: TestPage "PERM PageOpen PlainCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunPlainCard(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure TwoProcRunExact()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror OuterRunExact(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcRunGrantedPlain()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO GRANT');
        asserterror begin
            RunPlain(Opened);
            Error('PERM opened [' + Opened."Code".Value() + ']');
        end;
        Finally();
        Observer.Finish();
    end;

    local procedure RunOnly(var Opening: Page "PERM PageOpen Exact")
    begin
        Opening.Run();
    end;

    local procedure RunPlain(var Opened: TestPage "PERM PageOpen Plain")
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure StaticRunExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        Opened.Trap();
        Page.Run(Page::"PERM PageOpen Exact");
    end;

    local procedure OpenViewExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        Opened.OpenView();
    end;

    local procedure OpenEditExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        Opened.OpenEdit();
    end;

    local procedure RunModalPlain()
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Opening.RunModal();
    end;

    local procedure RunPlainCard(var Opened: TestPage "PERM PageOpen PlainCard")
    var
        Opening: Page "PERM PageOpen PlainCard";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure OuterRunExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        RunExact(Opened);
    end;

    [Test]
    procedure ProcCaption()
    var
        Opened: TestPage "PERM PageOpen Caption";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunCaption(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcStmt()
    var
        Opened: TestPage "PERM PageOpen Stmt";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunStmt(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcUnit()
    var
        Opened: TestPage "PERM PageOpen Unit";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunUnit(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcCalc()
    var
        Opened: TestPage "PERM PageOpen Calc";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunCalc(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcFindSet()
    var
        Opened: TestPage "PERM PageOpen FindSet";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunFindSet(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcIsEmpty()
    var
        Opened: TestPage "PERM PageOpen IsEmpty";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunIsEmpty(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcList()
    var
        Opened: TestPage "PERM PageOpen List";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunList(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcLogged()
    var
        Opened: TestPage "PERM PageOpen Logged";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunLogged(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcTwoRows()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(2, 'PERM PO READ');
        asserterror begin
            RunPlain(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcAsserterrorInside()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        AssertRunInside(Opened);
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure CodeunitProcRun()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Opener: Codeunit "PERM PageOpen Opener";
    begin
        Initialize(1, 'PERM PO READ');
        Opened.Trap();
        asserterror begin
            Opener.RunPlain();
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure CodeunitOnRunRun()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        Opened.Trap();
        asserterror begin
            Codeunit.Run(Codeunit::"PERM PageOpen Opener");
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure TryFunctionRun()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        if TryRunPlainPage(Opened) then
            Observer.Observe('try', 'true')
        else
            Observer.Observe('try', 'false');
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure ProcListTwoRows()
    var
        Opened: TestPage "PERM PageOpen List";
    begin
        Initialize(2, 'PERM PO READ');
        asserterror begin
            RunList(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Finish();
    end;

    local procedure RunCaption(var Opened: TestPage "PERM PageOpen Caption")
    var
        Opening: Page "PERM PageOpen Caption";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunStmt(var Opened: TestPage "PERM PageOpen Stmt")
    var
        Opening: Page "PERM PageOpen Stmt";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunUnit(var Opened: TestPage "PERM PageOpen Unit")
    var
        Opening: Page "PERM PageOpen Unit";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunCalc(var Opened: TestPage "PERM PageOpen Calc")
    var
        Opening: Page "PERM PageOpen Calc";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunFindSet(var Opened: TestPage "PERM PageOpen FindSet")
    var
        Opening: Page "PERM PageOpen FindSet";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunIsEmpty(var Opened: TestPage "PERM PageOpen IsEmpty")
    var
        Opening: Page "PERM PageOpen IsEmpty";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunList(var Opened: TestPage "PERM PageOpen List")
    var
        Opening: Page "PERM PageOpen List";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunLogged(var Opened: TestPage "PERM PageOpen Logged")
    var
        Opening: Page "PERM PageOpen Logged";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure AssertRunInside(var Opened: TestPage "PERM PageOpen Plain")
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
    end;

    [TryFunction]
    local procedure TryRunPlainPage(var Opened: TestPage "PERM PageOpen Plain")
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Opened.Trap();
        Opening.Run();
    end;
}
