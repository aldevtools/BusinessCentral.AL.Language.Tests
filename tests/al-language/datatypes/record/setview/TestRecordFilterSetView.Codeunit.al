codeunit 56529 "Test Record Filter SetView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_SetView_SetsFilterAndSort()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        View: Text;
    begin
        Initialize();
        InsertTestRecords(Rec1, 1, 3);
        View := Rec1.GetView();
        Rec2.SetView(View);
        Assert.AreEqual(Rec1.GetView(), Rec2.GetView(), 'SetView should apply same view to target record');
    end;

    [Test]
    procedure Record_SetView_AfterSetView_FindSetSucceeds()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        View: Text;
    begin
        Initialize();
        InsertTestRecords(Rec1, 1, 3);
        Rec1.SetRange("Entry No.", 1, 2);
        View := Rec1.GetView();
        Rec2.SetView(View);
        Assert.IsTrue(Rec2.FindSet(), 'FindSet after SetView should succeed when records match filter');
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
