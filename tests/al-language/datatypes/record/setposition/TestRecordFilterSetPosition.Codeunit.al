codeunit 56537 "Test Record Filter SetPosition"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_SetPosition_RestoresRecord()
    var
        Rec: Record "ALT Universal";
        Position: Text;
        OriginalNo: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        Rec.Get(5);
        Position := Rec.GetPosition();
        OriginalNo := Rec."Entry No.";
        Rec.Get(1);
        Rec.SetPosition(Position);
        Assert.AreEqual(OriginalNo, Rec."Entry No.", 'SetPosition should restore to original record');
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
