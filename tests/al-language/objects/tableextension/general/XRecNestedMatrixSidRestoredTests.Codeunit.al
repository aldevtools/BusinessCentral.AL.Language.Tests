// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidRestoredObjects.al
// Probe (al-runner issue 6924, pull request 11114): Modify and Rename of a variable with another SystemId than its row's, while
//   OnModify/OnRename or an OnBefore event subscriber puts the row's SystemId back, by assignment or by reading the row again,
//   on a current and on a stale variable.
//   Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80692 "LT XN7P Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Got: Text;

    local procedure Cell(Op: Text; Stale: Boolean; HookAt: Text; How: Text)
    var
        Row: Record "LT XN7P Row";
        Arm: Codeunit "LT XN7P Arm";
        Worker: Codeunit "LT XN7P Worker";
        Outcome: Text;
        Rows: Text;
        Id: Guid;
    begin
        Arm.Stop();
        Row.DeleteAll();
        Row.Init();
        Row.K := 'A';
        Row.Val := 'v0';
        Row.Insert();
        Id := Row.SystemId;
        Commit();
        Worker.Prepare(Op, Stale, HookAt, How);
        ClearLastError();
        if Worker.Run() then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        Arm.Stop();
        if Row.FindSet() then
            repeat
                Rows += StrSubstNo('[%1 %2 sameid=%3]', Row.K, Row.Val, Row.SystemId = Id);
            until Row.Next() = 0;
        Got := StrSubstNo('ran=%1 rows=%2 out=%3', Arm.Ran(), Rows, Outcome);
    end;

    [Test]
    procedure Modify_Cur_Trigger_assign()
    begin
        Cell('Modify', false, 'T', 'assign');
        Assert.AreEqual('ran=S rows=[A v0 sameid=Yes] out=19@1438', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Modify_Cur_Sub_assign()
    begin
        Cell('Modify', false, 'S', 'assign');
        Assert.AreEqual('ran=S rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Modify_Cur_Sub_reread()
    begin
        Cell('Modify', false, 'S', 'reread');
        Assert.AreEqual('ran=S rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Modify_Stale_Sub_assign()
    begin
        Cell('Modify', true, 'S', 'assign');
        Assert.AreEqual('ran=S rows=[A v0 sameid=Yes] out=DB:RecordChanged', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Modify_Stale_Sub_reread()
    begin
        Cell('Modify', true, 'S', 'reread');
        Assert.AreEqual('ran=S rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Cur_Trigger_assign()
    begin
        Cell('ModifyTrue', false, 'T', 'assign');
        Assert.AreEqual('ran=ST rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Cur_Trigger_reread()
    begin
        Cell('ModifyTrue', false, 'T', 'reread');
        Assert.AreEqual('ran=ST rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Cur_Sub_assign()
    begin
        Cell('ModifyTrue', false, 'S', 'assign');
        Assert.AreEqual('ran=ST rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Cur_Sub_reread()
    begin
        Cell('ModifyTrue', false, 'S', 'reread');
        Assert.AreEqual('ran=ST rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Stale_Trigger_assign()
    begin
        Cell('ModifyTrue', true, 'T', 'assign');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=DB:RecordChanged', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Stale_Trigger_reread()
    begin
        Cell('ModifyTrue', true, 'T', 'reread');
        Assert.AreEqual('ran=ST rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Stale_Sub_assign()
    begin
        Cell('ModifyTrue', true, 'S', 'assign');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=DB:RecordChanged', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure ModifyTrue_Stale_Sub_reread()
    begin
        Cell('ModifyTrue', true, 'S', 'reread');
        Assert.AreEqual('ran=ST rows=[A mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Cur_Trigger_assign()
    begin
        Cell('Rename', false, 'T', 'assign');
        Assert.AreEqual('ran=ST rows=[B mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Cur_Trigger_reread()
    begin
        Cell('Rename', false, 'T', 'reread');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=19@1438', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Cur_Sub_assign()
    begin
        Cell('Rename', false, 'S', 'assign');
        Assert.AreEqual('ran=ST rows=[B mine sameid=Yes] out=ok', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Cur_Sub_reread()
    begin
        Cell('Rename', false, 'S', 'reread');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=19@1438', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Stale_Trigger_assign()
    begin
        Cell('Rename', true, 'T', 'assign');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=DB:RecordChanged', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Stale_Trigger_reread()
    begin
        Cell('Rename', true, 'T', 'reread');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=19@1438', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Stale_Sub_assign()
    begin
        Cell('Rename', true, 'S', 'assign');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=DB:RecordChanged', Got, 'what ran, the stored row and the error code');
    end;

    [Test]
    procedure Rename_Stale_Sub_reread()
    begin
        Cell('Rename', true, 'S', 'reread');
        Assert.AreEqual('ran=ST rows=[A v0 sameid=Yes] out=19@1438', Got, 'what ran, the stored row and the error code');
    end;
}
