// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1CellsObjects.al and G1CellsCalls.al
// The set is on a primary key: Code (CK), Text (TK), Guid (GK) or two fields (MK). Another variable makes keyed calls.
// Writers: RF SetRecFilter, SV SetView, CF CopyFilter, TRF SetRecFilter of a temporary record.
// Parts: n = Count; r = rows FindSet walked; get1 = Get of a row outside the set; get2 = Get of the set row; ins, mod, del =
//   results of Insert, Modify and Delete by key; g1 = the group 1 filters; raw = all rows with the set taken back.
// The G tests make one call each under a SetRecFilter set.
// Not measured: Rename and Validate by key under these sets.
// BC versions: measured on 28.5

codeunit 84003 "REC G1C Key Set"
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
    procedure SetRecFilter_CodeKey_KeyedCalls()
    begin
        Check('H_RF_CK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure SetView_CodeKey_KeyedCalls()
    begin
        Check('H_SV_CK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure CopyFilter_CodeKey_KeyedCalls()
    begin
        Check('H_CF_CK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure TempSetRecFilter_CodeKey_KeyedCalls()
    begin
        Check('H_TRF_CK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure SetRecFilter_TextKey_KeyedCalls()
    begin
        Check('H_RF_TK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure SetView_TextKey_KeyedCalls()
    begin
        Check('H_SV_TK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure CopyFilter_TextKey_KeyedCalls()
    begin
        Check('H_CF_TK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure TempSetRecFilter_TextKey_KeyedCalls()
    begin
        Check('H_TRF_TK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1=9|raw K2=2|raw K4=4');
    end;

    [Test]
    procedure SetRecFilter_GuidKey_KeyedCalls()
    begin
        Check('H_RF_GK', '|n 1|r 2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: {00000000-0000-0000-0000-000000000002}|raw 9|raw 2|raw 4');
    end;

    [Test]
    procedure SetView_GuidKey_KeyedCalls()
    begin
        Check('H_SV_GK', '|n 1|r 2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: {00000000-0000-0000-0000-000000000002}|raw 9|raw 2|raw 4');
    end;

    [Test]
    procedure CopyFilter_GuidKey_KeyedCalls()
    begin
        Check('H_CF_GK', '|n 1|r 2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: {00000000-0000-0000-0000-000000000002}|raw 9|raw 2|raw 4');
    end;

    [Test]
    procedure TempSetRecFilter_GuidKey_KeyedCalls()
    begin
        Check('H_TRF_GK', '|n 1|r 2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: {00000000-0000-0000-0000-000000000002}|raw 9|raw 2|raw 4');
    end;

    [Test]
    procedure SetRecFilter_TwoFieldKey_KeyedCalls()
    begin
        Check('H_RF_MK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2, L: 2|raw K1,1=9|raw K2,2=2|raw K4,4=4');
    end;

    [Test]
    procedure SetView_TwoFieldKey_KeyedCalls()
    begin
        Check('H_SV_MK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1,1=9|raw K2,2=2|raw K4,4=4');
    end;

    [Test]
    procedure CopyFilter_TwoFieldKey_KeyedCalls()
    begin
        Check('H_CF_MK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2|raw K1,1=9|raw K2,2=2|raw K4,4=4');
    end;

    [Test]
    procedure TempSetRecFilter_TwoFieldKey_KeyedCalls()
    begin
        Check('H_TRF_MK', '|n 1|r K2|get1 Yes|get2 Yes|ins Yes|n 1|mod Yes|del Yes|n 1|g1 K: K2, L: 2|raw K1,1=9|raw K2,2=2|raw K4,4=4');
    end;

    [Test]
    procedure CodeKey_GetOutsideSet_Alone()
    begin
        Check('G_Get_CK', '|get1 Yes');
    end;

    [Test]
    procedure CodeKey_Insert_Alone()
    begin
        Check('G_Ins_CK', '|ins Yes');
    end;

    [Test]
    procedure CodeKey_ModifyOutsideSet_Alone()
    begin
        Check('G_Mod_CK', '|mod Yes');
    end;

    [Test]
    procedure CodeKey_DeleteOutsideSet_Alone()
    begin
        Check('G_Del_CK', '|del Yes');
    end;

    [Test]
    procedure CodeKey_Count_Alone()
    begin
        Check('G_Count_CK', '|n 1');
    end;

    [Test]
    procedure GuidKey_GetOutsideSet_Alone()
    begin
        Check('G_Get_GK', '|get1 Yes');
    end;

    [Test]
    procedure GuidKey_Insert_Alone()
    begin
        Check('G_Ins_GK', '|ins Yes');
    end;

    [Test]
    procedure GuidKey_ModifyOutsideSet_Alone()
    begin
        Check('G_Mod_GK', '|mod Yes');
    end;

    [Test]
    procedure GuidKey_DeleteOutsideSet_Alone()
    begin
        Check('G_Del_GK', '|del Yes');
    end;

    [Test]
    procedure GuidKey_Count_Alone()
    begin
        Check('G_Count_GK', '|n 1');
    end;
}
