// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the same record where an action of the page saved the row or set the marked view.
// State names as in the RecordAfterCloseA files.
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96426 "RCB L Tests 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCB Data";
        State: Text;
        Close: Text;

    local procedure Cell(Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCB Row";
        Got: Record "RCB Row";
        Pg: Page "RCB L Page";
        A: Action;
        Told: Text;
    begin
        Data.Seed(St);
        State := St;
        Close := Cl;
        Row.Get('A');
        if St = 'None' then
            Row.SetRange(Grp, 'N')
        else
            Row.SetRange(Grp, 'C');
        Told := '-';
        case Form of
            'ST':
                begin
                    Row.Name := 'caller';
                    Page.RunModal(Page::"RCB L Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCB L Page", Row);
                    Told := Format(A);
                    Got := Row;
                end;
            'L2', 'K2', 'C2':
                begin
                    Pg.SetTableView(Row);
                    Pg.LookupMode(true);
                    Close := 'Cancel';
                    State := 'Row';
                    if Form = 'L2' then
                        State := 'ModOut';
                    if Form = 'K2' then
                        Close := 'OK';
                    A := Pg.RunModal();
                    Data.Seed(St);
                    State := St;
                    Close := Cl;
                    Pg.LookupMode(true);
                    A := Pg.RunModal();
                    Told := Format(A);
                    Pg.GetRecord(Got);
                end;
            else begin
                Got."Code" := 'PRE';
                if CopyStr(Form, 2, 1) in ['R', 'B'] then
                    Pg.SetRecord(Row);
                if CopyStr(Form, 2, 1) in ['V', 'B'] then
                    Pg.SetTableView(Row);
                if Form.EndsWith('1') then
                    Pg.LookupMode(true);
                A := Pg.RunModal();
                Told := Format(A);
                Pg.GetRecord(Got);
            end;
        end;
        exit(StrSubstNo('OBS a=%1;rec=%2;db=%3', Told, Data.Show(Got), Data.Db()));
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCB L Page")
    begin
        if State.StartsWith('SetV') then
            P.Name.SetValue('typed');
        if State.StartsWith('SetOut') then
            P.Grp.SetValue('X');
        if State.Contains('Save') then
            P.Save.Invoke();
        if State.StartsWith('MkOff') or (State = 'MkView') then
            P.MarkOnly.Invoke();
        if State = 'MkOn' then
            P.Rank.SetValue(1);
        if State = 'MkView' then
            P.Name.SetValue('typed');
        if State.StartsWith('MkOff') then
            P.Num.SetValue(5);
        Data.Outside(State);
        if State.Contains('Nop') then
            P.Nop.Invoke();
        if State.Contains('Upd') then
            P.Upd.Invoke();
        if State.StartsWith('ActOut') then
            P.Out.Invoke();
        if State.StartsWith('ActDel') then
            P.DelRow.Invoke();
        if State = 'Nxt' then
            if P.Next() then;
        if Close = 'OK' then
            P.OK().Invoke();
        if Close = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'ActOut', 'No'), 'L_VB1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActOut_OK()
    begin
        asserterror Cell('VB1', 'ActOut', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'ActOut', 'Cancel'), 'L_VB1_ActOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActDel_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VB1', 'ActDel', 'No'), 'L_VB1_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActDel_OK()
    begin
        asserterror Cell('VB1', 'ActDel', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActDel_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VB1', 'ActDel', 'Cancel'), 'L_VB1_ActDel_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_Nxt_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Nxt', 'No'), 'L_VB1_Nxt_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_Nxt_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Nxt', 'OK'), 'L_VB1_Nxt_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_Nxt_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Nxt', 'Cancel'), 'L_VB1_Nxt_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutNop2', 'No'), 'L_VB1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutNop2', 'OK'), 'L_VB1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutNop2', 'Cancel'), 'L_VB1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutNop2', 'No'), 'L_VB1_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutNop2', 'OK'), 'L_VB1_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutNop2', 'Cancel'), 'L_VB1_ModOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VB1', 'DelNop2', 'No'), 'L_VB1_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('VB1', 'DelNop2', 'OK'), 'L_VB1_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VB1', 'DelNop2', 'Cancel'), 'L_VB1_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutUpd2', 'No'), 'L_VB1_SetOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutUpd2', 'OK'), 'L_VB1_SetOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutUpd2', 'Cancel'), 'L_VB1_SetOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutUpd2', 'No'), 'L_VB1_ModOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutUpd2', 'OK'), 'L_VB1_ModOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutUpd2', 'Cancel'), 'L_VB1_ModOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ActOut2', 'No'), 'L_VB1_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ActOut2', 'OK'), 'L_VB1_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ActOut2', 'Cancel'), 'L_VB1_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActDel2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VB1', 'ActDel2', 'No'), 'L_VB1_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActDel2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('VB1', 'ActDel2', 'OK'), 'L_VB1_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ActDel2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VB1', 'ActDel2', 'Cancel'), 'L_VB1_ActDel2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutNop', 'No'), 'L_VV0_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutNop_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutNop', 'OK'), 'L_VV0_SetOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutNop', 'No'), 'L_VV0_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutNop_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutNop', 'OK'), 'L_VV0_ModOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_DelNop_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=gone', Cell('VV0', 'DelNop', 'No'), 'L_VV0_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_DelNop_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=gone', Cell('VV0', 'DelNop', 'OK'), 'L_VV0_DelNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutUpd_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutUpd', 'No'), 'L_VV0_SetOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutUpd_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutUpd', 'OK'), 'L_VV0_SetOutUpd_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutUpd_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutUpd', 'No'), 'L_VV0_ModOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutUpd_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutUpd', 'OK'), 'L_VV0_ModOutUpd_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'ActOut', 'No'), 'L_VV0_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VV0', 'ActOut', 'OK'), 'L_VV0_ActOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActDel_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=gone', Cell('VV0', 'ActDel', 'No'), 'L_VV0_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActDel_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=gone', Cell('VV0', 'ActDel', 'OK'), 'L_VV0_ActDel_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_Nxt_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/C/3/0', Cell('VV0', 'Nxt', 'No'), 'L_VV0_Nxt_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_Nxt_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/C/3/0', Cell('VV0', 'Nxt', 'OK'), 'L_VV0_Nxt_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutNop2', 'No'), 'L_VV0_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutNop2', 'OK'), 'L_VV0_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutNop2', 'No'), 'L_VV0_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutNop2', 'OK'), 'L_VV0_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=gone', Cell('VV0', 'DelNop2', 'No'), 'L_VV0_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=gone', Cell('VV0', 'DelNop2', 'OK'), 'L_VV0_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutUpd2', 'No'), 'L_VV0_SetOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_SetOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'SetOutUpd2', 'OK'), 'L_VV0_SetOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutUpd2', 'No'), 'L_VV0_ModOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOutUpd2', 'OK'), 'L_VV0_ModOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActOut2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ActOut2', 'No'), 'L_VV0_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActOut2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ActOut2', 'OK'), 'L_VV0_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActDel2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=gone', Cell('VV0', 'ActDel2', 'No'), 'L_VV0_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ActDel2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=B/stB/C/3/0;db=gone', Cell('VV0', 'ActDel2', 'OK'), 'L_VV0_ActDel2_OK');
    end;
}
