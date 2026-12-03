codeunit 56534 "Test Record Filter GetPosition"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_GetPosition_ReturnsCurrentKey()
    var
        Rec: Record "ALT Universal";
        Position: Text;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        Rec.FindFirst();
        Position := Rec.GetPosition();
        Assert.AreNotEqual('', Position, 'GetPosition should return non-empty string');
    end;

    [Test]
    procedure Record_GetPosition_UseNamesFalse_ReturnsNumbers()
    var
        Rec: Record "ALT Universal";
        Position: Text;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        Rec.FindFirst();
        Position := Rec.GetPosition(false);
        Assert.AreNotEqual('', Position, 'GetPosition(false) should return non-empty position string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure InsertTestRecords(var Rec: Record "ALT Universal"; StartNo: Integer; EndNo: Integer)
    var
        i: Integer;
    begin
        for i := StartNo to EndNo do begin
            Rec."Entry No." := i;
            Rec."Integer Field" := i * 10;
            Rec."Text Field" := 'Record ' + Format(i);
            Rec.Insert();
        end;
    end;
}
