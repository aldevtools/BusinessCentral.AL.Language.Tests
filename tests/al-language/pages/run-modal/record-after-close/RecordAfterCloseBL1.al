// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the same record where an action of the page saved the row or set the marked view.
// State names as in the RecordAfterCloseA files.
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96425 "RCB L Tests 1"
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
    procedure L_SR_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutNop', 'No'), 'L_SR_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutNop_OK()
    begin
        asserterror Cell('SR', 'SetOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutNop', 'Cancel'), 'L_SR_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ModOutNop', 'No'), 'L_SR_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutNop_OK()
    begin
        asserterror Cell('SR', 'ModOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ModOutNop', 'Cancel'), 'L_SR_ModOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('SR', 'DelNop', 'No'), 'L_SR_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_DelNop_OK()
    begin
        asserterror Cell('SR', 'DelNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('SR', 'DelNop', 'Cancel'), 'L_SR_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutUpd', 'No'), 'L_SR_SetOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutUpd_OK()
    begin
        asserterror Cell('SR', 'SetOutUpd', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutUpd', 'Cancel'), 'L_SR_SetOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ModOutUpd', 'No'), 'L_SR_ModOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutUpd_OK()
    begin
        asserterror Cell('SR', 'ModOutUpd', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ModOutUpd', 'Cancel'), 'L_SR_ModOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ActOut', 'No'), 'L_SR_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActOut_OK()
    begin
        asserterror Cell('SR', 'ActOut', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ActOut', 'Cancel'), 'L_SR_ActOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActDel_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('SR', 'ActDel', 'No'), 'L_SR_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActDel_OK()
    begin
        asserterror Cell('SR', 'ActDel', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActDel_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('SR', 'ActDel', 'Cancel'), 'L_SR_ActDel_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_Nxt_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Nxt', 'No'), 'L_SR_Nxt_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_Nxt_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Nxt', 'OK'), 'L_SR_Nxt_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_Nxt_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Nxt', 'Cancel'), 'L_SR_Nxt_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutNop2', 'No'), 'L_SR_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutNop2', 'OK'), 'L_SR_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutNop2', 'Cancel'), 'L_SR_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOutNop2', 'No'), 'L_SR_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOutNop2', 'OK'), 'L_SR_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOutNop2', 'Cancel'), 'L_SR_ModOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('SR', 'DelNop2', 'No'), 'L_SR_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('SR', 'DelNop2', 'OK'), 'L_SR_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('SR', 'DelNop2', 'Cancel'), 'L_SR_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutUpd2', 'No'), 'L_SR_SetOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutUpd2', 'OK'), 'L_SR_SetOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_SetOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutUpd2', 'Cancel'), 'L_SR_SetOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOutUpd2', 'No'), 'L_SR_ModOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOutUpd2', 'OK'), 'L_SR_ModOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ModOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOutUpd2', 'Cancel'), 'L_SR_ModOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ActOut2', 'No'), 'L_SR_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ActOut2', 'OK'), 'L_SR_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ActOut2', 'Cancel'), 'L_SR_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActDel2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('SR', 'ActDel2', 'No'), 'L_SR_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActDel2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('SR', 'ActDel2', 'OK'), 'L_SR_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_SR_ActDel2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('SR', 'ActDel2', 'Cancel'), 'L_SR_ActDel2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutNop', 'No'), 'L_VR1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutNop', 'OK'), 'L_VR1_SetOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutNop', 'Cancel'), 'L_VR1_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutNop', 'No'), 'L_VR1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutNop', 'OK'), 'L_VR1_ModOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutNop', 'Cancel'), 'L_VR1_ModOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'DelNop', 'No'), 'L_VR1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_DelNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'DelNop', 'OK'), 'L_VR1_DelNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'DelNop', 'Cancel'), 'L_VR1_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutUpd', 'No'), 'L_VR1_SetOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutUpd_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutUpd', 'OK'), 'L_VR1_SetOutUpd_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutUpd', 'Cancel'), 'L_VR1_SetOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutUpd', 'No'), 'L_VR1_ModOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutUpd_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutUpd', 'OK'), 'L_VR1_ModOutUpd_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutUpd', 'Cancel'), 'L_VR1_ModOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ActOut', 'No'), 'L_VR1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ActOut', 'OK'), 'L_VR1_ActOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ActOut', 'Cancel'), 'L_VR1_ActOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActDel_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'ActDel', 'No'), 'L_VR1_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActDel_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'ActDel', 'OK'), 'L_VR1_ActDel_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActDel_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'ActDel', 'Cancel'), 'L_VR1_ActDel_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_Nxt_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=A/stA/C/3/0', Cell('VR1', 'Nxt', 'No'), 'L_VR1_Nxt_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_Nxt_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=Z/stZ/Z/3/0;db=A/stA/C/3/0', Cell('VR1', 'Nxt', 'OK'), 'L_VR1_Nxt_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_Nxt_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=A/stA/C/3/0', Cell('VR1', 'Nxt', 'Cancel'), 'L_VR1_Nxt_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutNop2', 'No'), 'L_VR1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutNop2', 'OK'), 'L_VR1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutNop2', 'Cancel'), 'L_VR1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutNop2', 'No'), 'L_VR1_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutNop2', 'OK'), 'L_VR1_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutNop2', 'Cancel'), 'L_VR1_ModOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'DelNop2', 'No'), 'L_VR1_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'DelNop2', 'OK'), 'L_VR1_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'DelNop2', 'Cancel'), 'L_VR1_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutUpd2', 'No'), 'L_VR1_SetOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutUpd2', 'OK'), 'L_VR1_SetOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_SetOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutUpd2', 'Cancel'), 'L_VR1_SetOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutUpd2', 'No'), 'L_VR1_ModOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutUpd2', 'OK'), 'L_VR1_ModOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ModOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOutUpd2', 'Cancel'), 'L_VR1_ModOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ActOut2', 'No'), 'L_VR1_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ActOut2', 'OK'), 'L_VR1_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ActOut2', 'Cancel'), 'L_VR1_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActDel2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'ActDel2', 'No'), 'L_VR1_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActDel2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'ActDel2', 'OK'), 'L_VR1_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VR1_ActDel2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'ActDel2', 'Cancel'), 'L_VR1_ActDel2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutNop', 'No'), 'L_VV1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutNop_OK()
    begin
        asserterror Cell('VV1', 'SetOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutNop', 'Cancel'), 'L_VV1_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutNop', 'No'), 'L_VV1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutNop_OK()
    begin
        asserterror Cell('VV1', 'ModOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutNop', 'Cancel'), 'L_VV1_ModOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VV1', 'DelNop', 'No'), 'L_VV1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_DelNop_OK()
    begin
        asserterror Cell('VV1', 'DelNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VV1', 'DelNop', 'Cancel'), 'L_VV1_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutUpd', 'No'), 'L_VV1_SetOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutUpd_OK()
    begin
        asserterror Cell('VV1', 'SetOutUpd', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutUpd', 'Cancel'), 'L_VV1_SetOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutUpd', 'No'), 'L_VV1_ModOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutUpd_OK()
    begin
        asserterror Cell('VV1', 'ModOutUpd', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutUpd', 'Cancel'), 'L_VV1_ModOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'ActOut', 'No'), 'L_VV1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActOut_OK()
    begin
        asserterror Cell('VV1', 'ActOut', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'ActOut', 'Cancel'), 'L_VV1_ActOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActDel_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VV1', 'ActDel', 'No'), 'L_VV1_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActDel_OK()
    begin
        asserterror Cell('VV1', 'ActDel', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActDel_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VV1', 'ActDel', 'Cancel'), 'L_VV1_ActDel_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_Nxt_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Nxt', 'No'), 'L_VV1_Nxt_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_Nxt_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Nxt', 'OK'), 'L_VV1_Nxt_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_Nxt_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Nxt', 'Cancel'), 'L_VV1_Nxt_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutNop2', 'No'), 'L_VV1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutNop2', 'OK'), 'L_VV1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutNop2', 'Cancel'), 'L_VV1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutNop2', 'No'), 'L_VV1_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutNop2', 'OK'), 'L_VV1_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutNop2', 'Cancel'), 'L_VV1_ModOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VV1', 'DelNop2', 'No'), 'L_VV1_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('VV1', 'DelNop2', 'OK'), 'L_VV1_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VV1', 'DelNop2', 'Cancel'), 'L_VV1_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutUpd2', 'No'), 'L_VV1_SetOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutUpd2', 'OK'), 'L_VV1_SetOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_SetOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutUpd2', 'Cancel'), 'L_VV1_SetOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutUpd2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutUpd2', 'No'), 'L_VV1_ModOutUpd2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutUpd2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutUpd2', 'OK'), 'L_VV1_ModOutUpd2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ModOutUpd2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOutUpd2', 'Cancel'), 'L_VV1_ModOutUpd2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ActOut2', 'No'), 'L_VV1_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ActOut2', 'OK'), 'L_VV1_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ActOut2', 'Cancel'), 'L_VV1_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActDel2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VV1', 'ActDel2', 'No'), 'L_VV1_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActDel2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=gone', Cell('VV1', 'ActDel2', 'OK'), 'L_VV1_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV1_ActDel2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VV1', 'ActDel2', 'Cancel'), 'L_VV1_ActDel2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutNop', 'No'), 'L_VB1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutNop_OK()
    begin
        asserterror Cell('VB1', 'SetOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutNop', 'Cancel'), 'L_VB1_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutNop', 'No'), 'L_VB1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutNop_OK()
    begin
        asserterror Cell('VB1', 'ModOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutNop', 'Cancel'), 'L_VB1_ModOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VB1', 'DelNop', 'No'), 'L_VB1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_DelNop_OK()
    begin
        asserterror Cell('VB1', 'DelNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('VB1', 'DelNop', 'Cancel'), 'L_VB1_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutUpd', 'No'), 'L_VB1_SetOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutUpd_OK()
    begin
        asserterror Cell('VB1', 'SetOutUpd', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_SetOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'SetOutUpd', 'Cancel'), 'L_VB1_SetOutUpd_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutUpd_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutUpd', 'No'), 'L_VB1_ModOutUpd_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutUpd_OK()
    begin
        asserterror Cell('VB1', 'ModOutUpd', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB1_ModOutUpd_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VB1', 'ModOutUpd', 'Cancel'), 'L_VB1_ModOutUpd_Cancel');
    end;
}
