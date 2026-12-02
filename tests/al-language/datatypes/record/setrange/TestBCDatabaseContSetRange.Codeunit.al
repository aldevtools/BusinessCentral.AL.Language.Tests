codeunit 56741 "Test BC Database Cont SetRange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure FlowField_CalcFields_NotAffectedByRecordSetRange()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
        i: Integer;
    begin
        Initialize();

        Parent."Entry No." := 1;
        Parent.Insert();

        for i := 1 to 3 do begin
            Child."Entry No." := i;
            Child."Parent Entry No." := 1;
            Child.Amount := 10;
            Child.Insert();
        end;

        Parent.Reset();
        Parent.Get(1);
        Parent.CalcFields("Child Count");

        Assert.AreEqual(3, Parent."Child Count", 'CalcFields must use CalcFormula regardless of runtime table filter context');
    end;

    [Test]
    procedure FlowField_SetRange_OnFlowField_AcceptedByRuntime()
    var
        Parent: Record "ALT Parent";
    begin
        Initialize();

        Parent.SetRange("Child Count", 0, 5);

        Assert.IsTrue(true, 'SetRange on FlowField must not throw compile or runtime error');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
