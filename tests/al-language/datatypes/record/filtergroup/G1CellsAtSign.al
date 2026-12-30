// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1CellsObjects.al and G1CellsCalls.al
// One variable makes a set with SetFilter(<field>, '<>@') on a stored Text or Code field. A second writer then writes over it:
//   CFother/SVother CopyFilter/SetView on Tag, CFsame/SVsame on the same field, RF SetRecFilter, SR SetRange on Tag.
// Parts: g1 = the group 1 filters; n, ids, get2 = Count, rows and Get of a fresh variable; tmp = a temporary record.
// BC versions: measured on 28.5

codeunit 84008 "REC G1C AtSign Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "G1CCell";
        Assert: Codeunit Assert;

    local procedure Check(Cell: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cells.Go(Cell), Cell);
    end;

    [Test]
    procedure TextAtSignSet_NoSecondWriter()
    begin
        Check('X_None_Txt', '|g1 Txt: <>@|n 6|ids 1,2,3,4,5,6,|n 6|get2 Yes|tmp 0:|after n 6:1,2,3,4,5,6, g1 [Txt: <>@]');
    end;

    [Test]
    procedure TextAtSignSet_CopyFilterOtherField()
    begin
        Check('X_CFother_Txt', '|g1 Tag: 1|3|5, Txt: <>@|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 0:|after n 3:1,3,5, g1 [Tag: 1|3|5, Txt: <>@]');
    end;

    [Test]
    procedure TextAtSignSet_CopyFilterSameField()
    begin
        Check('X_CFsame_Txt', '|g1 Txt: T1|T3|T5|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 3:1,3,5,|after n 3:1,3,5, g1 [Txt: T1|T3|T5]');
    end;

    [Test]
    procedure TextAtSignSet_SetViewOtherField()
    begin
        Check('X_SVother_Txt', '|g1 Tag: 1|3|5, Txt: <>@|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 0:|after n 3:1,3,5, g1 [Tag: 1|3|5, Txt: <>@]');
    end;

    [Test]
    procedure TextAtSignSet_SetViewSameField()
    begin
        Check('X_SVsame_Txt', '|g1 Txt: T1|T3|T5|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 3:1,3,5,|after n 3:1,3,5, g1 [Txt: T1|T3|T5]');
    end;

    [Test]
    procedure TextAtSignSet_SetRecFilter()
    begin
        Check('X_RF_Txt', '|g1 Id: 3, Txt: <>@|n 1|ids 3,|n 1|get2 Yes|tmp 0:|after n 1:3, g1 [Id: 3, Txt: <>@]');
    end;

    [Test]
    procedure TextAtSignSet_SetRangeOtherField()
    begin
        Check('X_SR_Txt', '|g1 Tag: 3..5, Txt: <>@|n 3|ids 3,4,5,|n 3|get2 Yes|tmp 0:|after n 3:3,4,5, g1 [Tag: 3..5, Txt: <>@]');
    end;

    [Test]
    procedure CodeAtSignSet_NoSecondWriter()
    begin
        Check('X_None_Cd', '|g1 Cd: <>@|n 6|ids 1,2,3,4,5,6,|n 6|get2 Yes|tmp 0:|after n 6:1,2,3,4,5,6, g1 [Cd: <>@]');
    end;

    [Test]
    procedure CodeAtSignSet_CopyFilterOtherField()
    begin
        Check('X_CFother_Cd', '|g1 Tag: 1|3|5, Cd: <>@|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 0:|after n 3:1,3,5, g1 [Tag: 1|3|5, Cd: <>@]');
    end;

    [Test]
    procedure CodeAtSignSet_CopyFilterSameField()
    begin
        Check('X_CFsame_Cd', '|g1 Cd: C1|C3|C5|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 3:1,3,5,|after n 3:1,3,5, g1 [Cd: C1|C3|C5]');
    end;

    [Test]
    procedure CodeAtSignSet_SetViewOtherField()
    begin
        Check('X_SVother_Cd', '|g1 Tag: 1|3|5, Cd: <>@|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 0:|after n 3:1,3,5, g1 [Tag: 1|3|5, Cd: <>@]');
    end;

    [Test]
    procedure CodeAtSignSet_SetViewSameField()
    begin
        Check('X_SVsame_Cd', '|g1 Cd: C1|C3|C5|n 3|ids 1,3,5,|n 3|get2 Yes|tmp 3:1,3,5,|after n 3:1,3,5, g1 [Cd: C1|C3|C5]');
    end;

    [Test]
    procedure CodeAtSignSet_SetRecFilter()
    begin
        Check('X_RF_Cd', '|g1 Id: 3, Cd: <>@|n 1|ids 3,|n 1|get2 Yes|tmp 0:|after n 1:3, g1 [Id: 3, Cd: <>@]');
    end;

    [Test]
    procedure CodeAtSignSet_SetRangeOtherField()
    begin
        Check('X_SR_Cd', '|g1 Tag: 3..5, Cd: <>@|n 3|ids 3,4,5,|n 3|get2 Yes|tmp 0:|after n 3:3,4,5, g1 [Tag: 3..5, Cd: <>@]');
    end;
}
