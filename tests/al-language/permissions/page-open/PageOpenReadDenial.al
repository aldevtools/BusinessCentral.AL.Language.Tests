// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: Probe Observer (69160); PageOpenReadDenialObjects.al (71412-71419); Permissions Mock (131006) from the dependency.
// Probe (al-runner 12432): what a page open raises when OnAfterGetRecord reads a table the assigned sets do not grant Read on.
// BC versions: 27, 28, 29

codeunit 71414 "PERM PageOpen Read Denial"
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

    [ModalPageHandler]
    procedure ListHandler(var Opened: TestPage "PERM PageOpen List")
    begin
        Log.Add('handler ' + Opened."Code".Value());
        Opened.OK().Invoke();
    end;

    local procedure Initialize(RowCount: Integer; SetName: Code[20])
    var
        Row: Record "PERM PageOpen Row";
        Extra: Record "PERM PageOpen Extra";
        Index: Integer;
    begin
        Row.DeleteAll();
        Extra.DeleteAll();
        for Index := 1 to RowCount do begin
            Row."Code" := 'R' + Format(Index);
            Row.Insert();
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
}
