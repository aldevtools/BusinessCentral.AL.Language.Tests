// Last error of BindSubscription and UnbindSubscription, statement form and Boolean form.
// A codeunit without EventSubscriberInstance = Manual fails both calls in every state. A manual codeunit fails only a bind
// of an instance that is already bound. A failure leaves EventBinding as last error in both forms; a success leaves the
// last error as it was.
// Actions per test: A1 bind fresh, A2 bind again, A3 unbind never bound, A4 unbind bound, A5 unbind twice.
// s0/s1 = statement form without/with an earlier last error, b0/b1 = Boolean form (0 = false, 1 = true).
// Each cell: result, GetLastErrorCode, GetLastErrorText (the codeunit id as #), call stack empty or not.
// GetLastErrorText(true) gives the same text as GetLastErrorText: it is not redacted.
// GetLastErrorObject needs a .NET variable: GetLastErrorObjectEventBinding.al of the OnPrem DotNet app.
// Not measured: page event subscribers, a codeunit of another app.
codeunit 61991 "BLE Last Error Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        NotManualTxt: Label 'The binding of codeunit # was unsuccessful. The codeunit does not use manual binding', Locked = true;
        BoundTxt: Label 'The binding of codeunit # was unsuccessful. The codeunit has already been bound.', Locked = true;

    [Test]
    procedure StaticSingleInstanceCodeunitFailsBothCalls()
    begin
        CheckNotManual(3);
    end;

    [Test]
    procedure FailureTextIsNotRedactedForSupport()
    var
        Static: Codeunit "BLE Static";
        Manual: Codeunit "BLE Manual Table";
        Id: Text;
    begin
        Id := Format(Codeunit::"BLE Static", 0, 9);
        ClearLastError();
        Assert.IsFalse(BindSubscription(Static), 'bind static');
        Assert.AreEqual(NotManualTxt.Replace('#', Id), GetLastErrorText(true), 'Boolean form');
        asserterror UnbindSubscription(Static);
        Assert.AreEqual(NotManualTxt.Replace('#', Id), GetLastErrorText(true), 'statement form');

        BindSubscription(Manual);
        ClearLastError();
        Assert.IsFalse(BindSubscription(Manual), 'second bind');
        Assert.AreEqual(BoundTxt.Replace('#', Format(Codeunit::"BLE Manual Table", 0, 9)), GetLastErrorText(true), 'already bound');
    end;

    [Test]
    procedure ManualCodeunitUnbindSucceedsBoundOrNot()
    var
        Action: Integer;
    begin
        for Action := 3 to 5 do
            CheckSucceeding(4, Action);
    end;

    [Test]
    procedure ManualCodeunitWithoutSubscriberFailsOnlyASecondBind()
    begin
        CheckManual(5);
    end;

    [Test]
    procedure ManualSingleInstanceCodeunitFailsOnlyASecondBind()
    begin
        CheckManual(6);
    end;

    [Test]
    procedure ManualTableEventCodeunitFailsOnlyASecondBind()
    begin
        CheckManual(7);
    end;

    [Test]
    procedure FalseBindInsideATryFunctionAndCodeunitRun()
    var
        Row: Record "BLE Row";
        Static: Codeunit "BLE Static";
        Ok: Boolean;
        Inner: Boolean;
        Failed: Text;
    begin
        Failed := 'EventBinding,' + NotManualTxt + ',stack';
        Row.DeleteAll();
        Commit();
        Row.Id := 'TRY';
        Row.Insert();

        ClearLastError();
        Ok := TryBind(Static, Inner);
        Assert.IsTrue(Ok, 'try');
        Assert.IsFalse(Inner, 'bind in try');
        Assert.AreEqual(Failed, Snap(), 'after try');
        Assert.IsTrue(Row.Get('TRY'), 'row written before the try');

        Earlier();
        Ok := TryBind(Static, Inner);
        Assert.IsTrue(Ok, 'try with an earlier error');
        Assert.IsFalse(Inner, 'bind in try with an earlier error');
        Assert.AreEqual(Failed, Snap(), 'the earlier error is replaced');

        Row.Id := 'DIRECT';
        Row.Insert();
        ClearLastError();
        Inner := BindSubscription(Static);
        Assert.IsFalse(Inner, 'direct bind');
        Assert.AreEqual(Failed, Snap(), 'after direct bind');
        Assert.IsTrue(Row.Get('DIRECT'), 'row written before the bind');

        Commit();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"BLE Runner");
        Assert.IsTrue(Ok, 'run');
        Assert.AreEqual(Failed, Snap(), 'after run');
        Assert.IsTrue(Row.Get('RUN'), 'row written in the run');
        asserterror Error('ROLL');
        Assert.IsTrue(Row.Get('RUN'), 'row after a later rollback');
    end;

    [TryFunction]
    local procedure TryBind(var Static: Codeunit "BLE Static"; var Inner: Boolean)
    begin
        Inner := BindSubscription(Static);
    end;

    local procedure CheckNotManual(Kind: Integer)
    var
        Failed: Text;
        Action: Integer;
    begin
        Failed := 'EventBinding,' + NotManualTxt + ',stack';
        for Action := 1 to 5 do
            CheckFailing(Kind, Action, Failed);
    end;

    local procedure CheckManual(Kind: Integer)
    var
        Action: Integer;
    begin
        for Action := 1 to 5 do
            if Action = 2 then
                CheckFailing(Kind, Action, 'EventBinding,' + BoundTxt + ',stack')
            else
                CheckSucceeding(Kind, Action);
    end;

    local procedure CheckSucceeding(Kind: Integer; Action: Integer)
    begin
        Assert.AreEqual('ok,,,nostack', StmtCell(Kind, Action, false), StrSubstNo('A%1 s0', Action));
        Assert.AreEqual('ok,Dialog,EARLIER,stack', StmtCell(Kind, Action, true), StrSubstNo('A%1 s1', Action));
        Assert.AreEqual('1,,,nostack', BoolCell(Kind, Action, false), StrSubstNo('A%1 b0', Action));
        Assert.AreEqual('1,Dialog,EARLIER,stack', BoolCell(Kind, Action, true), StrSubstNo('A%1 b1', Action));
    end;

    local procedure CheckFailing(Kind: Integer; Action: Integer; Failed: Text)
    begin
        Assert.AreEqual('R,' + Failed, StmtCell(Kind, Action, false), StrSubstNo('A%1 s0', Action));
        Assert.AreEqual('R,' + Failed, StmtCell(Kind, Action, true), StrSubstNo('A%1 s1', Action));
        Assert.AreEqual('0,' + Failed, BoolCell(Kind, Action, false), StrSubstNo('A%1 b0', Action));
        Assert.AreEqual('0,' + Failed, BoolCell(Kind, Action, true), StrSubstNo('A%1 b1', Action));
    end;

    local procedure Prep(var Instances: Codeunit "BLE Instances"; Kind: Integer; Action: Integer; WithEarlier: Boolean)
    begin
        // A SingleInstance codeunit keeps its binding from cell to cell, so every cell starts with an unbind.
        if Instances.Bool(Kind, false) then;
        if Action in [2, 4, 5] then
            if Instances.Bool(Kind, true) then;
        if Action = 5 then
            if Instances.Bool(Kind, false) then;
        if WithEarlier then
            Earlier()
        else
            ClearLastError();
    end;

    local procedure StmtCell(Kind: Integer; Action: Integer; WithEarlier: Boolean): Text
    var
        First: Codeunit "BLE Instances";
        Second: Codeunit "BLE Instances";
    begin
        Prep(First, Kind, Action, WithEarlier);
        if not TryStmt(First, Kind, Action <= 2) then
            exit('R,' + Snap());
        // A call that did not raise is made again outside the TryFunction, so the last error is read after a plain call.
        Prep(Second, Kind, Action, WithEarlier);
        Second.Stmt(Kind, Action <= 2);
        exit('ok,' + Snap());
    end;

    [TryFunction]
    local procedure TryStmt(var Instances: Codeunit "BLE Instances"; Kind: Integer; IsBind: Boolean)
    begin
        Instances.Stmt(Kind, IsBind);
    end;

    local procedure BoolCell(Kind: Integer; Action: Integer; WithEarlier: Boolean): Text
    var
        Instances: Codeunit "BLE Instances";
        Ok: Boolean;
    begin
        Prep(Instances, Kind, Action, WithEarlier);
        Ok := Instances.Bool(Kind, Action <= 2);
        exit(Format(Ok, 0, 2) + ',' + Snap());
    end;

    local procedure Earlier()
    begin
        ClearLastError();
        if not TryError() then;
    end;

    [TryFunction]
    local procedure TryError()
    begin
        Error('EARLIER');
    end;

    local procedure Snap(): Text
    var
        Msg: Text;
        Stack: Text;
        Id: Integer;
    begin
        Msg := GetLastErrorText();
        if GetLastErrorCallStack() = '' then
            Stack := 'nostack'
        else
            Stack := 'stack';
        for Id := Codeunit::"BLE Static" to Codeunit::"BLE Manual Table" do
            Msg := Msg.Replace(Format(Id, 0, 9), '#');
        exit(GetLastErrorCode() + ',' + Msg + ',' + Stack);
    end;
}
