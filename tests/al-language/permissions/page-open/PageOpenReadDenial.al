// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: Probe Observer (69160); PageOpenReadDenialObjects.al (71412-71419); Permissions Mock (131006) from the dependency.
// Probe (al-runner 12432): what a page open raises when OnAfterGetRecord reads a table the assigned sets do not grant Read on.
// BC versions: 27, 28, 29

codeunit 71414 "LT PO Read Denial"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Log: Codeunit "LT PO Log";

    [Test]
    procedure ListPageRun()
    var
        Opened: TestPage "LT PO List";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO List";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.OpenView();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO List";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.OpenEdit();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Page.RunModal(Page::"LT PO List");
            Error('LT PO opened');
        end;
        Finally();
        Observer.Finish();
    end;

    [Test]
    procedure CardPageRun()
    var
        Opened: TestPage "LT PO Card";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO Card");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO Card";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.OpenView();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO Card";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.OpenEdit();
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO Caption";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO Caption");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO List";
        Value: Text;
    begin
        Arrange(2, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO List";
        Value: Text;
    begin
        Arrange(0, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO List";
        Value: Text;
    begin
        Arrange(1, 'LT PO GRANT');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO Stmt";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO Stmt");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO Unit";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO Unit");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO Calc";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO Calc");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO FindSet";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO FindSet");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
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
        Opened: TestPage "LT PO IsEmpty";
        Value: Text;
    begin
        Arrange(1, 'LT PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"LT PO IsEmpty");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('LT PO opened [' + Value + ']');
        end;
        Finally();
        if not TryReadIsEmpty(Opened) then
            Observer.ObserveError('after')
        else
            Observer.Observe('after', 'readable');
        Observer.Finish();
    end;

    [ModalPageHandler]
    procedure ListHandler(var Opened: TestPage "LT PO List")
    begin
        Log.Add('handler');
        Opened.OK().Invoke();
    end;

    local procedure Arrange(RowCount: Integer; SetName: Code[20])
    var
        Row: Record "LT PO Row";
        Extra: Record "LT PO Extra";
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
    local procedure TryReadList(var Opened: TestPage "LT PO List")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadCard(var Opened: TestPage "LT PO Card")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadCaption(var Opened: TestPage "LT PO Caption")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadStmt(var Opened: TestPage "LT PO Stmt")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadUnit(var Opened: TestPage "LT PO Unit")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadCalc(var Opened: TestPage "LT PO Calc")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadFindSet(var Opened: TestPage "LT PO FindSet")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadIsEmpty(var Opened: TestPage "LT PO IsEmpty")
    var
        Value: Text;
    begin
        Value := Opened."Code".Value();
    end;
}
