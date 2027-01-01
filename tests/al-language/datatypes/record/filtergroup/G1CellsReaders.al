// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1CellsObjects.al and G1CellsCalls.al
// The set is on a stored Decimal or Text field, made by SetFilter (Dec, Txt) or SetRange (DecR range, TxtE one value). Other
//   variables read and write. Parts: seen = Count, rows and group 1 filters of a fresh variable; raw = every row Id/Tag with
//   the set taken back; tmp = a temporary record; b and holder = a fresh variable and the set's maker passed by value.
//   SetFilterSame and SetFilterOther: another variable calls SetFilter in group 1 on the same or another field. TempAt: a
//   temporary record calls SetFilter(<field>, '<>@') in group 1.
// BC versions: measured on 28.5

codeunit 84004 "REC G1C Value Set"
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
    procedure Get_DecimalSet()
    begin
        Check('R_Get_Dec', '|get2 Yes|get3 Yes|n 3');
    end;

    [Test]
    procedure FindLast_DecimalSet()
    begin
        Check('R_FindLast_Dec', '|found Yes|id 5|prev -1|id 3|first Yes|id 1');
    end;

    [Test]
    procedure Modify_DecimalSet()
    begin
        Check('R_Modify_Dec', '|mod Yes|seen n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Validate_DecimalSet()
    begin
        Check('R_Validate_Dec', '|tag 92|mod Yes|seen n 4:1,2,3,5, g1 [Dec: 1.5|3.5|5.5]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Rename_DecimalSet()
    begin
        Check('R_Rename_Dec', '|ren Yes|seen n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5]|raw 1/1,3/3,4/4,5/5,6/6,20/2,');
    end;

    [Test]
    procedure GetView_DecimalSet()
    begin
        Check('R_GetView_Dec', '|view0 VERSION(1) SORTING(Id)|filters0 |view1 VERSION(1) SORTING(Id) WHERE(Dec=FILTER(1.5|3.5|5.5))|filters1 Dec: 1.5|3.5|5.5|n 3');
    end;

    [Test]
    procedure Count_DecimalSet()
    begin
        Check('R_Count_Dec', '|n 3|empty No|n2 0|empty2 Yes');
    end;

    [Test]
    procedure Temporary_DecimalSet()
    begin
        Check('R_Temp_Dec', '|tmp 3:1,3,5,|ins Yes|tmp 3:1,3,5,|get2 Yes|reset 3:1,3,5,');
    end;

    [Test]
    procedure ByValue_DecimalSet()
    begin
        Check('R_ByVal_Dec', '|b 3:1,3,5, other 3|holder 3:1,3,5, other 3');
    end;

    [Test]
    procedure SetFilterSameField_DecimalSet()
    begin
        Check('R_SetFilterSame_Dec', '|seen n 2:2,3, g1 [Dec: 2.5|3.5]');
    end;

    [Test]
    procedure SetFilterOtherField_DecimalSet()
    begin
        Check('R_SetFilterOther_Dec', '|seen n 2:3,5, g1 [Tag: 2..5, Dec: 1.5|3.5|5.5]');
    end;

    [Test]
    procedure TempSetRange_DecimalSet()
    begin
        Check('R_TempSetRange_Dec', '|seen n 2:2,3, g1 [Dec: 2.5..3.5]|tmp 2:2,3,');
    end;

    [Test]
    procedure TempAtSign_DecimalSet()
    begin
        Check('R_TempAt_Dec', '|seen n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5, Txt: <>@]|tmp 0:|seen2 n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5, Txt: <>@]');
    end;

    [Test]
    procedure Get_TextSet()
    begin
        Check('R_Get_Txt', '|get2 Yes|get3 Yes|n 3');
    end;

    [Test]
    procedure FindLast_TextSet()
    begin
        Check('R_FindLast_Txt', '|found Yes|id 5|prev -1|id 3|first Yes|id 1');
    end;

    [Test]
    procedure Modify_TextSet()
    begin
        Check('R_Modify_Txt', '|mod Yes|seen n 3:1,3,5, g1 [Txt: T1|T3|T5]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Validate_TextSet()
    begin
        Check('R_Validate_Txt', '|tag 92|mod Yes|seen n 4:1,2,3,5, g1 [Txt: T1|T3|T5]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Rename_TextSet()
    begin
        Check('R_Rename_Txt', '|ren Yes|seen n 3:1,3,5, g1 [Txt: T1|T3|T5]|raw 1/1,3/3,4/4,5/5,6/6,20/2,');
    end;

    [Test]
    procedure GetView_TextSet()
    begin
        Check('R_GetView_Txt', '|view0 VERSION(1) SORTING(Id)|filters0 |view1 VERSION(1) SORTING(Id) WHERE(Txt=FILTER(T1|T3|T5))|filters1 Txt: T1|T3|T5|n 3');
    end;

    [Test]
    procedure Count_TextSet()
    begin
        Check('R_Count_Txt', '|n 3|empty No|n2 0|empty2 Yes');
    end;

    [Test]
    procedure Temporary_TextSet()
    begin
        Check('R_Temp_Txt', '|tmp 3:1,3,5,|ins Yes|tmp 3:1,3,5,|get2 Yes|reset 3:1,3,5,');
    end;

    [Test]
    procedure ByValue_TextSet()
    begin
        Check('R_ByVal_Txt', '|b 3:1,3,5, other 3|holder 3:1,3,5, other 3');
    end;

    [Test]
    procedure SetFilterSameField_TextSet()
    begin
        Check('R_SetFilterSame_Txt', '|seen n 2:2,3, g1 [Txt: T2|T3]');
    end;

    [Test]
    procedure SetFilterOtherField_TextSet()
    begin
        Check('R_SetFilterOther_Txt', '|seen n 2:3,5, g1 [Tag: 2..5, Txt: T1|T3|T5]');
    end;

    [Test]
    procedure TempSetRange_TextSet()
    begin
        Check('R_TempSetRange_Txt', '|seen n 2:2,3, g1 [Txt: T2..T3]|tmp 2:2,3,');
    end;

    [Test]
    procedure TempAtSign_TextSet()
    begin
        Check('R_TempAt_Txt', '|seen n 6:1,2,3,4,5,6, g1 [Txt: <>@]|tmp 0:|seen2 n 6:1,2,3,4,5,6, g1 [Txt: <>@]');
    end;

    [Test]
    procedure TempAtSign_OnTextField_IntegerSet()
    begin
        Check('R_TempAt_Tag', '|seen n 3:1,3,5, g1 [Tag: 1|3|5, Txt: <>@]|tmp 0:|seen2 n 3:1,3,5, g1 [Tag: 1|3|5, Txt: <>@]');
    end;

    [Test]
    procedure TempAtSign_OnCodeField_IntegerSet()
    begin
        Check('R_TempAtCd_Tag', '|seen n 3:1,3,5, g1 [Tag: 1|3|5, Cd: <>@]|tmp 0:|seen2 n 3:1,3,5, g1 [Tag: 1|3|5, Cd: <>@]');
    end;

    [Test]
    procedure Get_DecimalRangeSet()
    begin
        Check('R_Get_DecR', '|get2 Yes|get3 Yes|n 3');
    end;

    [Test]
    procedure FindLast_DecimalRangeSet()
    begin
        Check('R_FindLast_DecR', '|found Yes|id 5|prev -1|id 4|first Yes|id 3');
    end;

    [Test]
    procedure Modify_DecimalRangeSet()
    begin
        Check('R_Modify_DecR', '|mod Yes|seen n 3:3,4,5, g1 [Dec: 3.5..5.5]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Validate_DecimalRangeSet()
    begin
        Check('R_Validate_DecR', '|tag 92|mod Yes|seen n 3:3,4,5, g1 [Dec: 3.5..5.5]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Rename_DecimalRangeSet()
    begin
        Check('R_Rename_DecR', '|ren Yes|seen n 3:3,4,5, g1 [Dec: 3.5..5.5]|raw 1/1,3/3,4/4,5/5,6/6,20/2,');
    end;

    [Test]
    procedure GetView_DecimalRangeSet()
    begin
        Check('R_GetView_DecR', '|view0 VERSION(1) SORTING(Id)|filters0 |view1 VERSION(1) SORTING(Id) WHERE(Dec=FILTER(3.5..5.5))|filters1 Dec: 3.5..5.5|n 3');
    end;

    [Test]
    procedure Count_DecimalRangeSet()
    begin
        Check('R_Count_DecR', '|n 3|empty No|n2 0|empty2 Yes');
    end;

    [Test]
    procedure Temporary_DecimalRangeSet()
    begin
        Check('R_Temp_DecR', '|tmp 3:3,4,5,|ins Yes|tmp 3:3,4,5,|get2 Yes|reset 3:3,4,5,');
    end;

    [Test]
    procedure ByValue_DecimalRangeSet()
    begin
        Check('R_ByVal_DecR', '|b 3:3,4,5, other 3|holder 3:3,4,5, other 3');
    end;

    [Test]
    procedure SetFilterSameField_DecimalRangeSet()
    begin
        Check('R_SetFilterSame_DecR', '|seen n 2:2,3, g1 [Dec: 2.5|3.5]');
    end;

    [Test]
    procedure SetFilterOtherField_DecimalRangeSet()
    begin
        Check('R_SetFilterOther_DecR', '|seen n 3:3,4,5, g1 [Tag: 2..5, Dec: 3.5..5.5]');
    end;

    [Test]
    procedure TempSetRange_DecimalRangeSet()
    begin
        Check('R_TempSetRange_DecR', '|seen n 2:2,3, g1 [Dec: 2.5..3.5]|tmp 2:2,3,');
    end;

    [Test]
    procedure TempAtSign_DecimalRangeSet()
    begin
        Check('R_TempAt_DecR', '|seen n 3:3,4,5, g1 [Dec: 3.5..5.5, Txt: <>@]|tmp 0:|seen2 n 3:3,4,5, g1 [Dec: 3.5..5.5, Txt: <>@]');
    end;

    [Test]
    procedure Get_TextValueSet()
    begin
        Check('R_Get_TxtE', '|get2 Yes|get3 Yes|n 1');
    end;

    [Test]
    procedure FindLast_TextValueSet()
    begin
        Check('R_FindLast_TxtE', '|found Yes|id 3|prev 0|id 3|first Yes|id 3');
    end;

    [Test]
    procedure Modify_TextValueSet()
    begin
        Check('R_Modify_TxtE', '|mod Yes|seen n 1:3, g1 [Txt: T3]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Validate_TextValueSet()
    begin
        Check('R_Validate_TxtE', '|tag 92|mod Yes|seen n 1:3, g1 [Txt: T3]|raw 1/1,2/92,3/3,4/4,5/5,6/6,');
    end;

    [Test]
    procedure Rename_TextValueSet()
    begin
        Check('R_Rename_TxtE', '|ren Yes|seen n 1:3, g1 [Txt: T3]|raw 1/1,3/3,4/4,5/5,6/6,20/2,');
    end;

    [Test]
    procedure GetView_TextValueSet()
    begin
        Check('R_GetView_TxtE', '|view0 VERSION(1) SORTING(Id)|filters0 |view1 VERSION(1) SORTING(Id) WHERE(Txt=FILTER(T3))|filters1 Txt: T3|n 1');
    end;

    [Test]
    procedure Count_TextValueSet()
    begin
        Check('R_Count_TxtE', '|n 1|empty No|n2 0|empty2 Yes');
    end;

    [Test]
    procedure Temporary_TextValueSet()
    begin
        Check('R_Temp_TxtE', '|tmp 1:3,|ins Yes|tmp 1:3,|get2 Yes|reset 1:3,');
    end;

    [Test]
    procedure ByValue_TextValueSet()
    begin
        Check('R_ByVal_TxtE', '|b 1:3, other 1|holder 1:3, other 1');
    end;

    [Test]
    procedure SetFilterSameField_TextValueSet()
    begin
        Check('R_SetFilterSame_TxtE', '|seen n 2:2,3, g1 [Txt: T2|T3]');
    end;

    [Test]
    procedure SetFilterOtherField_TextValueSet()
    begin
        Check('R_SetFilterOther_TxtE', '|seen n 1:3, g1 [Tag: 2..5, Txt: T3]');
    end;

    [Test]
    procedure TempSetRange_TextValueSet()
    begin
        Check('R_TempSetRange_TxtE', '|seen n 2:2,3, g1 [Txt: T2..T3]|tmp 2:2,3,');
    end;

    [Test]
    procedure TempAtSign_TextValueSet()
    begin
        Check('R_TempAt_TxtE', '|seen n 6:1,2,3,4,5,6, g1 [Txt: <>@]|tmp 0:|seen2 n 6:1,2,3,4,5,6, g1 [Txt: <>@]');
    end;
}
