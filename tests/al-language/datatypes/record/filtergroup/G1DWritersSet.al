// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1DObjects.al and G1DCells.al
// A filter in group 1 is one set per table and session: a later writer replaces only the field it names.
// Parts: C/C2 = Count and rows of a variable that never set a filter, with its group 1 filters; A, B = the writers;
// byval = a variable passed by value; left = the rows after Truncate; Tg, Tn = the temporary writer's filters and rows.
// BC versions: measured on 28.5

codeunit 84602 "REC G1D Writers Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "G1DCell";
        Assert: Codeunit Assert;

    local procedure Check(Cell: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cells.Go(Cell), Cell);
    end;

    [Test]
    procedure SetViewOverViewSet_BigInteger()
    begin
        Check('U_SV_Big', '|C n2:2,3, g1[Tag: 1, Big: 500]|A g1[Tag: 1, Big: 500] n2|B g1[Tag: 1, Big: 500] n2');
    end;

    [Test]
    procedure SetViewOverViewSet_Time()
    begin
        Check('U_SV_Tm', '|C n2:2,3, g1[Tag: 1, Tm: 12:00:00 PM]|A g1[Tag: 1, Tm: 12:00:00 PM] n2|B g1[Tag: 1, Tm: 12:00:00 PM] n2');
    end;

    [Test]
    procedure SetViewOverViewSet_DateFormula()
    begin
        Check('U_SV_DF', '|C n2:2,3, g1[Tag: 1, DF: 1D]|A g1[Tag: 1, DF: 1D] n2|B g1[Tag: 1, DF: 1D] n2');
    end;

    [Test]
    procedure SetViewOverViewSet_RecordId()
    begin
        Check('U_SV_RId', '|C n2:2,3, g1[Tag: 1, RId: R3 Child: C2,1]|A g1[Tag: 1, RId: R3 Child: C2,1] n2|B g1[Tag: 1, RId: R3 Child: C2,1] n2');
    end;

    [Test]
    procedure SetViewOverViewSet_MaxFlowField()
    begin
        Check('U_SV_FMax', '|C n2:2,3, g1[Tag: 1, FMax: 30]|A g1[Tag: 1, FMax: 30] n2|B g1[Tag: 1, FMax: 30] n2');
    end;

    [Test]
    procedure SetViewOverViewSet_AverageFlowField()
    begin
        Check('U_SV_FAvg', '|C n2:2,3, g1[Tag: 1, FAvg: 20]|A g1[Tag: 1, FAvg: 20] n2|B g1[Tag: 1, FAvg: 20] n2');
    end;

    [Test]
    procedure SetViewOverViewSet_OwnTableFlowField()
    begin
        Check('U_SV_FOwn', '|C n0: g1[Tag: 1, FOwn: 3]|A g1[Tag: 1, FOwn: 3] n0|B g1[Tag: 1, FOwn: 3] n0');
    end;

    [Test]
    procedure CopyFilterOverViewSet_BigInteger()
    begin
        Check('U_CF_Big', '|C n2:2,3, g1[Tag: 1, Big: 500]|A g1[Tag: 1, Big: 500] n2|B g1[Tag: 1, Big: 500] n2');
    end;

    [Test]
    procedure CopyFilterOverViewSet_Time()
    begin
        Check('U_CF_Tm', '|C n2:2,3, g1[Tag: 1, Tm: 12:00:00 PM]|A g1[Tag: 1, Tm: 12:00:00 PM] n2|B g1[Tag: 1, Tm: 12:00:00 PM] n2');
    end;

    [Test]
    procedure CopyFilterOverViewSet_DateFormula()
    begin
        Check('U_CF_DF', '|C n2:2,3, g1[Tag: 1, DF: 1D]|A g1[Tag: 1, DF: 1D] n2|B g1[Tag: 1, DF: 1D] n2');
    end;

    [Test]
    procedure CopyFilterOverViewSet_RecordId()
    begin
        Check('U_CF_RId', '|C n2:2,3, g1[Tag: 1, RId: R3 Child: C2,1]|A g1[Tag: 1, RId: R3 Child: C2,1] n2|B g1[Tag: 1, RId: R3 Child: C2,1] n2');
    end;

    [Test]
    procedure CopyFilterOverViewSet_MaxFlowField()
    begin
        Check('U_CF_FMax', '|C n2:2,3, g1[Tag: 1, FMax: 30]|A g1[Tag: 1, FMax: 30] n2|B g1[Tag: 1, FMax: 30] n2');
    end;

    [Test]
    procedure CopyFilterOverViewSet_AverageFlowField()
    begin
        Check('U_CF_FAvg', '|C n2:2,3, g1[Tag: 1, FAvg: 20]|A g1[Tag: 1, FAvg: 20] n2|B g1[Tag: 1, FAvg: 20] n2');
    end;

    [Test]
    procedure CopyFilterOverViewSet_OwnTableFlowField()
    begin
        Check('U_CF_FOwn', '|C n0: g1[Tag: 1, FOwn: 3]|A g1[Tag: 1, FOwn: 3] n0|B g1[Tag: 1, FOwn: 3] n0');
    end;

    [Test]
    procedure SetRecFilterOverViewSet_PrimaryKey()
    begin
        Check('U_RF_Id', '|C n1:3, g1[Id: 3, Tag: 1]|A g1[Id: 3, Tag: 1] n1|B g1[Id: 3, Tag: 1] n1');
    end;

    [Test]
    procedure SetRangeOverViewSet_BigInteger()
    begin
        Check('S_SR_Big', '|C n2:2,3, g1[Tag: 1, Big: 500]|A g1[Tag: 1, Big: 500] n2|B g1[Tag: 1, Big: 500] n2|C2 n2:2,3, g1[Tag: 1, Big: 500]');
    end;

    [Test]
    procedure SetRangeOverViewSet_Time()
    begin
        Check('S_SR_Tm', '|C n2:2,3, g1[Tag: 1, Tm: 12:00:00 PM]|A g1[Tag: 1, Tm: 12:00:00 PM] n2|B g1[Tag: 1, Tm: 12:00:00 PM] n2|C2 n2:2,3, g1[Tag: 1, Tm: 12:00:00 PM]');
    end;

    [Test]
    procedure SetRangeOverViewSet_DateFormula()
    begin
        Check('S_SR_DF', '|C n2:2,3, g1[Tag: 1, DF: 1D]|A g1[Tag: 1, DF: 1D] n2|B g1[Tag: 1, DF: 1D] n2|C2 n2:2,3, g1[Tag: 1, DF: 1D]');
    end;

    [Test]
    procedure SetRangeOverViewSet_RecordId()
    begin
        Check('S_SR_RId', '|C n2:2,3, g1[Tag: 1, RId: R3 Child: C2,1]|A g1[Tag: 1, RId: R3 Child: C2,1] n2|B g1[Tag: 1, RId: R3 Child: C2,1] n2|C2 n2:2,3, g1[Tag: 1, RId: R3 Child: C2,1]');
    end;

    [Test]
    procedure SetRangeOverViewSet_OwnTableFlowField()
    begin
        Check('S_SR_FOwn', '|C n0: g1[Tag: 1, FOwn: 3]|A g1[Tag: 1, FOwn: 3] n0|B g1[Tag: 1, FOwn: 3] n0|C2 n0: g1[Tag: 1, FOwn: 3]');
    end;

    [Test]
    procedure SetFilterOverViewSet_BigInteger()
    begin
        Check('S_SF_Big', '|C n2:2,3, g1[Tag: 1, Big: >200]|A g1[Tag: 1, Big: >200] n2|B g1[Tag: 1, Big: >200] n2|C2 n2:2,3, g1[Tag: 1, Big: >200]');
    end;

    [Test]
    procedure SetFilterOverViewSet_Time()
    begin
        Check('S_SF_Tm', '|C n2:2,3, g1[Tag: 1, Tm: >10:00:00 AM]|A g1[Tag: 1, Tm: >10:00:00 AM] n2|B g1[Tag: 1, Tm: >10:00:00 AM] n2|C2 n2:2,3, g1[Tag: 1, Tm: >10:00:00 AM]');
    end;

    [Test]
    procedure SetFilterOverViewSet_DateFormula()
    begin
        Check('S_SF_DF', '|C n2:2,3, g1[Tag: 1, DF: 1D]|A g1[Tag: 1, DF: 1D] n2|B g1[Tag: 1, DF: 1D] n2|C2 n2:2,3, g1[Tag: 1, DF: 1D]');
    end;

    [Test]
    procedure SetFilterOverViewSet_RecordId()
    begin
        Check('S_SF_RId', '|C n2:2,3, g1[Tag: 1, RId: R3 Child: C2,1]|A g1[Tag: 1, RId: R3 Child: C2,1] n2|B g1[Tag: 1, RId: R3 Child: C2,1] n2|C2 n2:2,3, g1[Tag: 1, RId: R3 Child: C2,1]');
    end;

    [Test]
    procedure SetFilterOverViewSet_OwnTableFlowField()
    begin
        Check('S_SF_FOwn', '|C n2:2,3, g1[Tag: 1, FOwn: >1]|A g1[Tag: 1, FOwn: >1] n2|B g1[Tag: 1, FOwn: >1] n2|C2 n2:2,3, g1[Tag: 1, FOwn: >1]');
    end;

    [Test]
    procedure SetRangeOverViewSet_OwnTableFlowField_CountOnly()
    begin
        Check('S_SRn_FOwn', '|Cn 0|Cf |Bn 0|An 0');
    end;

    [Test]
    procedure Truncate_ViewSet_Integer()
    begin
        Check('T_Tag', '|C n3:1,2,3, g1[Tag: 1]|left n3:4,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_Option()
    begin
        Check('T_Opt', '|C n3:2,3,4, g1[Opt: B]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_Guid()
    begin
        Check('T_Gu', '|C n3:2,3,4, g1[Gu: {11111111-1111-1111-1111-111111111111}]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_Duration()
    begin
        Check('T_Dur', '|C n3:2,3,4, g1[Dur: 5 seconds]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_BigInteger()
    begin
        Check('T_Big', '|C n3:2,3,4, g1[Big: 500]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_Time()
    begin
        Check('T_Tm', '|C n3:2,3,4, g1[Tm: 12:00:00 PM]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_DateFormula()
    begin
        Check('T_DF', '|C n3:2,3,4, g1[DF: 1D]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_RecordId()
    begin
        Check('T_RId', '|C n3:2,3,4, g1[RId: R3 Child: C2,1]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure Truncate_ViewSet_SumFlowField()
    begin
        Check('T_FSum', '|C n3:2,3,4, g1[FSum: 40]|ERR Truncate does not support filters on FlowFields.');
    end;

    [Test]
    procedure Truncate_ViewSet_CountFlowField()
    begin
        Check('T_FCnt', '|C n3:2,3,4, g1[FCnt: 2]|ERR Truncate does not support filters on FlowFields.');
    end;

    [Test]
    procedure Truncate_ViewSet_MinFlowField()
    begin
        Check('T_FMin', '|C n3:2,3,4, g1[FMin: 10]|ERR Truncate does not support filters on FlowFields.');
    end;

    [Test]
    procedure Truncate_ViewSet_MaxFlowField()
    begin
        Check('T_FMax', '|C n3:2,3,4, g1[FMax: 30]|ERR Truncate does not support filters on FlowFields.');
    end;

    [Test]
    procedure Truncate_ViewSet_AverageFlowField()
    begin
        Check('T_FAvg', '|C n3:2,3,4, g1[FAvg: 20]|ERR Truncate does not support filters on FlowFields.');
    end;

    [Test]
    procedure Truncate_ViewSet_OwnTableFlowField()
    begin
        Check('T_FOwn', '|C n3:2,3,4, g1[FOwn: 3]|ERR Truncate does not support filters on FlowFields.');
    end;

    [Test]
    procedure Truncate_CopyFilterSet_RecordId()
    begin
        Check('TC_RId', '|C n3:2,3,4, g1[RId: R3 Child: C2,1]|left n3:1,5,6,|T ok');
    end;

    [Test]
    procedure SetViewSet_TextWildcard_ReadByValueTruncate()
    begin
        Check('M_V_TxtStar', '|C n2:2,4, g1[Txt: *a*]|byval n2:2,4, g1[Txt: *a*]|byval n2:2,4, g1[Txt: *a*]|left n4:1,3,5,6,');
    end;

    [Test]
    procedure CopyFilterSet_TextQuestionMark_ReadByValueTruncate()
    begin
        Check('M_C_TxtQm', '|C n1:2, g1[Txt: ab?]|byval n1:2, g1[Txt: ab?]|byval n1:2, g1[Txt: ab?]|left n5:1,3,4,5,6,');
    end;

    [Test]
    procedure SetFilterSet_TextAtSign_ReadByValueTruncate()
    begin
        Check('M_F_TxtAt', '|C n1:3, g1[Txt: @abd]|byval n1:3, g1[Txt: @abd]|byval n1:3, g1[Txt: @abd]|left n5:1,2,4,5,6,');
    end;

    [Test]
    procedure SetViewSet_TextAtSignWildcard_ReadByValueTruncate()
    begin
        Check('M_V_TxtAtStar', '|C n2:2,3, g1[Txt: @a*]|byval n2:2,3, g1[Txt: @a*]|byval n2:2,3, g1[Txt: @a*]|left n4:1,4,5,6,');
    end;

    [Test]
    procedure CopyFilterSet_TextNotEqual_ReadByValueTruncate()
    begin
        Check('M_C_TxtNe', '|C n5:1,3,4,5,6, g1[Txt: <>abc]|byval n5:1,3,4,5,6, g1[Txt: <>abc]|byval n5:1,3,4,5,6, g1[Txt: <>abc]|left n1:2,');
    end;

    [Test]
    procedure SetFilterSet_TextAnd_ReadByValueTruncate()
    begin
        Check('M_F_TxtAnd', '|C n3:2,3,4, g1[Txt: >a&<y]|byval n3:2,3,4, g1[Txt: >a&<y]|byval n3:2,3,4, g1[Txt: >a&<y]|left n3:1,5,6,');
    end;

    [Test]
    procedure SetViewSet_TextOr_ReadByValueTruncate()
    begin
        Check('M_V_TxtOr', '|C n2:2,4, g1[Txt: ab*|x*]|byval n2:2,4, g1[Txt: ab*|x*]|byval n2:2,4, g1[Txt: ab*|x*]|left n4:1,3,5,6,');
    end;

    [Test]
    procedure CopyFilterSet_TextNotWildcard_ReadByValueTruncate()
    begin
        Check('M_C_TxtNeStar', '|C n4:1,3,5,6, g1[Txt: <>*a*]|byval n4:1,3,5,6, g1[Txt: <>*a*]|byval n4:1,3,5,6, g1[Txt: <>*a*]|left n2:2,4,');
    end;

    [Test]
    procedure SetFilterSet_CodeWildcard_ReadByValueTruncate()
    begin
        Check('M_F_CdStar', '|C n2:3,4, g1[Cd: *3|*4]|byval n2:3,4, g1[Cd: *3|*4]|byval n2:3,4, g1[Cd: *3|*4]|left n4:1,2,5,6,');
    end;

    [Test]
    procedure SetViewSet_CodeNotEqual_ReadByValueTruncate()
    begin
        Check('M_V_CdNe', '|C n4:1,2,5,6, g1[Cd: <>C3&<>C4]|byval n4:1,2,5,6, g1[Cd: <>C3&<>C4]|byval n4:1,2,5,6, g1[Cd: <>C3&<>C4]|left n2:3,4,');
    end;

    [Test]
    procedure SetViewSet_GuidNotEqual_ReadByValueTruncate()
    begin
        Check('M_V_GuNe', '|C n3:2,3,4, g1[Gu: <>{22222222-2222-2222-2222-222222222222}]|byval n3:2,3,4, g1[Gu: <>{22222222-2222-2222-2222-222222222222}]|byval n3:2,3,4, g1[Gu: <>{22222222-2222-2222-2222-222222222222}]|left n3:1,5,6,');
    end;

    [Test]
    procedure CopyFilterSet_GuidOr_ReadByValueTruncate()
    begin
        Check('M_C_GuOr', '|C n6:1,2,3,4,5,6, g1[Gu: {11111111-1111-1111-1111-111111111111}|{22222222-2222-2222-2222-222222222222}]|byval n6:1,2,3,4,5,6, g1[Gu: {11111111-1111-1111-1111-111111111111}|{22222222-2222-2222-2222-222222222222}]|byval n6:1,2,3,4,5,6, g1[Gu: {11111111-1111-1111-1111-111111111111}|{22222222-2222-2222-2222-222222222222}]|left n0:');
    end;

    [Test]
    procedure SetFilterSet_DateTimeNotEqual_ReadByValueTruncate()
    begin
        Check('M_F_DtNe', '|C n3:2,3,4, g1[DTm: <>01/01/26 12:00 PM]|byval n3:2,3,4, g1[DTm: <>01/01/26 12:00 PM]|byval n3:2,3,4, g1[DTm: <>01/01/26 12:00 PM]|left n3:1,5,6,');
    end;

    [Test]
    procedure CopyFilterSet_DateTimeAnd_ReadByValueTruncate()
    begin
        Check('M_C_DtAnd', '|C n3:2,3,4, g1[DTm: >01/01/26 12:00 PM&<01/03/26 12:00 PM]|byval n3:2,3,4, g1[DTm: >01/01/26 12:00 PM&<01/03/26 12:00 PM]|byval n3:2,3,4, g1[DTm: >01/01/26 12:00 PM&<01/03/26 12:00 PM]|left n3:1,5,6,');
    end;

    [Test]
    procedure SetViewSet_DurationNotEqual_ReadByValueTruncate()
    begin
        Check('M_V_DurNe', '|C n3:2,3,4, g1[Dur: <>1 second]|byval n3:2,3,4, g1[Dur: <>1 second]|byval n3:2,3,4, g1[Dur: <>1 second]|left n3:1,5,6,');
    end;

    [Test]
    procedure CopyFilterSet_DurationAnd_ReadByValueTruncate()
    begin
        Check('M_C_DurAnd', '|C n3:2,3,4, g1[Dur: >2 seconds&<9 seconds]|byval n3:2,3,4, g1[Dur: >2 seconds&<9 seconds]|byval n3:2,3,4, g1[Dur: >2 seconds&<9 seconds]|left n3:1,5,6,');
    end;

    [Test]
    procedure XmlPortExport_SetView_Decimal()
    begin
        Check('X_SVDec', '|pre n3:1,2,3, g1[Tag: 1]|B g1[Tag: 1, Dec: 2.5]|in n2:2,3, g1[Tag: 1, Dec: 2.5]|after n2:2,3, g1[Tag: 1, Dec: 2.5]|A g1[Tag: 1, Dec: 2.5] n2');
    end;

    [Test]
    procedure XmlPortExport_SetView_SameField()
    begin
        Check('X_SVTag', '|pre n3:1,2,3, g1[Tag: 1]|B g1[Tag: 2]|in n3:4,5,6, g1[Tag: 2]|after n3:4,5,6, g1[Tag: 2]|A g1[Tag: 2] n3');
    end;

    [Test]
    procedure XmlPortExport_CopyFilter_Decimal()
    begin
        Check('X_CFDec', '|pre n3:1,2,3, g1[Tag: 1]|B g1[Tag: 1, Dec: 2.5]|in n2:2,3, g1[Tag: 1, Dec: 2.5]|after n2:2,3, g1[Tag: 1, Dec: 2.5]|A g1[Tag: 1, Dec: 2.5] n2');
    end;

    [Test]
    procedure XmlPortExport_SetRange_Decimal()
    begin
        Check('X_SRDec', '|pre n3:1,2,3, g1[Tag: 1]|B g1[Tag: 1, Dec: 2.5]|in n2:2,3, g1[Tag: 1, Dec: 2.5]|after n2:2,3, g1[Tag: 1, Dec: 2.5]|A g1[Tag: 1, Dec: 2.5] n2');
    end;

    [Test]
    procedure TempSetRange_OtherField_IntegerViewSet()
    begin
        Check('H_Tag_SRother', '|Tg g1[Tag: 1, Dec: 2.5]|Tn n2:2,3,|C n2:2,3, g1[Tag: 1, Dec: 2.5]|A g1[Tag: 1, Dec: 2.5] n2');
    end;

    [Test]
    procedure TempSetRange_SameIntegerField_TextViewSet()
    begin
        Check('H_Txt_SRsame', '|Tg g1[Tag: 2, Txt: abc|Abd|zz5]|Tn n1:5,|C n1:5, g1[Tag: 2, Txt: abc|Abd|zz5]|A g1[Tag: 2, Txt: abc|Abd|zz5] n1');
    end;

    [Test]
    procedure TempSetRangeCleared_TextViewSet()
    begin
        Check('H_Txt_SRclr', '|Tg g1[Txt: abc|Abd|zz5]|Tn n3:2,3,5,|C n3:2,3,5, g1[Txt: abc|Abd|zz5]|A g1[Txt: abc|Abd|zz5] n3');
    end;

    [Test]
    procedure TempSetRange_BigInteger_IntegerViewSet()
    begin
        Check('H_Tag_SRbig', '|Tg g1[Tag: 1, Big: 500]|Tn n2:2,3,|C n2:2,3, g1[Tag: 1, Big: 500]|A g1[Tag: 1, Big: 500] n2');
    end;

    [Test]
    procedure TempAtSign_CodeField_TextViewSet()
    begin
        Check('H_Txt_NotCd', '|Tg g1[Cd: <>@, Txt: abc|Abd|zz5]|Tn n0:|C n3:2,3,5, g1[Cd: <>@, Txt: abc|Abd|zz5]|A g1[Cd: <>@, Txt: abc|Abd|zz5] n3');
    end;

    [Test]
    procedure TempAtSign_SetField_CountOnly()
    begin
        Check('H_Txt_NotTxtN', '|Cn 6|Cf 1,2,3,4,5,6,|Bn 6|An 6');
    end;

    [Test]
    procedure TempSetRange_FlowField_TextViewSet()
    begin
        Check('H_Txt_SRflow', '|Tg g1[Txt: abc|Abd|zz5, FMax: 30]|Tn n2:2,3,|C n2:2,3, g1[Txt: abc|Abd|zz5, FMax: 30]|A g1[Txt: abc|Abd|zz5, FMax: 30] n2');
    end;
}
